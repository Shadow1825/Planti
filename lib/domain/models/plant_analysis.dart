import 'package:flutter/material.dart';

enum PlantRisk {
  healthy,
  low,
  moderate,
  high,
  unknown;

  String get label {
    switch (this) {
      case PlantRisk.healthy:
        return 'Planta saludable';
      case PlantRisk.low:
        return 'Riesgo bajo';
      case PlantRisk.moderate:
        return 'Riesgo moderado';
      case PlantRisk.high:
        return 'Riesgo alto';
      case PlantRisk.unknown:
        return 'Sin detección';
    }
  }

  Color get color {
    switch (this) {
      case PlantRisk.healthy:
        return const Color(0xFF168A4A);
      case PlantRisk.low:
        return const Color(0xFF9A7B00);
      case PlantRisk.moderate:
        return const Color(0xFFD66B00);
      case PlantRisk.high:
        return const Color(0xFFC7352B);
      case PlantRisk.unknown:
        return const Color(0xFF667085);
    }
  }
}

class PlantAnalysis {
  const PlantAnalysis({
    required this.disease,
    required this.confidence,
    required this.recommendations,
  });

  const PlantAnalysis.empty()
      : disease = 'Sin detección',
        confidence = 0,
        recommendations = const [
          'Intenta tomar otra foto con buena luz y la hoja completa visible.',
        ];

  final String disease;
  final double confidence;
  final List<String> recommendations;

  bool get isHealthy {
    final normalized = disease.toLowerCase();
    return normalized.contains('healthy') ||
        normalized.contains('sano') ||
        normalized.contains('saludable');
  }

  PlantRisk get risk {
    if (disease == 'Sin detección') return PlantRisk.unknown;
    if (isHealthy) return PlantRisk.healthy;

    final percentage = confidence * 100;
    if (percentage >= 80) return PlantRisk.high;
    if (percentage >= 50) return PlantRisk.moderate;
    return PlantRisk.low;
  }
}
