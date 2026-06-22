import 'package:asthmaguard2/screens/settings/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:asthmaguard2/generated/l10n/app_localizations.dart';
import 'package:asthmaguard2/models/traitement.dart';
import 'package:asthmaguard2/providers/traitement_provider.dart';
import 'package:asthmaguard2/screens/traitement/edit_traitement_screen.dart';
import 'package:asthmaguard2/screens/traitement/select_traitement_screen.dart';
import 'package:asthmaguard2/utils/medication_icon_helper.dart';
import 'package:asthmaguard2/widgets/common/loading_indicator.dart';
import 'package:asthmaguard2/providers/settings_provider.dart';

class TraitementListScreen extends StatefulWidget {
  const TraitementListScreen({super.key});

  @override
  State<TraitementListScreen> createState() => _TraitementListScreenState();
}

class _TraitementListScreenState extends State<TraitementListScreen> {
  @override
  void initState() {
    super.initState();
    _loadTraitements();
  }

  Future<void> _loadTraitements() async {
    await Provider.of<TraitementProvider>(context, listen: false)
        .fetchTraitements();
  }

  void _navigateToAdd() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SelectTraitementScreen()),
    ).then((_) => _loadTraitements());
  }

  // ── Frequency / dosage dynamic translation ──────────────────────────────

  String _translateFrequency(String raw, String lang) {
    final clean = raw.toLowerCase().trim();
    if (lang == 'ar') {
      if (clean == '1 fois/jour' || clean == '1 fois / jour') {
        return 'مرة واحدة في اليوم';
      }
      if (clean == '2 fois/jour' || clean == '2 fois / jour') {
        return 'مرتين في اليوم';
      }
      return raw
          .replaceAll('fois/jour', 'مرات في اليوم')
          .replaceAll('fois / jour', 'مرات في اليوم');
    }
    if (lang == 'en') {
      if (clean == '1 fois/jour' || clean == '1 fois / jour') {
        return 'Once a day';
      }
      if (clean == '2 fois/jour' || clean == '2 fois / jour') {
        return 'Twice a day';
      }
      return raw
          .replaceAll('fois/jour', 'times/day')
          .replaceAll('fois / jour', 'times/day');
    }
    return raw;
  }

  String _translateDosage(String raw, String lang) {
    if (lang == 'ar') {
      return raw
          .replaceAll('bouffées', 'بخات')
          .replaceAll('bouffée', 'بخة')
          .replaceAll('mg', 'ملغ');
    }
    if (lang == 'en') {
      return raw.replaceAll('bouffées', 'puffs').replaceAll('bouffée', 'puff');
    }
    return raw;
  }

  String _formatDate(DateTime date) => '${date.day.toString().padLeft(2, '0')}'
      '/${date.month.toString().padLeft(2, '0')}'
      '/${date.year}';

  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TraitementProvider>(context);
    final traitements = provider.traitements;
    final isLoading = provider.status == TraitementStatus.loading;
    final hasError = provider.status == TraitementStatus.error;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    // This is the list screen. It does not require a Traitement argument.

    return Scaffold(
      // ── AppBar with inline "add" action ───────────────────────────────
      appBar: AppBar(
        title: Text(l10n.treatmentListTitle),
        // The action button sits in the AppBar so it naturally mirrors to the
        // left corner in RTL (Arabic) without any extra Directionality widget.
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Tooltip(
              message: l10n.addTreatmentAction,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.add, size: 18),
                label: Text(
                  l10n.addTreatmentAction,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onPressed: _navigateToAdd,
              ),
            ),
          ),
        ],
      ),

      // ── Body ──────────────────────────────────────────────────────────
      body: RefreshIndicator(
        onRefresh: _loadTraitements,
        child: isLoading
            ? LoadingIndicator(message: l10n.loading)
            : hasError
                ? _buildError(provider, theme, l10n)
                : traitements.isEmpty
                    ? _buildEmpty(theme, l10n)
                    : _buildList(traitements, theme, l10n, lang),
      ),
    );
  }

  // ── Error state ──────────────────────────────────────────────────────────

  Widget _buildError(
      TraitementProvider provider, ThemeData theme, AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text(l10n.errorOccurred, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              provider.errorMessage ?? l10n.unknownError,
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.onSurface),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadTraitements,
              child: Text(l10n.tryAgain),
            ),
          ],
        ),
      ),
    );
  }

  // ── Empty state ──────────────────────────────────────────────────────────

  Widget _buildEmpty(ThemeData theme, AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.medical_services_outlined,
              size: 80,
              color: theme.colorScheme.primary.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            Text(l10n.noTreatmentsYet,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                )),
            const SizedBox(height: 8),
            Text(
              l10n.tapPlusToAddTreatment,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ── Treatment list ───────────────────────────────────────────────────────

  // ── Treatment list ───────────────────────────────────────────────────────

  Widget _buildList(List<Traitement> traitements, ThemeData theme,
      AppLocalizations l10n, String lang) {
    final isDark = theme.brightness == Brightness.dark;

    // ── 1. Read live reminder tracking states from SettingsProvider ─────────
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final bool globalEnabled = settingsProvider.notificationsEnabled;
    final bool treatmentEnabled = settingsProvider.treatmentRemindersEnabled;
    final bool areRemindersActive = globalEnabled && treatmentEnabled;

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      itemCount: traitements.length,
      itemBuilder: (context, index) {
        final t = traitements[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: isDark ? 0 : 2,
          color: isDark
              ? theme.colorScheme.surfaceContainerLow
              : theme.colorScheme.surface,
          shape: RoundedRectangleBorder(
            side: isDark
                ? BorderSide(
                    color:
                        theme.colorScheme.outlineVariant.withValues(alpha: 0.3))
                : BorderSide.none,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header row ──────────────────────────────────────────
                Row(
                  children: [
                    MedicationIconHelper.buildIconContainer(t.nom, theme,
                        size: 26),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        t.nom,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      color: theme.colorScheme.surfaceContainer,
                      onSelected: (value) {
                        if (value == 'edit') _editTraitement(t);
                        if (value == 'delete') _confirmDelete(t);
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(children: [
                            Icon(Icons.edit,
                                color: theme.colorScheme.onSurface, size: 18),
                            const SizedBox(width: 8),
                            Text(l10n.editTreatment,
                                style: TextStyle(
                                    color: theme.colorScheme.onSurface)),
                          ]),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(children: [
                            Icon(Icons.delete_outline,
                                color: theme.colorScheme.error, size: 18),
                            const SizedBox(width: 8),
                            Text(l10n.delete,
                                style:
                                    TextStyle(color: theme.colorScheme.error)),
                          ]),
                        ),
                      ],
                    ),
                  ],
                ),

                Divider(color: theme.colorScheme.outlineVariant, height: 24),

                // ── Detail rows ─────────────────────────────────────────
                _infoRow(l10n.dosage, _translateDosage(t.dosage, lang),
                    Icons.medical_information_outlined, theme),
                _infoRow(l10n.posology, t.posologie, Icons.schedule, theme),
                _infoRow(l10n.frequency, _translateFrequency(t.frequence, lang),
                    Icons.repeat, theme),
                _infoRow(l10n.start, _formatDate(t.dateDebut),
                    Icons.calendar_today, theme),
                _infoRow(l10n.duration, '${t.duree} ${l10n.days}', Icons.event,
                    theme),

                if (t.notes != null && t.notes!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.note_outlined,
                            size: 18,
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.55)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text.rich(TextSpan(children: [
                            TextSpan(
                              text: '${l10n.notes}: ',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            TextSpan(
                              text: t.notes,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.75),
                              ),
                            ),
                          ])),
                        ),
                      ],
                    ),
                  ),

                Divider(color: theme.colorScheme.outlineVariant, height: 24),

                // ── Notification toggle ──────────────────────────────────
                Row(
                  children: [
                    Icon(
                      areRemindersActive && t.isActif
                          ? Icons.notifications_active_outlined
                          : Icons.notifications_off_outlined,
                      size: 18,
                      color: areRemindersActive && t.isActif
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        areRemindersActive && t.isActif
                            ? l10n.activeNotifications
                            : l10n.notificationsDisabled,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: areRemindersActive && t.isActif
                              ? theme.colorScheme.onSurface
                              : theme.colorScheme.onSurface
                                  .withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                    // ── Tap interception container wrapping the gray switch ──
// ── Locate this section inside the Switch in _buildList ──────────────────
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (!areRemindersActive) {
                          String message = "";
                          String actionLabel = "Settings";

                          if (lang == 'fr') {
                            actionLabel = "Paramètres";
                            message = !globalEnabled
                                ? "Les notifications globales sont désactivées."
                                : "Les rappels de traitement sont désactivés dans les paramètres.";
                          } else if (lang == 'ar') {
                            actionLabel = "الإعدادات";
                            message = !globalEnabled
                                ? "الإشعارات العامة معطلة في التطبيق."
                                : "تذكيرات الأدوية معطلة في الإعدادات.";
                          } else {
                            message = !globalEnabled
                                ? "Global alerts are completely disabled."
                                : "Treatment reminders are turned off in settings.";
                          }

                          ScaffoldMessenger.of(context).clearSnackBars();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(message),
                              behavior: SnackBarBehavior.floating,
                              action: SnackBarAction(
                                label: actionLabel,
                                onPressed: () {
                                  // 💡 FIX: Dismiss the SnackBar immediately so it doesn't get stuck at the bottom
                                  ScaffoldMessenger.of(context)
                                      .hideCurrentSnackBar();

                                  // 💡 FIX: Use direct routing to guarantee navigation works perfectly
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            const SettingsScreen()),
                                  );
                                },
                              ),
                            ),
                          );
                        }
                      },
                      child: IgnorePointer(
                        ignoring: !areRemindersActive,
                        child: Switch(
                          value: areRemindersActive ? t.isActif : false,
                          activeThumbColor: theme.colorScheme.primary,
                          onChanged: areRemindersActive
                              ? (v) => _toggleNotifications(t, valeur: v)
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Helper widgets ───────────────────────────────────────────────────────

  Widget _infoRow(String label, String value, IconData icon, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon,
              size: 16,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.55)),
          const SizedBox(width: 8),
          Text('$label: ',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              )),
          Expanded(
            child: Text(value,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
                )),
          ),
        ],
      ),
    );
  }

  // ── Actions ──────────────────────────────────────────────────────────────

  Future<void> _toggleNotifications(Traitement t,
      {required bool valeur}) async {
    final provider = Provider.of<TraitementProvider>(context, listen: false);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    final ok = await provider.updateTraitement(
      id: t.id.toString(),
      nom: t.nom,
      dosage: t.dosage,
      posologie: t.posologie,
      frequence: t.frequence,
      dateDebut: t.dateDebut,
      duree: t.duree,
      notes: t.notes,
      isActif: valeur,
    );
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok
          ? (valeur
              ? l10n.notificationsEnabledForTreatment(t.nom)
              : l10n.notificationsDisabledForTreatment(t.nom))
          : (provider.errorMessage ?? l10n.notificationStateUpdateFailed)),
      backgroundColor:
          ok ? theme.colorScheme.secondary : theme.colorScheme.error,
    ));
  }

  void _editTraitement(Traitement t) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditTraitementScreen(traitement: t)),
    ).then((_) => _loadTraitements());
  }

  void _confirmDelete(Traitement t) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.deleteTreatmentTitle),
        content: Text(l10n.confirmDeleteTreatment(t.nom)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteTraitement(t);
            },
            child: Text(l10n.delete,
                style: TextStyle(color: theme.colorScheme.error)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteTraitement(Traitement t) async {
    final provider = Provider.of<TraitementProvider>(context, listen: false);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    final ok = await provider.deleteTraitement(t.id.toString());
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok
          ? l10n.successfulTreatmentDelete
          : (provider.errorMessage ?? l10n.unableToDeleteTreatment)),
      backgroundColor:
          ok ? theme.colorScheme.secondary : theme.colorScheme.error,
    ));
  }
}
