import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:asthmaguard2/widgets/common/custom_text_field.dart';
import 'package:asthmaguard2/generated/l10n/app_localizations.dart';
import 'package:asthmaguard2/providers/auth_provider.dart';
import 'package:asthmaguard2/providers/trigger_provider.dart';
import 'package:asthmaguard2/providers/traitement_provider.dart';
import 'package:asthmaguard2/providers/symptom_provider.dart';
import 'package:asthmaguard2/models/trigger.dart';
import 'package:asthmaguard2/models/traitement.dart';
import 'package:asthmaguard2/models/symptom.dart';
import 'package:asthmaguard2/utils/theme.dart';

class MedicalRecordScreen extends StatefulWidget {
  const MedicalRecordScreen({super.key});

  @override
  State<MedicalRecordScreen> createState() => _MedicalRecordScreenState();
}

class _MedicalRecordScreenState extends State<MedicalRecordScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SymptomProvider>(context, listen: false).fetchSymptoms();
      Provider.of<TriggerProvider>(context, listen: false).fetchTriggers();
      Provider.of<TraitementProvider>(context, listen: false).fetchTraitements();
      Provider.of<AuthProvider>(context, listen: false).getUserProfile();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.medicalRecord,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            fontSize: 22,
          ),
        ),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorWeight: 3,
          indicatorColor: AppTheme.primaryColor,
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: AppTheme.mutedTextColor,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          tabs: [
            Tab(
              icon: const Icon(Icons.dashboard_outlined),
              text: l10n.dashboard,
            ),
            Tab(
              icon: const Icon(Icons.warning_amber_rounded),
              text: l10n.asthmaAttacks,
            ),
            Tab(
              icon: const Icon(Icons.assignment_outlined),
              text: "GINA & ACT",
            ),
            Tab(
              icon: const Icon(Icons.thunderstorm_outlined),
              text: l10n.triggers,
            ),
            Tab(
              icon: const Icon(Icons.healing_outlined),
              text: l10n.traitements,
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _SummaryTab(onTabChange: (index) => _tabController.animateTo(index)),
          const _AttacksTab(),
          const _ACTTab(),
          const _TriggersTab(),
          const _TreatmentsTab(),
        ],
      ),
    );
  }
}

/// --- Onglet Résumé (Dashboard Médical) ---
class _SummaryTab extends StatelessWidget {
  final Function(int) onTabChange;
  const _SummaryTab({required this.onTabChange});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final symptomProv = Provider.of<SymptomProvider>(context);
    final triggerProv = Provider.of<TriggerProvider>(context);
    final authProv = Provider.of<AuthProvider>(context);

    // Extraction des déclencheurs
    final activeTriggers = triggerProv.triggers;

