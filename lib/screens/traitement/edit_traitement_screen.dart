import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:asthmaguard2/models/traitement.dart';
import 'package:asthmaguard2/providers/traitement_provider.dart';
import 'package:asthmaguard2/utils/constants.dart';
import 'package:asthmaguard2/utils/medication_icon_helper.dart';
import 'package:asthmaguard2/widgets/common/custom_button.dart';
import 'package:asthmaguard2/widgets/common/custom_text_field.dart';
import 'package:asthmaguard2/widgets/common/loading_indicator.dart';
import 'package:asthmaguard2/generated/l10n/app_localizations.dart';
import 'package:asthmaguard2/providers/settings_provider.dart';
import 'package:asthmaguard2/screens/settings/settings_screen.dart';

class EditTraitementScreen extends StatefulWidget {
  final Traitement traitement;

  const EditTraitementScreen({
    super.key,
    required this.traitement,
  });

  @override
  State<EditTraitementScreen> createState() => _EditTraitementScreenState();
}

class _EditTraitementScreenState extends State<EditTraitementScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _dosageAmountController;
  final List<String> _dosageUnits = ['mg', 'bouffées'];
  late String _dosageUnit;
  late final TextEditingController _dureeController;
  late final TextEditingController _notesController;

  late DateTime _dateDebut;
  late List<TimeOfDay> _intakeTimes;
  late String _frequence;
  late bool _isActif;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    final dosageParts = _splitDosage(widget.traitement.dosage);
    _dosageAmountController =
        TextEditingController(text: dosageParts['amount'] ?? '');
    _dosageUnit = dosageParts['unit'] ?? _dosageUnits.first;
    _dureeController =
        TextEditingController(text: widget.traitement.duree.toString());
    _notesController =
        TextEditingController(text: widget.traitement.notes ?? '');

    _dateDebut = widget.traitement.dateDebut;
    _intakeTimes = _parseIntakeTimes(widget.traitement.posologie);
    _frequence = widget.traitement.frequence.isNotEmpty
        ? widget.traitement.frequence
        : AppConstants.traitementFrequencies.first;
    _isActif = widget.traitement.isActif;

    _dosageAmountController.addListener(_onFieldChanged);
    _dureeController.addListener(_onFieldChanged);
    _notesController.addListener(_onFieldChanged);
  }

  List<TimeOfDay> _parseIntakeTimes(String posologie) {
    try {
      final times = posologie.split(',').map((t) => t.trim()).toList();
      return times.map((t) {
        final parts = t.split(':');
        return TimeOfDay(
          hour: int.parse(parts[0]),
          minute: int.parse(parts[1]),
        );
      }).toList();
    } catch (_) {
      return [const TimeOfDay(hour: 8, minute: 0)];
    }
  }

  int _getIntakeCount() {
    if (_frequence.contains('2 fois')) return 2;
    if (_frequence.contains('3 fois')) return 3;
    if (_frequence.contains('4 fois')) return 4;
    return 1;
  }

  void _updateIntakeTimes() {
    final count = _getIntakeCount();
    if (_intakeTimes.length < count) {
      while (_intakeTimes.length < count) {
        _intakeTimes.add(TimeOfDay(hour: 8 + _intakeTimes.length * 4, minute: 0));
      }
    } else if (_intakeTimes.length > count) {
      _intakeTimes = _intakeTimes.sublist(0, count);
    }
    setState(() {});
  }

  Map<String, String?> _splitDosage(String dosage) {
    final cleaned = dosage.trim();
    final parsed =
        RegExp(r'^\s*([\d.,]+)\s*(mg|bouffées)?\s*$', caseSensitive: false)
            .firstMatch(cleaned);
    if (parsed != null) {
      return {
        'amount': parsed.group(1)?.replaceAll(',', '.'),
        'unit': parsed.group(2)?.toLowerCase(),
      };
    }
    return {'amount': cleaned, 'unit': _dosageUnits.first};
  }

  void _onFieldChanged() {
    final currentDosage =
        '${_dosageAmountController.text.trim()} $_dosageUnit'.trim();
    final dosageChanged = currentDosage != widget.traitement.dosage.trim();
    final dateChanged = !_isSameDate(_dateDebut, widget.traitement.dateDebut);
    final timeChanged = _intakeTimes.map((t) => t.format(context)).join(', ') !=
        widget.traitement.posologie;
    final frequencyChanged = _frequence != widget.traitement.frequence;
    final durationChanged =
        _dureeController.text != widget.traitement.duree.toString();
    final notesChanged =
        _notesController.text.trim() != (widget.traitement.notes ?? '').trim();
    final actifChanged = _isActif != widget.traitement.isActif;

    final hasChanges = dosageChanged ||
        dateChanged ||
        timeChanged ||
        frequencyChanged ||
        durationChanged ||
        notesChanged ||
        actifChanged;

    if (hasChanges != _hasChanges) {
      setState(() {
        _hasChanges = hasChanges;
      });
    }
  }

  bool _isSameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  void dispose() {
    _dosageAmountController.dispose();
    _dureeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _dateDebut,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (selectedDate != null) {
      setState(() {
        _dateDebut = selectedDate;
        _onFieldChanged();
      });
    }
  }

  Future<void> _selectTime(int index) async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _intakeTimes[index],
    );

    if (pickedTime != null) {
      setState(() {
        _intakeTimes[index] = pickedTime;
        _onFieldChanged();
      });
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  String _localizeUnit(String unit, AppLocalizations l10n) {
    switch (unit) {
      case 'bouffées':
        return l10n.unitPuffs;
      case 'mg':
      default:
        return l10n.unitMg;
    }
  }

  Future<void> _updateTraitement() async {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    if (!_hasChanges) return;

    final duree = int.tryParse(_dureeController.text.trim()) ?? 0;
    if (duree <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.treatmentDurationMustBeGreaterThanZero),
          backgroundColor: theme.colorScheme.error,
        ),
      );
      return;
    }

    final dosage = '${_dosageAmountController.text.trim()} $_dosageUnit';
    final posologie = _intakeTimes.map((t) => t.format(context)).join(', ');

    final traitementProvider =
        Provider.of<TraitementProvider>(context, listen: false);

    final isActifSnapshot = _isActif;

    final success = await traitementProvider.updateTraitement(
      id: widget.traitement.id.toString(),
      nom: widget.traitement.nom,
      dosage: dosage,
      posologie: posologie,
      frequence: _frequence,
      dateDebut: _dateDebut,
      duree: duree,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      isActif: isActifSnapshot,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.successfulTreatmentUpdate),
          backgroundColor: theme.colorScheme.secondary,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              traitementProvider.errorMessage ?? l10n.unableToUpdateTreatment),
          backgroundColor: theme.colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final traitementProvider = Provider.of<TraitementProvider>(context);
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final isLoading = traitementProvider.status == TraitementStatus.loading;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    
    final bool globalEnabled = settingsProvider.notificationsEnabled;
    final bool treatmentEnabled = settingsProvider.treatmentRemindersEnabled;
    final bool areRemindersActive = globalEnabled && treatmentEnabled;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.editTreatmentTitle),
      ),
      body: LoadingOverlay(
        isLoading: isLoading,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  color: theme.colorScheme.primary.withAlpha(25),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        MedicationIconHelper.buildIconContainer(
                          widget.traitement.nom,
                          theme,
                          size: 28,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.traitement.nom,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const SizedBox.shrink(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: CustomTextField(
                        controller: _dosageAmountController,
                        label: l10n.quantity,
                        hint: l10n.exampleNumber('2'),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return l10n.enterQuantity;
                          }
                          final number = int.tryParse(value);
                          if (number == null || number <= 0) {
                            return l10n.invalidQuantity;
                          }
                          return null;
                        },
                        prefix: const Icon(Icons.exposure_plus_1),
                        textInputAction: TextInputAction.next,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 1,
                      child: DropdownButtonFormField<String>(
                        initialValue: _dosageUnit,
                        decoration: InputDecoration(
                          labelText: l10n.unit,
                          prefixIcon: const Icon(Icons.scale),
                        ),
                        items: _dosageUnits
                            .map((unit) => DropdownMenuItem(
                                  value: unit,
                                  child: Text(_localizeUnit(unit, l10n)),
                                ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _dosageUnit = value;
                              _onFieldChanged();
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _dureeController,
                  label: l10n.treatmentDurationDays,
                  hint: l10n.exampleNumber('14'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    final number = int.tryParse(value ?? '');
                    if (number == null || number <= 0) {
                      return l10n.enterValidDuration;
                    }
                    return null;
                  },
                  prefix: const Icon(Icons.calendar_today_outlined),
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.startDate),
                  subtitle: Text(_formatDate(_dateDebut)),
                  trailing:
                      Icon(Icons.date_range, color: theme.iconTheme.color),
                  onTap: _selectDate,
                ),
                const SizedBox(height: 16),

                // ==================== UPDATED FREQUENCY + TIMES ====================
                DropdownButtonFormField<String>(
                  initialValue: _frequence,
                  decoration: InputDecoration(
                    labelText: l10n.frequencyLabel,
                    prefixIcon: const Icon(Icons.repeat),
                  ),
                  items: AppConstants.traitementFrequencies
                      .asMap()
                      .entries
                      .map((entry) {
                    final labels = [
                      l10n.frequencyOnceDaily,
                      l10n.frequencyTwiceDaily,
                      l10n.frequencyThriceDaily,
                      l10n.frequencyFourTimesDaily,
                    ];
                    return DropdownMenuItem(
                      value: entry.value,
                      child: Text(labels[entry.key]),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _frequence = value;
                        _updateIntakeTimes();
                        _onFieldChanged();
                      });
                    }
                  },
                ),
                const SizedBox(height: 20),

                Text("Heures de prise",
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...List.generate(_intakeTimes.length, (index) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text("Prise ${index + 1}"),
                    subtitle: Text(_intakeTimes[index].format(context)),
                    trailing: const Icon(Icons.access_time),
                    onTap: () => _selectTime(index),
                  );
                }),
                // =================================================================

                const SizedBox(height: 16),
                CustomTextField(
                  controller: _notesController,
                  label: l10n.optionalNotes,
                  hint: l10n.addReminderOrComment,
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return null;
                    if (value.trim().length > 1000) {
                      return 'Notes must not exceed 1000 characters';
                    }
                    return null;
                  },
                  prefix: const Icon(Icons.note_outlined),
                ),
                const SizedBox(height: 16),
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
                              ScaffoldMessenger.of(context).hideCurrentSnackBar();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => const SettingsScreen()),
                              );
                            },
                          ),
                        ),
                      );
                    }
                  },
                  child: IgnorePointer(
                    ignoring: !areRemindersActive,
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.enableReminders),
                      subtitle: Text(l10n.receiveNotificationAtScheduledTime),
                      value: areRemindersActive ? _isActif : false,
                      activeThumbColor: theme.colorScheme.primary,
                      onChanged: areRemindersActive
                          ? (value) {
                              setState(() {
                                _isActif = value;
                                _onFieldChanged();
                              });
                            }
                          : null,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                CustomButton(
                  text: l10n.saveChanges,
                  onPressed: _hasChanges ? _updateTraitement : null,
                  isLoading: isLoading,
                  isDisabled: !_hasChanges,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}