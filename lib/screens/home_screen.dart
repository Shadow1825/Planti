import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/repositories/analysis_repository.dart';
import '../domain/models/analysis_summary.dart';
import '../utils/app_colors.dart';
import '../widgets/metric_card.dart';
import '../widgets/modern_card.dart';
import '../widgets/start_card.dart';
import 'dashboard_screen.dart';
import 'result_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _picker = ImagePicker();
  final _repository = AnalysisRepository();

  late Future<AnalysisSummary> _summaryFuture;

  @override
  void initState() {
    super.initState();
    _summaryFuture = _repository.getSummary();
  }

  void _refreshSummary() {
    setState(() {
      _summaryFuture = _repository.getSummary();
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(
      source: source,
      imageQuality: 75,
      maxWidth: 1600,
    );

    if (pickedFile == null || !mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(image: File(pickedFile.path)),
      ),
    );

    if (mounted) {
      _refreshSummary();
    }
  }

  Future<void> _openDashboard() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DashboardScreen()),
    );

    if (mounted) {
      _refreshSummary();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Planti',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: _refreshSummary,
            icon: const Icon(Icons.refresh),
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
                  _Header(summary: summary),
                  const SizedBox(height: 22),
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
                          label: 'Última confianza',
                          value:
                              '${summary.lastConfidence.toStringAsFixed(1)}%',
                          icon: Icons.speed_outlined,
                          color: AppColors.moderate,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Nuevo diagnóstico',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.text,
                        ),
                  ),
                  const SizedBox(height: 12),
                  StartCard(
                    icon: Icons.photo_camera_outlined,
                    title: 'Tomar foto',
                    subtitle: 'Usa la cámara para revisar una hoja en vivo.',
                    color: AppColors.primary,
                    onTap: () => _pickImage(ImageSource.camera),
                  ),
                  const SizedBox(height: 12),
                  StartCard(
                    icon: Icons.photo_library_outlined,
                    title: 'Elegir de galería',
                    subtitle: 'Analiza una imagen guardada en el dispositivo.',
                    color: AppColors.accent,
                    onTap: () => _pickImage(ImageSource.gallery),
                  ),
                  const SizedBox(height: 12),
                  StartCard(
                    icon: Icons.dashboard_outlined,
                    title: 'Ver dashboard',
                    subtitle: 'Consulta el historial local de diagnósticos.',
                    color: AppColors.secondary,
                    onTap: _openDashboard,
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

class _Header extends StatelessWidget {
  const _Header({required this.summary});

  final AnalysisSummary summary;

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child:
                    const Icon(Icons.local_florist, color: AppColors.primary),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Local',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.mutedText,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Diagnóstico vegetal',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppColors.text,
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Analiza hojas, guarda el historial en el dispositivo y revisa señales de riesgo con recomendaciones prácticas.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.mutedText,
                  height: 1.35,
                ),
          ),
          const SizedBox(height: 16),
          Text(
            'Último resultado: ${summary.lastDisease}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.text,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
