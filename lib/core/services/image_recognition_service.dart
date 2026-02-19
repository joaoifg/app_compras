import 'dart:io';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import '../utils/logger.dart';

/// Serviço para reconhecer objetos em imagens usando ML Kit
class ImageRecognitionService {
  final ImageLabeler _imageLabeler;

  ImageRecognitionService()
      : _imageLabeler = ImageLabeler(
          options: ImageLabelerOptions(
            confidenceThreshold: 0.5, // 50% de confiança mínimo
          ),
        );

  /// Reconhece objetos/produtos em uma imagem
  /// Retorna lista de labels com confiança > 50%
  Future<List<ImageLabel>> recognizeImage(File imageFile) async {
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final labels = await _imageLabeler.processImage(inputImage);
      
      appLogger.i('Reconhecimento encontrou ${labels.length} objetos');
      
      return labels;
    } catch (e) {
      appLogger.e('Erro ao processar reconhecimento de imagem: $e');
      return [];
    }
  }

  /// Filtra labels que podem ser produtos de supermercado
  List<String> filterProductLabels(List<ImageLabel> labels) {
    // Palavras-chave comuns de produtos de supermercado
    final productKeywords = [
      'food',
      'beverage',
      'drink',
      'bottle',
      'can',
      'package',
      'container',
      'box',
      'bag',
      'milk',
      'bread',
      'fruit',
      'vegetable',
      'meat',
      'snack',
      'cereal',
      'pasta',
      'rice',
      'sauce',
      'condiment',
    ];

    final productLabels = <String>[];

    for (final label in labels) {
      final labelText = label.label.toLowerCase();
      
      // Verifica se o label contém palavras-chave de produtos
      final isProduct = productKeywords.any(
        (keyword) => labelText.contains(keyword),
      );

      if (isProduct && label.confidence > 0.5) {
        productLabels.add(label.label);
      }
    }

    return productLabels;
  }

  void dispose() {
    _imageLabeler.close();
  }
}