    // Détermination de la sévérité GINA
    final String severityText = authProv.user?.asthmaSeverity ?? 'mild';
    String ginaLabel = 'Step 2';
    String ginaDesc = 'Persistant léger';
    if (severityText == 'moderate') {
      ginaLabel = 'Step 3';
      ginaDesc = 'Persistant modéré';
    } else if (severityText == 'severe') {
      ginaLabel = 'Step 5';
      ginaDesc = 'Persistant sévère';
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête de bienvenue
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.medical_information_outlined,
                  color: AppTheme.primaryColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Votre Dossier Médical",
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    "Vue d'ensemble de votre contrôle respiratoire",
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Grille du tableau de bord
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.1,
            children: [
              _buildMetricCard(
                context,
                title: "Contrôle ACT",
                value: "22/25",
                subtitle: "Bien contrôlé",
                color: AppTheme.successColor,
                icon: Icons.check_circle_outline,
                onTap: () => onTabChange(2), // ACT Tab
              ),
              _buildMetricCard(
                context,
                title: "Sévérité GINA",
                value: ginaLabel,
                subtitle: ginaDesc,
                color: AppTheme.primaryColor,
                icon: Icons.health_and_safety_outlined,
                onTap: () => onTabChange(2), // ACT/GINA Tab
              ),
              _buildMetricCard(
                context,
                title: "Crises ce mois",
                value: "${symptomProv.attacksLastMonth}",
                subtitle: symptomProv.attacksLastMonth == 0 ? "Aucune crise" : "À surveiller",
                color: symptomProv.attacksLastMonth > 2 ? AppTheme.errorColor : Colors.orange,
                icon: Icons.insights_outlined,
                onTap: () => onTabChange(1), // Attacks Tab
              ),
              _buildMetricCard(
                context,
                title: "Bronchodilateur",
                value: "${symptomProv.bronchodilatorIntakesThisMonth}",
                subtitle: "Prises (30j)",
                color: Colors.blue.shade700,
                icon: Icons.bolt_outlined,
                onTap: () => onTabChange(4), // Treatments Tab
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Section Facteurs Déclenchants Actifs
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 0,
            color: Colors.blue.shade50.withOpacity(0.4),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.thunderstorm_outlined, color: AppTheme.primaryColor),
                      const SizedBox(width: 10),
                      Text(
                        "Facteurs Déclenchants Principaux",
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppTheme.secondaryColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  activeTriggers.isEmpty
                      ? const Text(
                          "Aucun déclencheur environnemental configuré dans votre profil.",
                          style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
                        )
                      : Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: activeTriggers.map((t) {
                            Color badgeColor;
                            switch (t.severity) {
                              case 'low':
                                badgeColor = Colors.green.shade600;
                                break;
                              case 'moderate':
                                badgeColor = Colors.orange.shade700;
                                break;
                              default:
                                badgeColor = Colors.red.shade700;
                            }
                            return Chip(
                              label: Text(
                                "${_getPollutantDisplayName(t.pollutant)} (> ${t.threshold})",
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                              backgroundColor: Colors.white,
                              side: BorderSide(color: badgeColor.withOpacity(0.5)),
                              avatar: Icon(Icons.warning_amber_rounded, color: badgeColor, size: 16),
                            );
                          }).toList(),
                        ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),

          // Actions rapides
          Text(
            "Actions médicales",
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _buildQuickAction(
            context,
            label: "Signaler une crise d'asthme",
            description: "Ajouter la date, heure et sévérité d'une crise récente",
            icon: Icons.add_alert_rounded,
            color: AppTheme.errorColor.withOpacity(0.1),
            iconColor: AppTheme.errorColor,
            onTap: () => _openAddAttackDialog(context),
          ),
          const SizedBox(height: 12),
          _buildQuickAction(
            context,
            label: "Remplir le questionnaire ACT",
            description: "Évaluer le niveau de contrôle de votre asthme (4 semaines)",
            icon: Icons.quiz_outlined,
            color: AppTheme.successColor.withOpacity(0.1),
            iconColor: AppTheme.successColor,
            onTap: () => onTabChange(2),
          ),
          const SizedBox(height: 12),
          _buildQuickAction(
            context,
            label: "Ajouter une prise de médicament",
            description: "Enregistrer une inhalation ou prise thérapeutique",
            icon: Icons.medication_rounded,
            color: Colors.blue.withOpacity(0.1),
            iconColor: Colors.blue,
            onTap: () => _openLogMedicationDialog(context),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(
    BuildContext context, {
    required String title,
    required String value,
    required String subtitle,
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey, size: 12),
              ],
            ),
            const Spacer(),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: color,
                    fontSize: 22,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textColor),
            ),
            Text(
              subtitle,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction(
    BuildContext context, {
    required String label,
    required String description,
    required IconData icon,
    required Color color,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.borderColor),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        subtitle: Text(
          description,
          style: const TextStyle(fontSize: 12, color: AppTheme.mutedTextColor),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }

  String _getPollutantDisplayName(String pollutant) {
    switch (pollutant.toLowerCase()) {
      case 'pm25':
        return 'PM2.5';
      case 'pm10':
        return 'PM10';
      case 'o3':
        return 'Ozone (O₃)';
      case 'no2':
        return 'Nitrogène (NO₂)';
      case 'so2':
        return 'Soufre (SO₂)';
      case 'co':
        return 'Monoxyde (CO)';
      default:
        return pollutant.toUpperCase();
    }
  }
}

/// --- Onglet Crises d'asthme ---
class _AttacksTab extends StatelessWidget {
  const _AttacksTab();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final symptomProv = Provider.of<SymptomProvider>(context);
    final attacks = symptomProv.symptoms.where((s) => s.symptom == 'asthma_attack').toList();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Statistiques
          Row(
            children: [
              Expanded(
                child: _buildPeriodCard(
                  context,
                  title: "Dernière semaine",
                  count: symptomProv.attacksLastWeek,
                  color: Colors.green.shade50,
                  textColor: Colors.green.shade800,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildPeriodCard(
                  context,
                  title: "Dernier mois",
                  count: symptomProv.attacksLastMonth,
                  color: Colors.orange.shade50,
                  textColor: Colors.orange.shade800,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildPeriodCard(
                  context,
                  title: "12 derniers mois",
                  count: symptomProv.attacksLastYear,
                  color: Colors.red.shade50,
                  textColor: Colors.red.shade800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Bouton Ajouter une crise
          ElevatedButton.icon(
            onPressed: () => _openAddAttackDialog(context),
            icon: const Icon(Icons.add_alert_rounded),
            label: const Text("Ajouter une nouvelle crise", style: TextStyle(fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 28),

          Text(
            "Historique des crises",
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          Expanded(
            child: attacks.isEmpty
                ? Center(
                    child: Text(
                      "Aucune crise signalée.",
                      style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey.shade500),
                    ),
                  )
                : ListView.builder(
                    itemCount: attacks.length,
                    itemBuilder: (context, index) {
                      final attack = attacks[index];
                      Color severityColor = Colors.green;
                      String severityText = "Légère";
                      if (attack.severity == 2) {
                        severityColor = Colors.orange;
                        severityText = "Moyenne";
                      } else if (attack.severity == 3) {
                        severityColor = Colors.red;
                        severityText = "Sévère";
                      }

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: Colors.grey.shade100),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          title: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: severityColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  severityText,
                                  style: TextStyle(
                                    color: severityColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                DateFormat('dd/MM/yyyy à HH:mm').format(attack.reportedAt),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ],
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(attack.notes ?? "Pas de notes"),
                          ),
                          leading: CircleAvatar(
                            backgroundColor: severityColor.withOpacity(0.1),
                            child: Icon(Icons.warning_amber_rounded, color: severityColor),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodCard(
    BuildContext context, {
    required String title,
    required int count,
    required Color color,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            "$count",
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: textColor),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: textColor.withOpacity(0.8)),
          ),
        ],
      ),
    );
  }
}

/// --- Onglet GINA & Questionnaire ACT ---
class _ACTTab extends StatefulWidget {
  const _ACTTab();
  @override
  State<_ACTTab> createState() => _ACTTabState();
}

class _ACTTabState extends State<_ACTTab> {
  // Score initial pour les 5 questions
  final Map<int, int?> _scores = {1: null, 2: null, 3: null, 4: null, 5: null};
  String _selectedGinaStep = 'mild';

  final List<Map<String, dynamic>> _actQuestions = [
    {
      "num": 1,
      "q": "Au cours des 4 dernières semaines, à quelle fréquence votre asthme vous a-t-il empêché de faire autant de choses que vous le vouliez au travail, à l’école ou à la maison ?",
      "options": [
        {"text": "Tout le temps", "score": 1},
        {"text": "La plupart du temps", "score": 2},
        {"text": "Parfois", "score": 3},
        {"text": "Un peu", "score": 4},
        {"text": "Jamais", "score": 5},
      ],
    },
    {
      "num": 2,
      "q": "Au cours des 4 dernières semaines, à quelle fréquence avez-vous eu le souffle court ?",
      "options": [
        {"text": "Plus d’une fois par jour", "score": 1},
        {"text": "Une fois par jour", "score": 2},
        {"text": "3 à 6 fois par semaine", "score": 3},
        {"text": "1 ou 2 fois par semaine", "score": 4},
        {"text": "Jamais", "score": 5},
      ],
    },
    {
      "num": 3,
      "q": "Au cours des 4 dernières semaines, à quelle fréquence vos symptômes d’asthme (sifflements, toux, essoufflement, oppression) vous ont-ils réveillé la nuit ou plus tôt le matin ?",
      "options": [
        {"text": "4 nuits ou plus par semaine", "score": 1},
        {"text": "2 à 3 nuits par semaine", "score": 2},
        {"text": "Une fois par semaine", "score": 3},
        {"text": "Une ou deux fois", "score": 4},
        {"text": "Jamais", "score": 5},
      ],
    },
    {
      "num": 4,
      "q": "Au cours des 4 dernières semaines, à quelle fréquence avez-vous utilisé votre inhalateur de secours ou nébuliseur (ex. : salbutamol, Ventoline) ?",
      "options": [
        {"text": "3 fois ou plus par jour", "score": 1},
        {"text": "1 à 2 fois par jour", "score": 2},
        {"text": "2 à 3 fois par semaine", "score": 3},
        {"text": "1 fois par semaine ou moins", "score": 4},
        {"text": "Jamais", "score": 5},
      ],
    },
    {
      "num": 5,
      "q": "Comment évalueriez-vous le contrôle de votre asthme au cours des 4 dernières semaines ?",
      "options": [
        {"text": "Pas du tout contrôlé", "score": 1},
        {"text": "Mal contrôlé", "score": 2},
        {"text": "Moyennement contrôlé", "score": 3},
        {"text": "Bien contrôlé", "score": 4},
        {"text": "Complètement contrôlé", "score": 5},
      ],
    },
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final authProv = Provider.of<AuthProvider>(context, listen: false);
    if (authProv.user != null) {
      setState(() {
        _selectedGinaStep = authProv.user?.asthmaSeverity ?? 'mild';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authProv = Provider.of<AuthProvider>(context);

    // Calcul du score ACT
    bool allAnswered = _scores.values.every((v) => v != null);
    int totalScore = allAnswered ? _scores.values.fold(0, (sum, v) => sum + v!) : 0;

    String interpretation = "Veuillez répondre à toutes les questions pour voir le score.";
    Color scoreColor = Colors.grey;
    if (allAnswered) {
      if (totalScore <= 19) {
        interpretation = "⚠️ Asthme mal contrôlé (score <= 19). Consultez votre médecin.";
        scoreColor = AppTheme.errorColor;
      } else if (totalScore <= 24) {
        interpretation = "✅ Asthme bien contrôlé. Continuez votre traitement quotidien.";
        scoreColor = AppTheme.successColor;
      } else {
        interpretation = "🏆 Contrôle total de votre asthme !";
        scoreColor = Colors.teal;
      }
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // --- SECTION GINA ---
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
          color: Colors.teal.shade50.withOpacity(0.3),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.health_and_safety_outlined, color: AppTheme.primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      "Niveau de Sévérité GINA",
                      style: theme.textTheme.titleMedium?.copyWith(color: AppTheme.primaryColor),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _selectedGinaStep,
                  decoration: const InputDecoration(
                    labelText: "Palier GINA actuel",
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'mild', child: Text("Persistant léger (Step 2)")),
                    DropdownMenuItem(value: 'moderate', child: Text("Persistant modéré (Step 3/4)")),
                    DropdownMenuItem(value: 'severe', child: Text("Persistant sévère (Step 5)")),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => _selectedGinaStep = v);
                    }
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  _getGinaExplanation(_selectedGinaStep),
                  style: TextStyle(color: Colors.blueGrey.shade700, fontSize: 13, fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // --- SECTION ACT ---
        Row(
          children: [
            const Icon(Icons.assignment_outlined, color: AppTheme.primaryColor),
            const SizedBox(width: 8),
            Text(
              "Questionnaire ACT",
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          "Veuillez évaluer les 4 dernières semaines",
          style: TextStyle(color: AppTheme.mutedTextColor, fontSize: 13),
        ),
        const SizedBox(height: 16),

        // Score Card
        Card(
          color: allAnswered ? scoreColor.withOpacity(0.1) : Colors.grey.shade100,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  allAnswered ? "Score Total : $totalScore / 25" : "Calcul en cours...",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: allAnswered ? scoreColor : Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  interpretation,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: allAnswered ? scoreColor : Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Questions List
        ..._actQuestions.map((q) => _buildQuestionCard(q)),

        const SizedBox(height: 24),

        ElevatedButton(
          onPressed: () async {
            // Sauvegarder
            final success = await authProv.updateProfile(
              asthmaSeverity: _selectedGinaStep,
            );

            if (mounted) {
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Dossier GINA mis à jour avec succès."),
                    backgroundColor: AppTheme.successColor,
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(authProv.errorMessage ?? "Erreur lors de la mise à jour."),
                    backgroundColor: AppTheme.errorColor,
                  ),
                );
              }
            }
          },
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 54),
            backgroundColor: AppTheme.primaryColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: const Text("Enregistrer les modifications", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildQuestionCard(Map<String, dynamic> q) {
    final int qNum = q['num'];
    final String qText = q['q'];
    final List<Map<String, dynamic>> options = List<Map<String, dynamic>>.from(q['options']);

    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade100),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Question $qNum",
              style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.primaryColor, fontSize: 13),
            ),
            const SizedBox(height: 6),
            Text(
              qText,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, height: 1.4),
            ),
            const SizedBox(height: 12),
            Column(
              children: options.map((opt) {
                final bool isSelected = _scores[qNum] == opt['score'];
                return InkWell(
                  onTap: () {
                    setState(() {
                      _scores[qNum] = opt['score'];
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.primaryColor.withOpacity(0.06) : Colors.white,
                      border: Border.all(
                        color: isSelected ? AppTheme.primaryColor : Colors.grey.shade200,
                        width: isSelected ? 1.5 : 1,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                          color: isSelected ? AppTheme.primaryColor : Colors.grey,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            opt['text'],
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected ? AppTheme.primaryColor : AppTheme.textColor,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            "${opt['score']} pts",
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  String _getGinaExplanation(String step) {
    switch (step) {
      case 'mild':
        return "Step 2: Asthme persistant léger. Un traitement de fond régulier est préconisé à faible dose.";
      case 'moderate':
        return "Step 3/4: Asthme persistant modéré. Requiert généralement une association d'un corticoïde et bronchodilatateur.";
      case 'severe':
        return "Step 5: Asthme persistant sévère. Traitement de fond à dose maximale avec évaluation par un pneumologue.";
      default:
        return "";
    }
  }
}

/// --- Onglet Triggers ---
class _TriggersTab extends StatefulWidget {
  const _TriggersTab();
  @override
  State<_TriggersTab> createState() => _TriggersTabState();
}

class _TriggersTabState extends State<_TriggersTab> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final triggerProv = Provider.of<TriggerProvider>(context);
    final triggers = triggerProv.triggers;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Vos alertes polluants & triggers",
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              IconButton.filledTonal(
                onPressed: () => _openAddTriggerDialog(context),
                icon: const Icon(Icons.add, color: AppTheme.primaryColor),
              ),
            ],
          ),
          const Text(
            "Seuils au-dessus desquels vous serez averti par notification.",
            style: TextStyle(color: AppTheme.mutedTextColor, fontSize: 13),
          ),
          const SizedBox(height: 16),

          Expanded(
            child: triggers.isEmpty
                ? Center(
                    child: Text(
                      "Aucun déclencheur configuré.",
                      style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey.shade500),
                    ),
                  )
                : ListView.builder(
                    itemCount: triggers.length,
                    itemBuilder: (context, index) {
                      final t = triggers[index];
                      Color severityColor = Colors.green;
                      if (t.severity == 'moderate') {
                        severityColor = Colors.orange;
                      } else if (t.severity == 'high') {
                        severityColor = Colors.red;
                      }

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: Colors.grey.shade100),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: CircleAvatar(
                            backgroundColor: severityColor.withOpacity(0.1),
                            child: Icon(Icons.warning_amber_rounded, color: severityColor),
                          ),
                          title: Text(
                            _getPollutantName(t.pollutant),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text("Seuil d'alerte : ${t.threshold}"),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: severityColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  t.severity.toUpperCase(),
                                  style: TextStyle(color: severityColor, fontWeight: FontWeight.bold, fontSize: 10),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                onPressed: () => _confirmDeleteTrigger(context, t),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteTrigger(BuildContext context, Trigger t) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Supprimer le trigger"),
        content: Text("Voulez-vous supprimer l'alerte sur le polluant ${_getPollutantName(t.pollutant)} ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final triggerProv = Provider.of<TriggerProvider>(context, listen: false);
              await triggerProv.deleteTrigger(t.id.toString());
            },
            child: const Text("Supprimer", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _openAddTriggerDialog(BuildContext context) {
    String selectedPollutant = 'pm25';
    double thresholdValue = 25.0;
    String selectedSeverity = 'high';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text("Ajouter un trigger"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: selectedPollutant,
                decoration: const InputDecoration(labelText: "Polluant"),
                items: const [
                  DropdownMenuItem(value: 'pm25', child: Text("PM2.5")),
                  DropdownMenuItem(value: 'pm10', child: Text("PM10")),
                  DropdownMenuItem(value: 'o3', child: Text("Ozone (O₃)")),
                  DropdownMenuItem(value: 'no2', child: Text("Nitrogène (NO₂)")),
                  DropdownMenuItem(value: 'so2', child: Text("Soufre (SO₂)")),
                  DropdownMenuItem(value: 'co', child: Text("Monoxyde (CO)")),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => selectedPollutant = v);
                },
              ),
              const SizedBox(height: 16),
              Text("Seuil d'alerte : ${thresholdValue.toStringAsFixed(1)}"),
              Slider(
                value: thresholdValue,
                min: 0,
                max: 150,
                divisions: 30,
                onChanged: (v) => setState(() => thresholdValue = v),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedSeverity,
                decoration: const InputDecoration(labelText: "Niveau d'Impact"),
                items: const [
                  DropdownMenuItem(value: 'low', child: Text("Faible")),
                  DropdownMenuItem(value: 'moderate', child: Text("Moyen")),
                  DropdownMenuItem(value: 'high', child: Text("Élevé")),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => selectedSeverity = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Annuler"),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                final triggerProv = Provider.of<TriggerProvider>(context, listen: false);
                await triggerProv.addTrigger(
                  pollutant: selectedPollutant,
                  threshold: thresholdValue,
                );
              },
              child: const Text("Ajouter"),
            ),
          ],
        ),
      ),
    );
  }

  String _getPollutantName(String pollutant) {
    switch (pollutant.toLowerCase()) {
      case 'pm25':
        return 'PM2.5';
      case 'pm10':
        return 'PM10';
      case 'o3':
        return 'Ozone (O₃)';
      case 'no2':
        return 'Nitrogène (NO₂)';
      case 'so2':
        return 'Soufre (SO₂)';
      case 'co':
        return 'Monoxyde (CO)';
      default:
        return pollutant.toUpperCase();
    }
  }
}

/// --- Onglet Traitements ---
class _TreatmentsTab extends StatelessWidget {
  const _TreatmentsTab();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final traitementProv = Provider.of<TraitementProvider>(context);
    final treatments = traitementProv.traitements;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Vos Médicaments Actifs",
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              IconButton.filledTonal(
                onPressed: () => _openLogMedicationDialog(context),
                icon: const Icon(Icons.add, color: AppTheme.primaryColor),
              ),
            ],
          ),
          const SizedBox(height: 16),

          ElevatedButton.icon(
            onPressed: () => _openLogMedicationDialog(context),
            icon: const Icon(Icons.healing_outlined),
            label: const Text("Ajouter une prise de médicament", style: TextStyle(fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 24),

          Expanded(
            child: treatments.isEmpty
                ? Center(
                    child: Text(
                      "Aucun traitement actif configuré.",
                      style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey.shade500),
                    ),
                  )
                : ListView.builder(
                    itemCount: treatments.length,
                    itemBuilder: (context, index) {
                      final tr = treatments[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: Colors.grey.shade100),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                            child: const Icon(Icons.medication, color: AppTheme.primaryColor),
                          ),
                          title: Text(
                            tr.nom,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              "Dosage: ${tr.dosage} • Fréquence: ${tr.frequence}\nDébut: ${DateFormat('dd/MM/yyyy').format(tr.dateDebut)} • ${tr.duree} jours",
                              style: const TextStyle(fontSize: 12, height: 1.4),
                            ),
                          ),
                          trailing: Switch(
                            value: tr.isActif,
                            activeColor: AppTheme.primaryColor,
                            onChanged: (val) {
                              traitementProv.updateTraitement(
                                id: tr.id.toString(),
                                isActif: val,
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// --- Modals et dialogs globaux ---

void _openAddAttackDialog(BuildContext context) {
  DateTime selectedDate = DateTime.now();
  TimeOfDay selectedTime = TimeOfDay.now();
  String selectedIntensity = 'Moyenne';
  final TextEditingController durationController = TextEditingController(text: "15 minutes");
  final TextEditingController notesController = TextEditingController();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        final theme = Theme.of(context);
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "Signaler une crise d'asthme",
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // Date Picker Row
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today_outlined, color: AppTheme.primaryColor),
                title: const Text("Date de la crise"),
                subtitle: Text(DateFormat('dd MMMM yyyy').format(selectedDate)),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime.now().subtract(const Duration(days: 90)),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) setState(() => selectedDate = date);
                },
              ),
              const Divider(),

              // Time Picker Row
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.access_time_rounded, color: AppTheme.primaryColor),
                title: const Text("Heure de la crise"),
                subtitle: Text(selectedTime.format(context)),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: selectedTime,
                  );
                  if (time != null) setState(() => selectedTime = time);
                },
              ),
              const Divider(),
              const SizedBox(height: 12),

              // Intensité Cards selector
              const Text("Intensité de la crise", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildIntensityBtn(
                      label: "Légère",
                      color: Colors.green,
                      isSelected: selectedIntensity == 'Légère',
                      onTap: () => setState(() => selectedIntensity = 'Légère'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildIntensityBtn(
                      label: "Moyenne",
                      color: Colors.orange,
                      isSelected: selectedIntensity == 'Moyenne',
                      onTap: () => setState(() => selectedIntensity = 'Moyenne'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildIntensityBtn(
                      label: "Sévère",
                      color: Colors.red,
                      isSelected: selectedIntensity == 'Sévère',
                      onTap: () => setState(() => selectedIntensity = 'Sévère'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Durée
              CustomTextField(
                controller: durationController,
                label: "Durée",
                hint: "ex: 15 minutes",
                prefix: const Icon(Icons.timer_outlined, color: AppTheme.primaryColor),
              ),
              const SizedBox(height: 16),

              // Notes libres
              CustomTextField(
                controller: notesController,
                label: "Notes libres",
                hint: "ex: après une course à pied, froid...",
                prefix: const Icon(Icons.notes_rounded, color: AppTheme.primaryColor),
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: () async {
                  final symptomProv = Provider.of<SymptomProvider>(context, listen: false);
                  await symptomProv.addAttack(
                    date: selectedDate,
                    time: selectedTime,
                    intensity: selectedIntensity,
                    duration: durationController.text,
                    notes: notesController.text,
                  );
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Crise enregistrée avec succès."),
                        backgroundColor: AppTheme.successColor,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: AppTheme.errorColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Ajouter la crise", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    ),
  );
}

Widget _buildIntensityBtn({
  required String label,
  required Color color,
  required bool isSelected,
  required VoidCallback onTap,
}) {
  return InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: isSelected ? color.withOpacity(0.12) : Colors.white,
        border: Border.all(
          color: isSelected ? color : Colors.grey.shade300,
          width: isSelected ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? color : Colors.grey.shade700,
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
    ),
  );
}

void _openLogMedicationDialog(BuildContext context) {
  final traitementProv = Provider.of<TraitementProvider>(context, listen: false);
  final activeTreatments = traitementProv.traitements;

  String? selectedMedName;
  if (activeTreatments.isNotEmpty) {
    selectedMedName = activeTreatments.first.nom;
  }

  final TextEditingController manualMedController = TextEditingController();
  final TextEditingController dosageController = TextEditingController();
  final TextEditingController notesController = TextEditingController();
  DateTime selectedDateTime = DateTime.now();

  if (activeTreatments.isNotEmpty) {
    dosageController.text = activeTreatments.first.dosage;
  }

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        final theme = Theme.of(context);
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "Ajouter une prise de médicament",
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              if (activeTreatments.isNotEmpty) ...[
                DropdownButtonFormField<String>(
                  value: selectedMedName,
                  decoration: const InputDecoration(labelText: "Médicament de fond / crise"),
                  items: activeTreatments.map((t) {
                    return DropdownMenuItem(value: t.nom, child: Text(t.nom));
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() {
                        selectedMedName = v;
                        final match = activeTreatments.firstWhere((t) => t.nom == v);
                        dosageController.text = match.dosage;
                      });
                    }
                  },
                ),
              ] else ...[
                CustomTextField(
                  controller: manualMedController,
                  label: "Nom du médicament",
                  hint: "ex: Ventoline",
                  prefix: const Icon(Icons.medication_rounded, color: AppTheme.primaryColor),
                ),
              ],
              const SizedBox(height: 16),

              CustomTextField(
                controller: dosageController,
                label: "Dosage pris",
                hint: "ex: 2 bouffées",
                prefix: const Icon(Icons.shutter_speed_rounded, color: AppTheme.primaryColor),
              ),
              const SizedBox(height: 16),

              // Date/Time Row
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.access_time_filled_rounded, color: AppTheme.primaryColor),
                title: const Text("Heure de la prise"),
                subtitle: Text(DateFormat('dd/MM/yyyy HH:mm').format(selectedDateTime)),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: selectedDateTime,
                    firstDate: DateTime.now().subtract(const Duration(days: 30)),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(selectedDateTime),
                    );
                    if (time != null) {
                      setState(() {
                        selectedDateTime = DateTime(
                          date.year,
                          date.month,
                          date.day,
                          time.hour,
                          time.minute,
                        );
                      });
                    }
                  }
                },
              ),
              const Divider(),
              const SizedBox(height: 12),

              CustomTextField(
                controller: notesController,
                label: "Notes additionnelles",
                hint: "ex: Prise préventive",
                prefix: const Icon(Icons.notes, color: AppTheme.primaryColor),
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: () async {
                  final name = selectedMedName ?? manualMedController.text;
                  if (name.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Veuillez renseigner le nom du médicament."),
                        backgroundColor: AppTheme.errorColor,
                      ),
                    );
                    return;
                  }

                  final symptomProv = Provider.of<SymptomProvider>(context, listen: false);
                  await symptomProv.logMedicationIntake(
                    medicationName: name,
                    dosage: dosageController.text,
                    takenAt: selectedDateTime,
                    notes: notesController.text,
                  );

                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Prise de médicament enregistrée avec succès."),
                        backgroundColor: AppTheme.successColor,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Enregistrer la prise", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    ),
  );
}
