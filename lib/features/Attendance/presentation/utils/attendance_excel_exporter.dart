
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';

import 'package:nctu_app/features/Sessions/domain/entities/session_entity.dart';
import 'package:nctu_app/features/Sessions/presentation/providers/attendance_history_provider.dart';

class AttendanceExcelExporter {
  const AttendanceExcelExporter._();

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static String statusLabel(StudentAttendanceState state) {
    switch (state) {
      case StudentAttendanceState.present:
        return 'Present';
      case StudentAttendanceState.absent:
        return 'Absent';
      case StudentAttendanceState.rejected:
        return 'Rejected';
      case StudentAttendanceState.notCheckedIn:
        return 'Not Checked In';
    }
  }

  static Future<String?> export({
    required SessionEntity session,
    required SessionAttendanceSummary summary,
  }) async {
    final excel = Excel.createExcel();

    const sheetName = 'Attendance';
    excel.rename(excel.getDefaultSheet()!, sheetName);

    final sheet = excel[sheetName];

    final d = session.startedAt;

    final date =
        '${d.day} ${_months[d.month - 1]} ${d.year}';

    final hour = d.hour.toString().padLeft(2, '0');
    final minute = d.minute.toString().padLeft(2, '0');

    final boldStyle = CellStyle(bold: true);

    final headerStyle = CellStyle(
      bold: true,
      backgroundColorHex: ExcelColor.fromHexString('#E5E7D9'),
    );

    // Session Information
    final infoRows = [
      ['Class', session.className],
      ['Date', date],
      ['Time', '$hour:$minute'],
      ['Session Type', session.modeLabel],
      ['Duration', '${session.durationSeconds ~/ 60} minutes'],
      ['Radius', '${session.radiusMeters} meters'],
    ];

    for (final row in infoRows) {
      sheet.appendRow([
        TextCellValue(row[0]),
        TextCellValue(row[1]),
      ]);
    }

    // Attendance Summary
    final summaryRows = [
      ['Present', summary.present],
      ['Absent', summary.absent],
      ['Rejected', summary.rejected],
      ['Not Checked In', summary.notCheckedIn],
      ['Total Students', summary.total],
    ];

for (final row in summaryRows) {
  sheet.appendRow([
    TextCellValue(row[0].toString()),
    IntCellValue(row[1] as int),
  ]);
}

    // Bold information labels
    for (int r = 0; r < 11; r++) {
      sheet
          .cell(
            CellIndex.indexByColumnRow(
              columnIndex: 0,
              rowIndex: r,
            ),
          )
          .cellStyle = boldStyle;
    }

    sheet.appendRow([TextCellValue('')]);

    // Students Table
    final headerRow = sheet.maxRows;

    sheet.appendRow([
      TextCellValue('#'),
      TextCellValue('Student Name'),
      TextCellValue('Student ID'),
      TextCellValue('Status'),
    ]);

    for (int c = 0; c < 4; c++) {
      sheet
          .cell(
            CellIndex.indexByColumnRow(
              columnIndex: c,
              rowIndex: headerRow,
            ),
          )
          .cellStyle = headerStyle;
    }

    // Present first, then other states
    final ordered = [
      ...summary.records.where(
        (r) => r.state == StudentAttendanceState.present,
      ),
      ...summary.records.where(
        (r) => r.state == StudentAttendanceState.absent,
      ),
      ...summary.records.where(
        (r) => r.state == StudentAttendanceState.rejected,
      ),
      ...summary.records.where(
        (r) => r.state == StudentAttendanceState.notCheckedIn,
      ),
    ];

    for (int i = 0; i < ordered.length; i++) {
      final record = ordered[i];

      final name = record.student.fullName.trim();

      sheet.appendRow([
        IntCellValue(i + 1),
        TextCellValue(
          name.isEmpty ? 'Unknown Student' : name,
        ),
        TextCellValue(record.student.uid),
        TextCellValue(statusLabel(record.state)),
      ]);
    }

    sheet.setColumnWidth(0, 18);
    sheet.setColumnWidth(1, 32);
    sheet.setColumnWidth(2, 28);
    sheet.setColumnWidth(3, 24);

    final bytes = excel.save();

    if (bytes == null) {
      throw Exception('Could not create the Excel file');
    }

    final safeClass = session.className.replaceAll(
      RegExp(r'[^\w\-]+'),
      '_',
    );

    // Include time and session ID to avoid duplicate file names.
    final safeSessionId = session.id.length > 6
        ? session.id.substring(0, 6)
        : session.id;

    final fileName =
        'attendance_${safeClass}_${d.year}-${d.month}-${d.day}_${hour}-${minute}_$safeSessionId';

    // Save and return the actual saved location.
final savedPath = await FileSaver.instance.saveFile(
  name: fileName,
  bytes: Uint8List.fromList(bytes),
  ext: 'xlsx',
  mimeType: MimeType.microsoftExcel,
);

if (savedPath.isEmpty) {
  throw Exception('Failed to save Excel file.');
}

debugPrint('Excel saved successfully at: $savedPath');

return savedPath;
  }
}
