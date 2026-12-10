import 'dart:async';
import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart' hide ServerException;
import 'package:flutter/foundation.dart';
import 'package:nctu_app/core/errors/app_exception.dart';

import '../../domain/entities/quiz_generation_request.dart';
import '../../domain/entities/quiz_question_entity.dart';
import '../models/quiz_question_model.dart';

class QuizAiRemoteDataSource {
  /// بنجرّب الموديلات بالترتيب. لو واحد مزدحم أو مش موجود بننتقل للي بعده.
  /// لو اسم منهم غلط بيتخطّى تلقائيًا، وتقدري تعدّلي القايمة من هنا بس.
  static const List<String> _modelNames = [
    'gemini-3.5-flash',
    'gemini-3.5-flash-lite',
    'gemini-3.1-flash-lite',
  ];

  static const Duration _timeout = Duration(seconds: 60);
  static const int _retriesPerModel = 2;
  static const Duration _retryStep = Duration(seconds: 2);

  /// أقصى عدد مرات نطلب فيها الأسئلة الناقصة
  static const int _maxAttempts = 4;

  /// الـ schema بتتبني لكل طلب عشان نكتب فيها العدد المطلوب
  Schema _buildSchema(int count) {
    return Schema.object(
      properties: {
        'questions': Schema.array(
          description: 'Exactly $count different questions.',
          items: Schema.object(
            properties: {
              'type': Schema.enumString(enumValues: ['mcq', 'written']),
              'text': Schema.string(),
              'options': Schema.array(items: Schema.string()),
              'correctIndex': Schema.integer(),
              'modelAnswer': Schema.string(),
            },
            optionalProperties: ['options', 'correctIndex', 'modelAnswer'],
          ),
        ),
      },
    );
  }

  GenerativeModel _modelFor(String modelName, int count) {
    return FirebaseAI.googleAI().generativeModel(
      model: modelName,
      generationConfig: GenerationConfig(
        maxOutputTokens: 8192,
        responseMimeType: 'application/json',
        responseSchema: _buildSchema(count),
      ),
    );
  }

  Future<List<QuizQuestionModel>> generateQuestions(
    QuizGenerationRequest request,
  ) async {
    try {
      final collected = <QuizQuestionModel>[];
      var attempt = 0;

      while (collected.length < request.questionCount &&
          attempt < _maxAttempts) {
        attempt++;
        final missing = request.questionCount - collected.length;

        List<QuizQuestionModel> batch;
        try {
          batch = await _requestBatch(
            request,
            count: missing,
            existingTexts: collected.map((q) => q.text).toList(),
          );
        } catch (e) {
          debugPrint('QuizAI attempt $attempt failed -> ${e.runtimeType}: $e');

          // لسه معندناش أسئلة: نفشّل ونعرض السبب للمستخدم
          if (collected.isEmpty) rethrow;

          // معانا أسئلة من محاولات سابقة: نكتفي بيها بدل ما نفشّل الكل
          break;
        }

        debugPrint(
          'QuizAI attempt $attempt: requested $missing, got ${batch.length}',
        );

        for (final question in batch) {
          if (collected.length >= request.questionCount) break;
          if (question.text.isEmpty) continue;
          if (collected.any((c) => _sameText(c.text, question.text))) continue;
          collected.add(question);
        }
      }

      if (collected.isEmpty) {
        throw const ServerException(
          message: 'The AI returned an invalid response. Try again.',
          code: 'ai-invalid',
        );
      }

      return [
        for (var i = 0; i < collected.length; i++) _withId(collected[i], i),
      ];
    } on AppException {
      rethrow;
    } on TimeoutException {
      throw const NetworkException(
        message: 'Generating took too long. Try again.',
        code: 'timeout',
      );
    } on FormatException {
      throw const ServerException(
        message: 'The AI returned an invalid response. Try again.',
        code: 'ai-invalid',
      );
    } catch (e, st) {
      debugPrint('QuizAI error -> ${e.runtimeType}: $e');
      debugPrintStack(stackTrace: st, maxFrames: 5);
      throw _mapError(e);
    }
  }

