import 'package:flutter_test/flutter_test.dart';
import 'package:planti/domain/models/plant_analysis.dart';
import 'package:planti/domain/services/recommendation_service.dart';

void main() {
  group('PlantAnalysis', () {
    test('detecta hojas saludables por clase healthy', () {
      const analysis = PlantAnalysis(
        disease: 'Healthy',
        confidence: 0.92,
        recommendations: [],
      );

      expect(analysis.isHealthy, isTrue);
      expect(analysis.risk, PlantRisk.healthy);
    });

    test('calcula riesgo alto con confianza mayor a 80%', () {
      const analysis = PlantAnalysis(
        disease: 'Leaf Mold',
        confidence: 0.86,
        recommendations: [],
      );

      expect(analysis.risk, PlantRisk.high);
    });
  });

  group('RecommendationService', () {
    test('entrega recomendaciones para hongos', () {
      final recommendations =
          RecommendationService().forDisease('Powdery Mildew');

      expect(recommendations, isNotEmpty);
      expect(
        recommendations
            .any((text) => text.toLowerCase().contains('ventilación')),
        isTrue,
      );
    });
  });
}
