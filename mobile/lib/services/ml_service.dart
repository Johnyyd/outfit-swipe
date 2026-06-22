import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import '../models/clothing_item.dart';

class MLService {
  static MLService? _instance;
  late Interpreter _interpreter;
  List<String> _labels = [];
  bool _isInitialized = false;

  MLService._();

  static MLService get instance {
    _instance ??= MLService._();
    return _instance!;
  }

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _interpreter = await Interpreter.fromAsset('assets/models/clothing_model.tflite');

      final labelsData = await rootBundle.loadString('assets/models/coco_labels.txt');
      _labels = labelsData.split('\n').where((l) => l.isNotEmpty).toList();

      _isInitialized = true;
      print('ML Service initialized: ${_labels.length} labels loaded');
    } catch (e) {
      print('Failed to initialize ML Service: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> detectClothing(File imageFile) async {
    if (!_isInitialized) await initialize();

    final bytes = await imageFile.readAsBytes();
    final image = img.decodeImage(bytes);
    if (image == null) throw Exception('Failed to decode image');

    final resized = img.copyResize(image, width: 300, height: 300);

    final input = _preprocessImage(resized);

    final outputLocations = List.generate(1, (_) => List.generate(10, (_) => List.filled(4, 0.0)));
    final outputClasses = List.generate(1, (_) => List.filled(10, 0.0));
    final outputScores = List.generate(1, (_) => List.filled(10, 0.0));
    final numDetections = List.generate(1, (_) => [0.0]);

    _interpreter.runForMultipleInputs(
      [input],
      {
        0: outputLocations,
        1: outputClasses,
        2: outputScores,
        3: numDetections,
      },
    );

    final results = _parseDetections(outputLocations, outputClasses, outputScores, numDetections);

    return results;
  }

  Map<String, dynamic> _parseDetections(
    List<List<List<double>>> locations,
    List<List<double>> classes,
    List<List<double>> scores,
    List<List<double>> numDetections,
  ) {
    final count = numDetections[0][0].toInt().clamp(0, 10);
    double bestScore = 0;
    String bestLabel = '';
    Map<String, dynamic>? bestDetection;

    for (var i = 0; i < count; i++) {
      final score = scores[0][i];
      final classIdx = classes[0][i].toInt();

      if (score > bestScore && classIdx < _labels.length) {
        bestScore = score;
        bestLabel = _labels[classIdx];
        bestDetection = {
          'label': bestLabel,
          'classIndex': classIdx,
          'confidence': score,
          'boundingBox': {
            'ymin': locations[0][i][0],
            'xmin': locations[0][i][1],
            'ymax': locations[0][i][2],
            'xmax': locations[0][i][3],
          },
        };
      }
    }

    final category = _mapToClothingCategory(bestLabel);

    return {
      'category': category,
      'confidence': bestScore,
      'colors': [ColorFamily.black, ColorFamily.white],
      'style': ClothingStyle.casual,
      'detection': bestDetection,
    };
  }

  ClothingCategory _mapToClothingCategory(String label) {
    final lowerLabel = label.toLowerCase();

    if (lowerLabel.contains('tie')) return ClothingCategory.accessory;
    if (lowerLabel.contains('backpack') || lowerLabel.contains('handbag')) {
      return ClothingCategory.bag;
    }
    if (lowerLabel.contains('suitcase')) return ClothingCategory.bag;
    if (lowerLabel.contains('hat') || lowerLabel.contains('cap')) return ClothingCategory.hat;
    if (lowerLabel.contains('shoe') || lowerLabel.contains('sneaker')) return ClothingCategory.shoes;
    if (lowerLabel.contains('sunglasses') || lowerLabel.contains('glasses')) {
      return ClothingCategory.accessory;
    }
    if (lowerLabel.contains('watch')) return ClothingCategory.jewelry;
    if (lowerLabel.contains('person')) return ClothingCategory.top;

    return ClothingCategory.top;
  }

  Float32List _preprocessImage(img.Image image) {
    final inputBuffer = Float32List(1 * 300 * 300 * 3);
    var index = 0;

    for (var y = 0; y < 300; y++) {
      for (var x = 0; x < 300; x++) {
        final pixel = image.getPixel(x, y);
        inputBuffer[index++] = pixel.r / 255.0;
        inputBuffer[index++] = pixel.g / 255.0;
        inputBuffer[index++] = pixel.b / 255.0;
      }
    }

    return inputBuffer;
  }

  List<ClothingItem> detectMultipleItems(File imageFile) {
    return [];
  }

  void dispose() {
    _interpreter.close();
    _isInitialized = false;
  }
}
