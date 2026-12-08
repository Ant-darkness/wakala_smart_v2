import 'dart:convert';
import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

class ExportService {
  ExportService();

  Future<ShareResult> shareText({required String text, String? subject}) async {
    if (text.trim().isEmpty) {
      throw ArgumentError('Export content cannot be empty.');
    }

    return SharePlus.instance.share(ShareParams(text: text, subject: subject));
  }

  Future<ShareResult> shareCsv({
    required String fileName,
    required List<List<Object?>> rows,
    String? text,
  }) async {
    if (rows.isEmpty) {
      throw ArgumentError('CSV data cannot be empty.');
    }

    final csvContent = rows.map(_encodeCsvRow).join('\r\n');

    return _shareBytes(
      fileName: _normalizeFileName(fileName, 'csv'),
      bytes: Uint8List.fromList(utf8.encode('\uFEFF$csvContent')),
      mimeType: 'text/csv',
      text: text,
    );
  }

  Future<ShareResult> shareJson({
    required String fileName,
    required Object data,
    String? text,
  }) async {
    final jsonContent = const JsonEncoder.withIndent('  ').convert(data);

    return _shareBytes(
      fileName: _normalizeFileName(fileName, 'json'),
      bytes: Uint8List.fromList(utf8.encode(jsonContent)),
      mimeType: 'application/json',
      text: text,
    );
  }

  Future<ShareResult> shareBytes({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? text,
  }) async {
    if (bytes.isEmpty) {
      throw ArgumentError('Export file cannot be empty.');
    }

    return _shareBytes(
      fileName: fileName,
      bytes: bytes,
      mimeType: mimeType,
      text: text,
    );
  }

  Future<ShareResult> _shareBytes({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? text,
  }) {
    final safeName = _sanitizeFileName(fileName);

    return SharePlus.instance.share(
      ShareParams(
        text: text,
        files: [XFile.fromData(bytes, mimeType: mimeType)],
        fileNameOverrides: [safeName],
      ),
    );
  }

  String _encodeCsvRow(List<Object?> values) {
    return values.map(_encodeCsvValue).join(',');
  }

  String _encodeCsvValue(Object? value) {
    if (value == null) return '';

    final text = value.toString();

    final escaped = text.replaceAll('"', '""');

    final requiresQuotes =
        text.contains(',') ||
        text.contains('"') ||
        text.contains('\n') ||
        text.contains('\r');

    return requiresQuotes ? '"$escaped"' : escaped;
  }

  String _normalizeFileName(String fileName, String extension) {
    final name = fileName.trim();

    if (name.isEmpty) {
      throw ArgumentError('File name cannot be empty.');
    }

    if (name.toLowerCase().endsWith('.$extension')) {
      return name;
    }

    return '$name.$extension';
  }

  String _sanitizeFileName(String fileName) {
    final sanitized = fileName.trim().replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');

    if (sanitized.isEmpty) {
      throw ArgumentError('Invalid export file name.');
    }

    return sanitized;
  }
}
