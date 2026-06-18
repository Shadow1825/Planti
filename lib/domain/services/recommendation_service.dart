class RecommendationService {
  const RecommendationService();

  static const _healthy = [
    'Mantén el riego regular sin encharcar el sustrato.',
    'Conserva buena iluminación natural indirecta.',
    'Revisa nuevas manchas o cambios de color una vez por semana.',
    'Limpia las hojas con cuidado para favorecer la respiración.',
  ];

  static const _bacterial = [
    'Retira hojas afectadas y deséchalas lejos del cultivo.',
    'Evita mojar el follaje durante el riego.',
    'Desinfecta tijeras y herramientas después de usarlas.',
    'Aísla la planta para reducir contagios mientras observas evolución.',
  ];

  static const _fungal = [
    'Mejora la ventilación alrededor de la planta.',
    'Reduce la humedad ambiental y evita agua acumulada.',
    'Retira tejido dañado con herramientas limpias.',
    'Aplica un fungicida adecuado siguiendo la etiqueta del producto.',
  ];

  static const _general = [
    'Monitorea la hoja durante los próximos días.',
    'Controla humedad del suelo antes de volver a regar.',
    'Retira hojas muy dañadas para reducir propagación.',
    'Consulta a un especialista si el daño avanza con rapidez.',
  ];

  List<String> forDisease(String disease) {
    final normalized = disease.toLowerCase();

    if (normalized.contains('healthy') ||
        normalized.contains('sano') ||
        normalized.contains('saludable')) {
      return _healthy;
    }

    if (normalized.contains('bacteria') || normalized.contains('bacterial')) {
      return _bacterial;
    }

    if (normalized.contains('fung') ||
        normalized.contains('hongo') ||
        normalized.contains('mildew') ||
        normalized.contains('mold') ||
        normalized.contains('blight')) {
      return _fungal;
    }

    return _general;
  }
}
