import 'package:flutter/material.dart';
import 'package:asthmaguard2/generated/l10n/app_localizations.dart';

class PredictionScreen extends StatelessWidget {
  const PredictionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selectedRiskTab =
        ModalRoute.of(context)?.settings.arguments as String? ?? 'longTerm';

    int initialIndex = 0;
    if (selectedRiskTab == 'imminent') initialIndex = 1;
    if (selectedRiskTab == 'environmental') initialIndex = 2;

    return DefaultTabController(
      initialIndex: initialIndex,
      length: 3,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverAppBar(
              pinned: true,
              floating: true,
              expandedHeight: 140,
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              surfaceTintColor: Colors.transparent,
              title: Text(
                l10n.predictionTitle,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF0F3650), Color(0xFF1E6F7A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 72, 16, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Modèle 2 • Crise imminente',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Colors.white70,
                                letterSpacing: 1.5,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '4–24 heures',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(52),
                child: Container(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  child: TabBar(
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(
                      color: const Color(0xFF1E6F7A),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    labelColor: Colors.white,
                    unselectedLabelColor: const Color(0xFF5D6B85),
                    tabs: [
                      Tab(text: l10n.longTerm),
                      Tab(text: l10n.shortTerm),
                      Tab(text: l10n.environmental),
                    ],
                  ),
                ),
              ),
            ),
          ],
          body: const TabBarView(
            children: [
              LongTermPredictionTab(),
              ShortTermPredictionTab(),
              EnvironmentalPredictionTab(),
            ],
          ),
        ),
      ),
    );
  }
}

class LongTermPredictionTab extends StatelessWidget {
  const LongTermPredictionTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildScoreHeader(
            context,
            title: l10n.riskScore,
            score: 45,
            level: l10n.moderate,
            color: const Color(0xFFF5A623),
          ),
          const SizedBox(height: 18),
          Text(
            'Facteurs contributifs (Top 3)',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          _buildFactorItem(
            context,
            'Humidité moyenne',
            '75%',
            'Élevé',
            const Color(0xFFE05B5B),
          ),
          _buildFactorItem(
            context,
            'Activité physique',
            'Modérée',
            'Normal',
            const Color(0xFF39B27A),
          ),
          _buildFactorItem(
            context,
            'Pollution (PM2.5)',
            'Faible',
            'Stable',
            const Color(0xFF4D84FF),
          ),
          const SizedBox(height: 18),
          _buildInsightCard(
            context,
            'Tendance stable pour les 15 prochains jours. Risque modéré lié aux variations d’humidité prévues.',
          ),
        ],
      ),
    );
  }
}

class ShortTermPredictionTab extends StatelessWidget {
  const ShortTermPredictionTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFDF7E8), Color(0xFFFFF1D3)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFF1D790)),
            ),
            child: Column(
              children: [
                Text(
                  l10n.prediction24h,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 18),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      height: 120,
                      width: 120,
                      child: CircularProgressIndicator(
                        value: 0.15,
                        strokeWidth: 12,
                        backgroundColor: const Color(0xFFF3E3B4),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFFF5A623),
                        ),
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                    Column(
                      children: const [
                        Text(
                          '15%',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFF5A623),
                          ),
                        ),
                        Text(
                          'Probabilité',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF5D6B85),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _buildUrgencyBadge(context, 'JAUNE', const Color(0xFFF5A623)),
                const SizedBox(height: 10),
                Text(
                  'Temps estimé : ~8 heures',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF5D6B85),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildInfoCard(
            context,
            'Facteur causal principal',
            'Pic de pollen détecté localement',
            Icons.science_outlined,
            const Color(0xFFFF7A3D),
          ),
          const SizedBox(height: 12),
          _buildInfoCard(
            context,
            'Action recommandée',
            'Gardez votre inhalateur de secours à portée',
            Icons.medical_services_outlined,
            const Color(0xFF4D84FF),
          ),
        ],
      ),
    );
  }
}

class EnvironmentalPredictionTab extends StatelessWidget {
  const EnvironmentalPredictionTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
      children: [
        Text(
          'Risque Environnemental Temps Réel',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 16),
        _buildAqiCard(context, 42, l10n.good),
        const SizedBox(height: 16),
        _buildFactorItem(
          context,
          l10n.pollenGramineae,
          'Élevé',
          l10n.alert,
          const Color(0xFFE05B5B),
        ),
        _buildFactorItem(
          context,
          l10n.dustPM10,
          '15 µg/m³',
          l10n.normal,
          const Color(0xFFF5A623),
        ),
        const SizedBox(height: 18),
        _buildInsightCard(
          context,
          'La qualité de l’air est bonne, mais le taux de pollen est élevé. Évitez d’ouvrir les fenêtres et les efforts extérieurs prolongés.',
        ),
      ],
    );
  }
}

// Widgets utilitaires pour la cohérence visuelle

Widget _buildScoreHeader(
  BuildContext context, {
  required String title,
  required int score,
  required String level,
  required Color color,
}) {
  return Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [color.withValues(alpha: 0.9), color.withValues(alpha: 0.65)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                level.toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 72,
          height: 72,
          decoration: const BoxDecoration(
            color: Colors.white24,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            '$score',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _buildUrgencyBadge(BuildContext context, String text, Color color) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.2,
      ),
    ),
  );
}

Widget _buildAqiCard(BuildContext context, int aqi, String status) {
  return Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFFE6FAF3), Color(0xFFF9FCFF)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: const Color(0xFFD4F1E5)),
    ),
    child: Row(
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'IQA (AQI)',
              style: TextStyle(fontSize: 12, color: Color(0xFF5D6B85)),
            ),
            SizedBox(height: 4),
            Text(
              'Air Extérieur',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ],
        ),
        const Spacer(),
        Text(
          '$aqi',
          style: const TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            color: Color(0xFF39B27A),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF39B27A).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            status,
            style: const TextStyle(
              color: Color(0xFF39B27A),
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _buildInfoCard(
  BuildContext context,
  String title,
  String content,
  IconData icon,
  Color color,
) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFE8EEF5)),
    ),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(content),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _buildFactorItem(
  BuildContext context,
  String label,
  String value,
  String status,
  Color color,
) {
  return Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFE8EEF5)),
    ),
    child: Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        Expanded(
          flex: 2,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: color.withValues(alpha: 0.35)),
          ),
          child: Text(
            status,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _buildInsightCard(BuildContext context, String text) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFFF7FAFC),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFE8EEF5)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.insights_outlined, color: Color(0xFF1E6F7A)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    ),
  );
}
