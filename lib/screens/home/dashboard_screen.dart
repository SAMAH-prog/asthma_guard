import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:asthmaguard2/providers/prediction_provider.dart';
import 'package:asthmaguard2/providers/auth_provider.dart';
import 'package:asthmaguard2/providers/traitement_provider.dart';
import 'package:asthmaguard2/generated/l10n/app_localizations.dart';
import 'package:asthmaguard2/services/pdf_export_service.dart';
import 'dart:async';

class _LuxColors {
  static const Color bgEnd = Color(0xFFEFF7F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF8FAFC);
  static const Color obsidian = Color(0xFF10253F);
  static const Color slateText = Color(0xFF5D6B85);
  static const Color border = Color(0xFFE8EEF5);
  static const Color green = Color(0xFF39B27A);
  static const Color amber = Color(0xFFF5A623);
  static const Color orange = Color(0xFFFF7A3D);
  static const Color red = Color(0xFFE05B5B);
  static const Color blue = Color(0xFF4D84FF);

  static Color riskTint(RiskLevel r) {
    switch (r) {
      case RiskLevel.faible:
        return green;
      case RiskLevel.moyen:
        return amber;
      case RiskLevel.eleve:
        return orange;
      case RiskLevel.critique:
        return red;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Dashboard Screen
// ─────────────────────────────────────────────────────────────────────────────
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PredictionProvider>().fetchPredictions(context);
      context.read<TraitementProvider>().fetchTraitements();
    });
    _startCountdown();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  Future<void> _exportMedicalReport(AppLocalizations l10n) async {
    final auth = context.read<AuthProvider>();
    final languageCode = Localizations.localeOf(context).languageCode;

    await PdfExportService.generateAndSharePdf(
      patientName: auth.user?.userName ?? 'N/A',
      languageCode: languageCode,
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Helper Translation Mappers
  // ─────────────────────────────────────────────────────────────────────────
  String _translateRiskLevel(RiskLevel risk, AppLocalizations l10n) {
    switch (risk) {
      case RiskLevel.faible:
        return l10n.riskLow;
      case RiskLevel.moyen:
        return l10n.riskMedium;
      case RiskLevel.eleve:
        return l10n.riskHigh;
      case RiskLevel.critique:
        return l10n.riskCritical;
    }
  }

  String _translateFactors(String factors, AppLocalizations l10n) {
    return factors
        .replaceAll('Pollution', l10n.factorPollution)
        .replaceAll('Pollen', l10n.factorPollen)
        .replaceAll('FC Élevée', l10n.factorHighHR);
  }

  // ─────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final predictionProvider = context.watch<PredictionProvider>();
    final auth = context.watch<AuthProvider>();
    final traitementProvider = context.watch<TraitementProvider>();
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final pred = predictionProvider.currentPrediction;
    final nextTreatment = traitementProvider.getNextTreatment();
    final screenH = MediaQuery.of(context).size.height;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          await predictionProvider.fetchPredictions(context);
          await traitementProvider.fetchTraitements();
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildHeader(auth, l10n, theme),
                  const SizedBox(height: 18),
                  InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => Navigator.pushNamed(context, '/predictions'),
                    child: _buildOverallRiskCard(
                      pred,
                      theme,
                      l10n,
                      targetHeight: screenH * 0.24,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    l10n.detailsPredictions,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: _LuxColors.obsidian,
                    ),
                  ),
                  const SizedBox(height: 12),
                  IntrinsicHeight(
                    child: Row(
                      children: [
                        Expanded(
                          child: _TappablePredictionCard(
                            title: l10n.risqueLongTerme,
                            value: pred?.longTermRisk ?? 0,
                            color: _LuxColors.blue,
                            unit: '%',
                            onTap: () => Navigator.pushNamed(
                              context,
                              '/predictions',
                              arguments: 'longTerm',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _TappablePredictionCard(
                            title: l10n.criseImminente,
                            value: (pred?.imminentProbability ?? 0) * 100,
                            color: _LuxColors.orange,
                            unit: '%',
                            onTap: () => Navigator.pushNamed(
                              context,
                              '/predictions',
                              arguments: 'imminent',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _TappableEnvCard(
                            risk: pred?.environmentalRisk ?? RiskLevel.faible,
                            label: l10n.risqueEnvironnemental,
                            onTap: () => Navigator.pushNamed(
                              context,
                              '/predictions',
                              arguments: 'environmental',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    l10n.prochainTraitement,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: _LuxColors.obsidian,
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () {
                      if (nextTreatment != null) {
                        Navigator.pushNamed(
                          context,
                          '/traitement_detail',
                          arguments: nextTreatment,
                        );
                      } else {
                        Navigator.pushNamed(context, '/traitements');
                      }
                    },
                    child: _buildNextTreatmentCard(nextTreatment, theme, l10n),
                  ),
                  const SizedBox(height: 18),
                  _buildExportTile(l10n),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    AuthProvider auth,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${l10n.hello}, ${auth.user?.userName ?? 'User'}',
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: _LuxColors.obsidian,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.dashboardSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: _LuxColors.slateText,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _LuxColors.surfaceAlt,
              shape: BoxShape.circle,
              border: Border.all(color: _LuxColors.border),
            ),
            child: const Icon(
              Icons.calendar_month_outlined,
              color: _LuxColors.obsidian,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Luxury Overall Risk Card
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildOverallRiskCard(
    CombinedPrediction? pred,
    ThemeData theme,
    AppLocalizations l10n, {
    required double targetHeight,
  }) {
    final risk = pred?.overallRisk ?? RiskLevel.faible;
    final percent = (pred?.longTermRisk ?? 0).clamp(0, 100).toInt();
    final tint = _LuxColors.riskTint(risk);

    return Container(
      height: targetHeight.clamp(180.0, 260.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            tint.withValues(alpha: 0.08),
            _LuxColors.surface,
            _LuxColors.bgEnd,
          ],
        ),
        border: Border.all(color: _LuxColors.border, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: tint.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      l10n.overallRisk.toUpperCase(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: tint,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _translateRiskLevel(risk, l10n),
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: tint,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (pred?.topFactors != null)
                    Text(
                      _translateFactors(pred!.topFactors, l10n),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: _LuxColors.slateText,
                        height: 1.4,
                      ),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.bubble_chart, size: 16, color: tint),
                      const SizedBox(width: 6),
                      Text(
                        '${(pred?.imminentProbability ?? 0) * 100}% ${l10n.criseImminente.toLowerCase()}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: tint,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            SizedBox(
              height: 104,
              width: 104,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: percent / 100,
                    strokeWidth: 9,
                    backgroundColor: _LuxColors.border,
                    valueColor: AlwaysStoppedAnimation<Color>(tint),
                    strokeCap: StrokeCap.round,
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$percent%',
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: tint,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.riskScore,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: _LuxColors.slateText,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Treatment card
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildNextTreatmentCard(
    dynamic treatment,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    if (treatment == null) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: _LuxColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: _LuxColors.border),
        ),
        child: Center(
          child: Text(
            l10n.aucunTraitement,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: _LuxColors.slateText,
            ),
          ),
        ),
      );
    }

    int dosageCount = 0;
    if (treatment.dosage != null) {
      dosageCount =
          int.tryParse(treatment.dosage!.replaceAll(RegExp(r'[^0-9]'), '')) ??
          0;
    }

    final now = DateTime.now();
    final seconds = 3600 - (now.minute * 60 + now.second) % 3600;
    final hours = seconds ~/ 3600;
    final mins = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    final timeString = hours > 0
        ? l10n.timeRemainingHoursMins(hours, mins)
        : l10n.timeRemainingMinsSecs(mins, secs);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _LuxColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _LuxColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F10253F),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _LuxColors.blue.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.medication_liquid_outlined,
              color: _LuxColors.blue,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  treatment.nom ?? l10n.traitements,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: _LuxColors.obsidian,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (treatment.dosage != null)
                  Text(
                    l10n.dosagePuffs(dosageCount),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: _LuxColors.slateText,
                    ),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                timeString,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: _LuxColors.blue,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                l10n.remaining,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: _LuxColors.slateText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Export tile
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildExportTile(AppLocalizations l10n) {
    return Material(
      color: _LuxColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _exportMedicalReport(l10n),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _LuxColors.border),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _LuxColors.blue.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.ios_share_outlined,
                  size: 18,
                  color: _LuxColors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                l10n.exportMedicalReport,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _LuxColors.obsidian,
                  letterSpacing: 0.1,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.chevron_right,
                size: 18,
                color: _LuxColors.slateText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tappable Prediction Card
// ─────────────────────────────────────────────────────────────────────────────
class _TappablePredictionCard extends StatelessWidget {
  const _TappablePredictionCard({
    required this.title,
    required this.value,
    required this.color,
    required this.unit,
    required this.onTap,
  });

  final String title;
  final double value;
  final Color color;
  final String unit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _LuxColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _LuxColors.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _LuxColors.slateText,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 8),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: value.toStringAsFixed(0),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                    TextSpan(
                      text: unit,
                      style: TextStyle(
                        fontSize: 12,
                        color: color.withValues(alpha: 0.7),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tappable Environmental Card
// ─────────────────────────────────────────────────────────────────────────────
class _TappableEnvCard extends StatelessWidget {
  const _TappableEnvCard({
    required this.risk,
    required this.label,
    required this.onTap,
  });

  final RiskLevel risk;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = _LuxColors.riskTint(risk);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _LuxColors.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: _LuxColors.slateText,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 8),
              Icon(Icons.eco_outlined, size: 26, color: color),
              const SizedBox(height: 4),
              Text(
                _translateRiskLevel(risk, AppLocalizations.of(context)!),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Same translation mapper logic for the Environmental Card
  String _translateRiskLevel(RiskLevel risk, AppLocalizations l10n) {
    switch (risk) {
      case RiskLevel.faible:
        return l10n.riskLow;
      case RiskLevel.moyen:
        return l10n.riskMedium;
      case RiskLevel.eleve:
        return l10n.riskHigh;
      case RiskLevel.critique:
        return l10n.riskCritical;
    }
  }
}
