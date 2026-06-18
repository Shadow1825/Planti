import 'dart:io';

import 'package:flutter/material.dart';

import '../core/config/app_config.dart';
import '../data/repositories/analysis_repository.dart';
import '../domain/models/plant_analysis.dart';
import '../domain/services/recommendation_service.dart';
import '../services/roboflow_service.dart';
import '../utils/app_colors.dart';
import '../widgets/modern_card.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({
    super.key,
    required this.image,
  });

  final File image;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final _repository = AnalysisRepository();
  late final RoboflowService _roboflowService;

  bool _loading = true;
  PlantAnalysis _analysis = const PlantAnalysis.empty();
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _roboflowService = RoboflowService(
      config: AppConfig.fromEnvironment(),
      recommendationService: const RecommendationService(),
    );
    _analyzeImage();
  }

  Future<void> _analyzeImage() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final analysis = await _roboflowService.analyzeImage(widget.image);

      if (!mounted) return;

      if (analysis.disease != 'Sin detección') {
        await _repository.saveResult(analysis);
      }

      setState(() {
        _analysis = analysis;
        _loading = false;
      });
    } on RoboflowException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Resultado',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        widget.image,
                        height: 280,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (_errorMessage != null)
                      _ErrorState(
                        message: _errorMessage!,
                        onRetry: _analyzeImage,
                      )
                    else ...[
                      _DiagnosisCard(analysis: _analysis),
                      const SizedBox(height: 18),
                      _RecommendationsCard(analysis: _analysis),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}

class _DiagnosisCard extends StatelessWidget {
  const _DiagnosisCard({required this.analysis});

  final PlantAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    final risk = analysis.risk;

    return ModernCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            analysis.disease,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.text,
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 10),
          Text(
            'Confianza: ${(analysis.confidence * 100).toStringAsFixed(1)}%',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.mutedText,
                ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: risk.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.shield_outlined, color: risk.color),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    risk.label,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: risk.color,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecommendationsCard extends StatelessWidget {
  const _RecommendationsCard({required this.analysis});

  final PlantAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recomendaciones',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.text,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 16),
          ...analysis.recommendations.map(
            (recommendation) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: AppColors.healthy,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      recommendation,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.text,
                            height: 1.35,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: AppColors.highRisk, size: 34),
          const SizedBox(height: 12),
          Text(
            'No se pudo analizar',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.text,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.mutedText,
                  height: 1.35,
                ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }
}