  /// بتبعت الطلب للموديلات بالترتيب، وبتعيد المحاولة لو السيرفر مزدحم
  Future<GenerateContentResponse> _generate(String prompt, int count) async {
    Object? lastError;

    for (final modelName in _modelNames) {
      for (var retry = 0; retry <= _retriesPerModel; retry++) {
        try {
          return await _modelFor(modelName, count)
              .generateContent([Content.text(prompt)])
              .timeout(_timeout);
        } catch (e) {
          lastError = e;
          debugPrint(
            'QuizAI [$modelName] try ${retry + 1} failed -> '
            '${e.runtimeType}: $e',
          );

          // الموديل مش موجود: ننتقل للي بعده فورًا
          if (_isModelUnavailable(e)) break;

          // أي خطأ غير الزحمة وحد الطلبات: نوقف ونعرضه
          if (!_isOverloaded(e) && !_isRateLimit(e)) rethrow;

          // زحمة: نستنى شوية ونحاول تاني
          if (retry < _retriesPerModel) {
            await Future<void>.delayed(_retryStep * (retry + 1));
          }
        }
      }
    }

    throw lastError ?? StateError('No AI model available');
  }

  /// طلب واحد: بيرجّع حتى [count] سؤال
  Future<List<QuizQuestionModel>> _requestBatch(
    QuizGenerationRequest request, {
    required int count,
    required List<String> existingTexts,
  }) async {
    final response = await _generate(
      _buildPrompt(request, count, existingTexts),
      count,
    );

    final raw = response.text;
    if (raw == null || raw.trim().isEmpty) {
      throw const ServerException(
        message: 'The AI returned an empty response. Try again.',
        code: 'ai-empty',
      );
    }

    final decoded = jsonDecode(raw);
    final list = decoded is Map ? decoded['questions'] : null;
    if (list is! List || list.isEmpty) {
      throw const ServerException(
        message: 'The AI returned an invalid response. Try again.',
        code: 'ai-invalid',
      );
    }

    debugPrint('QuizAI raw: ${raw.length} chars, ${list.length} items in JSON');

    final items = list.whereType<Map>().take(count).toList();
    return [
      for (var i = 0; i < items.length; i++) _parse(items[i], i),
    ];
  }

  QuizQuestionModel _parse(Map<dynamic, dynamic> map, int position) {
    final isWritten = map['type'] == 'written';
    final options = isWritten
        ? const <String>[]
        : (map['options'] as List? ?? const [])
            .map((o) => o.toString().trim())
            .toList(growable: false);

    var correctIndex = (map['correctIndex'] as num?)?.toInt();
    if (correctIndex != null &&
        (correctIndex < 0 || correctIndex >= options.length)) {
      correctIndex = null; // الدكتور هيختارها بنفسه في المراجعة
    }

    return QuizQuestionModel(
      id: 'q${position + 1}',
      type: isWritten ? QuizQuestionType.written : QuizQuestionType.mcq,
      text: (map['text'] ?? '').toString().trim(),
      options: options,
      correctIndex: isWritten ? null : correctIndex,
      modelAnswer:
          isWritten ? (map['modelAnswer'] ?? '').toString().trim() : null,
      points: isWritten ? 2 : 1,
    );
  }

  /// بنعيد ترقيم الأسئلة (q1, q2, ...) بعد تجميعها من أكتر من طلب
  QuizQuestionModel _withId(QuizQuestionModel q, int position) {
    return QuizQuestionModel(
      id: 'q${position + 1}',
      type: q.type,
      text: q.text,
      options: q.options,
      correctIndex: q.correctIndex,
      modelAnswer: q.modelAnswer,
      points: q.points,
    );
  }

  bool _sameText(String a, String b) => _normalize(a) == _normalize(b);

