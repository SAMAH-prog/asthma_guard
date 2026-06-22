import 'package:flutter/material.dart';
import 'package:asthmaguard2/data/traitements_predefinis.dart';
import 'package:asthmaguard2/generated/l10n/app_localizations.dart';
import 'package:asthmaguard2/screens/traitement/add_traitement_screen.dart';
import 'package:asthmaguard2/utils/medication_icon_helper.dart';

class SelectTraitementScreen extends StatefulWidget {
  const SelectTraitementScreen({super.key});

  @override
  State<SelectTraitementScreen> createState() => _SelectTraitementScreenState();
}

class _SelectTraitementScreenState extends State<SelectTraitementScreen> {
  final _searchController = TextEditingController();
  late List<TraitementPredefini> _filteredTraitements;

  @override
  void initState() {
    super.initState();
    _filteredTraitements = List.from(traitementsPredefinis);
    _searchController.addListener(_filterTraitements);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterTraitements() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredTraitements = traitementsPredefinis
          .where((t) => t.nom.toLowerCase().contains(query))
          .toList();
    });
  }

  void _selectTraitement(TraitementPredefini traitement) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddTraitementScreen(selectedNom: traitement.nom),
      ),
    ).then((result) {
      if (result == true) Navigator.pop(context, true);
    });
  }

  /// Resolves the localized description for a [TraitementPredefini] using its
  /// [descriptionKey].  Falls back to an empty string for unknown keys so the
  /// UI never crashes even when a new medication hasn't been localized yet.
  String _resolveDescription(TraitementPredefini t, AppLocalizations l10n) {
    switch (t.descriptionKey) {
      case 'medDescSalbutamol':
        return l10n.medDescSalbutamol;
      case 'medDescIpratropium':
        return l10n.medDescIpratropium;
      case 'medDescBudesonide':
        return l10n.medDescBudesonide;
      case 'medDescFluticasone':
        return l10n.medDescFluticasone;
      case 'medDescFormoterol':
        return l10n.medDescFormoterol;
      case 'medDescMontelukast':
        return l10n.medDescMontelukast;
      case 'medDescPrednisone':
        return l10n.medDescPrednisone;
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.selectTreatmentTitle),
      ),
      body: Column(
        children: [
          // ── Search bar ──────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: SearchBar(
              controller: _searchController,
              hintText: l10n.searchTreatmentHint,
              hintStyle: WidgetStateProperty.all(
                theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
              textStyle: WidgetStateProperty.all(
                theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
              backgroundColor: WidgetStateProperty.all(
                isDark
                    ? theme.colorScheme.surfaceContainerHighest
                    : theme.colorScheme.surface,
              ),
              elevation: WidgetStateProperty.all(isDark ? 0 : 1),
              leading: Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Icon(Icons.search,
                    color: theme.colorScheme.onSurfaceVariant),
              ),
              trailing: _searchController.text.isNotEmpty
                  ? [
                      IconButton(
                        icon: Icon(Icons.clear,
                            color: theme.colorScheme.onSurfaceVariant),
                        onPressed: _searchController.clear,
                      ),
                    ]
                  : null,
            ),
          ),

          // ── List / empty state ──────────────────────────────────────────
          Expanded(
            child: _filteredTraitements.isEmpty
                ? _buildEmptyState(theme, l10n)
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: _filteredTraitements.length,
                    itemBuilder: (context, index) {
                      final traitement = _filteredTraitements[index];
                      final description =
                          _resolveDescription(traitement, l10n);
                      return _buildMedicationCard(
                        traitement: traitement,
                        description: description,
                        theme: theme,
                        isDark: isDark,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationCard({
    required TraitementPredefini traitement,
    required String description,
    required ThemeData theme,
    required bool isDark,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isDark ? 0 : 1,
      color: isDark
          ? theme.colorScheme.surfaceContainerLow
          : theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        side: isDark
            ? BorderSide(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4))
            : BorderSide.none,
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        onTap: () => _selectTraitement(traitement),
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              // Dynamic medication icon
              MedicationIconHelper.buildIconContainer(traitement.nom, theme,
                  size: 24),
              const SizedBox(width: 16),

              // Name + description
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      traitement.nom,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    if (description.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        description,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.6),
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme, AppLocalizations l10n) {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.medical_services_outlined,
                size: 64,
                color: theme.colorScheme.primary.withValues(alpha: 0.4),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.noTreatmentsFound,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.tryAnotherSearch,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}