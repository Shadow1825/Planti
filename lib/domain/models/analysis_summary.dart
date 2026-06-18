class AnalysisSummary {
  const AnalysisSummary({
    required this.totalAnalyses,
    required this.healthyLeaves,
    required this.diseasedLeaves,
    required this.lastConfidence,
    required this.lastDisease,
  });

  const AnalysisSummary.empty()
      : totalAnalyses = 0,
        healthyLeaves = 0,
        diseasedLeaves = 0,
        lastConfidence = 0,
        lastDisease = 'Ninguna';

  final int totalAnalyses;
  final int healthyLeaves;
  final int diseasedLeaves;
  final double lastConfidence;
  final String lastDisease;

  AnalysisSummary copyWith({
    int? totalAnalyses,
    int? healthyLeaves,
    int? diseasedLeaves,
    double? lastConfidence,
    String? lastDisease,
  }) {
    return AnalysisSummary(
      totalAnalyses: totalAnalyses ?? this.totalAnalyses,
      healthyLeaves: healthyLeaves ?? this.healthyLeaves,
      diseasedLeaves: diseasedLeaves ?? this.diseasedLeaves,
      lastConfidence: lastConfidence ?? this.lastConfidence,
      lastDisease: lastDisease ?? this.lastDisease,
    );
  }
}
