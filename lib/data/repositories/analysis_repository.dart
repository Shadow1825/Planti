import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/analysis_summary.dart';
import '../../domain/models/plant_analysis.dart';

class AnalysisRepository {
  static const _totalAnalysesKey = 'analysis.total';
  static const _healthyLeavesKey = 'analysis.healthy';
  static const _diseasedLeavesKey = 'analysis.diseased';
  static const _lastConfidenceKey = 'analysis.lastConfidence';
  static const _lastDiseaseKey = 'analysis.lastDisease';

  Future<AnalysisSummary> getSummary() async {
    final preferences = await SharedPreferences.getInstance();

    return AnalysisSummary(
      totalAnalyses: preferences.getInt(_totalAnalysesKey) ?? 0,
      healthyLeaves: preferences.getInt(_healthyLeavesKey) ?? 0,
      diseasedLeaves: preferences.getInt(_diseasedLeavesKey) ?? 0,
      lastConfidence: preferences.getDouble(_lastConfidenceKey) ?? 0,
      lastDisease: preferences.getString(_lastDiseaseKey) ?? 'Ninguna',
    );
  }

  Future<AnalysisSummary> saveResult(PlantAnalysis analysis) async {
    final preferences = await SharedPreferences.getInstance();
    final current = await getSummary();

    final updated = current.copyWith(
      totalAnalyses: current.totalAnalyses + 1,
      healthyLeaves: current.healthyLeaves + (analysis.isHealthy ? 1 : 0),
      diseasedLeaves: current.diseasedLeaves + (analysis.isHealthy ? 0 : 1),
      lastConfidence: analysis.confidence * 100,
      lastDisease: analysis.disease,
    );

    await preferences.setInt(_totalAnalysesKey, updated.totalAnalyses);
    await preferences.setInt(_healthyLeavesKey, updated.healthyLeaves);
    await preferences.setInt(_diseasedLeavesKey, updated.diseasedLeaves);
    await preferences.setDouble(_lastConfidenceKey, updated.lastConfidence);
    await preferences.setString(_lastDiseaseKey, updated.lastDisease);

    return updated;
  }

  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_totalAnalysesKey);
    await preferences.remove(_healthyLeavesKey);
    await preferences.remove(_diseasedLeavesKey);
    await preferences.remove(_lastConfidenceKey);
    await preferences.remove(_lastDiseaseKey);
  }
}
