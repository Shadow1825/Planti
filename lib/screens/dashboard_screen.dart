import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../data/repositories/analysis_repository.dart';
import '../domain/models/analysis_summary.dart';
import '../utils/app_colors.dart';
import '../widgets/metric_card.dart';
import '../widgets/modern_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _repository = AnalysisRepository();
  late Future<AnalysisSummary> _summaryFuture;

  @override
  void initState() {
    super.initState();
    _summaryFuture = _repository.getSummary();
  }

  void _refresh() {
    setState(() {
      _summaryFuture = _repository.getSummary();
    });
  }

  Future<void> _clearHistory() async {
    await _repository.clear();
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Dashboard',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Limpiar historial',
            onPressed: _clearHistory,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<AnalysisSummary>(
          future: _summaryFuture,
          builder: (context, snapshot) {
            final summary = snapshot.data ?? const AnalysisSummary.empty();

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: MetricCard(
                          label: 'Análisis',
                          value: summary.totalAnalyses.toString(),
                          icon: Icons.analytics_outlined,
                          color: AppColors.accent,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: MetricCard(
                          label: 'Sanas',
                          value: summary.healthyLeaves.toString(),
                          icon: Icons.eco_outlined,
                          color: AppColors.healthy,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: MetricCard(
                          label: 'Con alerta',
                          value: summary.diseasedLeaves.toString(),
                          icon: Icons.warning_amber_outlined,
                          color: AppColors.highRisk,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: MetricCard(
                          label: 'Riesgo',
                          value:
                              '${summary.lastConfidence.toStringAsFixed(1)}%',
                          icon: Icons.speed_outlined,
                          color: AppColors.moderate,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  ModernCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Último diagnóstico',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: AppColors.text,
                                    fontWeight: FontWeight.w800,
                                  ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          summary.lastDisease,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                color: AppColors.text,
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  ModernCard(
                    child: SizedBox(
                      height: 290,
                      child: summary.totalAnalyses == 0
                          ? const _EmptyChart()
                          : PieChart(
                              PieChartData(
                                centerSpaceRadius: 42,
                                sectionsSpace: 3,
                                sections: [
                                  PieChartSectionData(
                                    value: summary.healthyLeaves.toDouble(),
                                    title: 'Sanas',
                                    radius: 88,
                                    color: AppColors.healthy,
                                    titleStyle: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  PieChartSectionData(
                                    value: summary.diseasedLeaves.toDouble(),
                                    title: 'Alertas',
                                    radius: 88,
                                    color: AppColors.highRisk,
                                    titleStyle: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _EmptyChart extends StatelessWidget {
  const _EmptyChart();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.insights_outlined,
            size: 42,
            color: AppColors.mutedText,
          ),
          const SizedBox(height: 12),
          Text(
            'Sin análisis registrados',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.text,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Los resultados aparecerán aquí después del primer diagnóstico.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.mutedText,
                ),
          ),
        ],
      ),
    );
  }
}