  String _normalize(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();

  String _errorText(Object e) => '${e.runtimeType} $e'.toLowerCase();

  bool _isOverloaded(Object e) {
    final text = _errorText(e);
    return text.contains('overloaded') ||
        text.contains('503') ||
        text.contains('high demand') ||
        text.contains('try again later');
  }

  bool _isRateLimit(Object e) {
    final text = _errorText(e);
    return text.contains('quota') ||
        text.contains('429') ||
        text.contains('rate limit') ||
        text.contains('resource_exhausted');
  }

  bool _isModelUnavailable(Object e) {
    final text = _errorText(e);
    return text.contains('404') ||
        text.contains('not found') ||
        text.contains('is not supported') ||
        text.contains('no longer available');
  }

  String _buildPrompt(
    QuizGenerationRequest r,
    int count,
    List<String> existingTexts,
  ) {
    final formatRule = switch (r.format) {
      QuizFormat.mcq => 'All questions must be multiple-choice (type "mcq").',
      QuizFormat.written =>
        'All questions must be written questions (type "written").',
      QuizFormat.mixed =>
        'Use a balanced mix of "mcq" and "written" questions.',
    };

    final avoid = existingTexts.isEmpty
        ? ''
        : '\nDo NOT repeat or rephrase these existing questions:\n'
            '${existingTexts.map((t) => '- $t').join('\n')}\n';

    return '''
You are an experienced university instructor writing a quiz.
Topic: ${r.topic.trim()}
Difficulty: ${r.difficulty.name}
$formatRule

Return a JSON object whose "questions" array contains EXACTLY $count different questions. Not fewer, not more. Cover different sub-topics.
$avoid
Rules:
- Write the questions in the same language as the topic.
- For "mcq": provide exactly 4 distinct options and "correctIndex" (0 to 3) of the single correct option.
- For "written": provide a concise "modelAnswer" and no options.
- Questions must be clear, unambiguous and factually correct.
''';
  }

  /// بتحوّل أي خطأ لرسالة مفهومة. في وضع debug بتضيف نص الخطأ الحقيقي
  AppException _mapError(Object e) {
    final text = _errorText(e);

    if (text.contains('app check')) {
      return ServerException(
        message: _withDebug('AI request was blocked by App Check.', e),
        code: 'ai-app-check',
      );
    }

    if (_isOverloaded(e)) {
      return ServerException(
        message: _withDebug(
          'The AI is busy right now. Please try again in a minute.',
          e,
        ),
        code: 'ai-overloaded',
      );
    }

    if (_isRateLimit(e)) {
      return ServerException(
        message: _withDebug(
          'AI limit reached. Please wait a minute and try again.',
          e,
        ),
        code: 'ai-quota',
      );
    }

    if (text.contains('permission') ||
        text.contains('has not been used') ||
        text.contains('not enabled') ||
        text.contains('service_disabled') ||
        text.contains('serviceapinotenabled') ||
        text.contains('api key') ||
        text.contains('invalidapikey')) {
      return ServerException(
        message: _withDebug('AI is not enabled for this project yet.', e),
        code: 'ai-not-enabled',
      );
    }

    if (_isModelUnavailable(e)) {
      return ServerException(
        message: _withDebug('The AI model is not available.', e),
        code: 'ai-model',
      );
    }

    if (text.contains('network') ||
        text.contains('socket') ||
        text.contains('unavailable') ||
        text.contains('failed host lookup')) {
      return NetworkException(message: _withDebug('No connection.', e));
    }

    return ServerException(
      message: _withDebug(
        'Could not generate questions. Please try again.',
        e,
      ),
      code: 'ai-failed',
    );
  }

  String _withDebug(String message, Object e) {
    if (!kDebugMode) return message;
    final detail = e.toString().replaceAll('\n', ' ');
    final short =
        detail.length > 160 ? '${detail.substring(0, 160)}...' : detail;
    return '$message [$short]';
  }
}