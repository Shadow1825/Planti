import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'package:flutter_image_compress/flutter_image_compress.dart';

import '../core/config/app_config.dart';
import '../domain/models/plant_analysis.dart';
import '../domain/services/recommendation_service.dart';

class RoboflowException implements Exception {
  const RoboflowException(this.message);

  final String message;

  @override
  String toString() => message;
}

class RoboflowService {
  const RoboflowService({
    required AppConfig config,
    required RecommendationService recommendationService,
    http.Client? client,
  })  : _config = config,
        _recommendationService = recommendationService,
        _client = client;

  final AppConfig _config;
  final RecommendationService _recommendationService;
  final http.Client? _client;

  Future<PlantAnalysis> analyzeImage(File imageFile) async {
    if (!_config.canUseRoboflow) {
      throw const RoboflowException(
        'Falta configurar ROBOFLOW_API_KEY para analizar imágenes.',
      );
    }

    final compressedImage = await FlutterImageCompress.compressAndGetFile(
      imageFile.path,
      '${imageFile.path}_compressed.jpg',
      quality: 45,
    );

    final bytes = compressedImage != null
        ? await compressedImage.readAsBytes()
        : await imageFile.readAsBytes();
    final client = _client ?? http.Client();

    try {
      final response = await client.post(
        _config.roboflowUri,
        headers: const {'Content-Type': 'application/x-www-form-urlencoded'},
        body: base64Encode(bytes),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw RoboflowException(
          'Roboflow respondió con estado ${response.statusCode}.',
        );
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final predictions = decoded['predictions'];

      if (predictions is! List || predictions.isEmpty) {
        return const PlantAnalysis.empty();
      }

      final firstPrediction = predictions.first as Map<String, dynamic>;
      final disease = firstPrediction['class']?.toString() ?? 'Sin detección';
      final confidenceValue = firstPrediction['confidence'];
      final confidence =
          confidenceValue is num ? confidenceValue.toDouble() : 0.0;

      return PlantAnalysis(
        disease: disease,
        confidence: confidence,
        recommendations: _recommendationService.forDisease(disease),
      );
    } on RoboflowException {
      rethrow;
    } catch (_) {
      throw const RoboflowException(
        'No se pudo analizar la imagen. Revisa tu conexión e inténtalo otra vez.',
      );
    } finally {
      if (_client == null) {
        client.close();
      }
    }
  }
}
