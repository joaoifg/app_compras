import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../utils/logger.dart';

/// Serviço para extrair texto de imagens usando OCR (ML Kit)
class OCRService {
  final TextRecognizer _textRecognizer;

  OCRService() : _textRecognizer = TextRecognizer();

  /// Extrai texto de uma imagem
  /// Retorna o texto encontrado ou null se houver erro
  Future<String?> extractTextFromImage(File imageFile) async {
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final recognizedText = await _textRecognizer.processImage(inputImage);
      
      final text = recognizedText.text.trim();
      appLogger.i('OCR extraiu texto: ${text.substring(0, text.length > 100 ? 100 : text.length)}...');
      
      return text.isNotEmpty ? text : null;
    } catch (e) {
      appLogger.e('Erro ao processar OCR: $e');
      return null;
    }
  }

  /// Extrai possíveis nomes de produtos do texto OCR
  /// Tenta identificar linhas que podem ser nomes de produtos
  List<String> extractPossibleProductNames(String ocrText) {
    final lines = ocrText.split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    // Filtra linhas que parecem nomes de produtos
    // Remove linhas muito curtas (< 3 caracteres) ou muito longas (> 50 caracteres)
    // Remove linhas que parecem números/preços
    final productNames = <String>[];
    
    for (final line in lines) {
      if (line.length >= 3 && line.length <= 50) {
        // Remove linhas que são principalmente números/preços
        final numbersOnly = RegExp(r'^[\d\s,\.R\$]+$');
        if (!numbersOnly.hasMatch(line)) {
          // Remove caracteres especiais comuns de OCR
          final cleaned = line
              .replaceAll(RegExp(r'[^\w\s]'), ' ')
              .replaceAll(RegExp(r'\s+'), ' ')
              .trim();
          
          if (cleaned.length >= 3) {
            productNames.add(cleaned);
          }
        }
      }
    }

    // Retorna até 5 nomes mais prováveis
    return productNames.take(5).toList();
  }

  void dispose() {
    _textRecognizer.close();
  }
}
