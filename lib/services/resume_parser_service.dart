import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:docx_to_text/docx_to_text.dart';

final resumeParserProvider = Provider((ref) => ResumeParserService());

class ResumeParserService {
  Future<String> extractText(Uint8List bytes, String extension) async {
    try {
      if (extension == 'pdf') {
        return _extractFromPdf(bytes);
      } else if (extension == 'docx') {
        return _extractFromDocx(bytes);
      } else if (extension == 'txt') {
        return _normalizeText(utf8.decode(bytes));
      }
      throw Exception('Unsupported file format');
    } catch (e) {
      throw Exception('Failed to extract text: $e');
    }
  }

  String _extractFromPdf(Uint8List bytes) {
    final PdfDocument document = PdfDocument(inputBytes: bytes);
    final PdfTextExtractor extractor = PdfTextExtractor(document);
    String text = extractor.extractText();
    document.dispose();
    return _normalizeText(text);
  }

  String _extractFromDocx(Uint8List bytes) {
    final text = docxToText(bytes);
    return _normalizeText(text);
  }

  String _normalizeText(String text) {
    // Basic normalization: remove extra spaces, formatting artifacts
    return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
