import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:asthmaguard2/providers/settings_provider.dart';
import 'package:asthmaguard2/utils/theme.dart';
import 'package:asthmaguard2/generated/l10n/app_localizations.dart';
import 'package:asthmaguard2/widgets/app_restart.dart';
import 'package:asthmaguard2/services/prediction_notification_service.dart';
import 'package:asthmaguard2/services/traitement_notification_service.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final l10n = AppLocalizations.of(context)!;
    final lang = settingsProvider.locale.languageCode;

    final isDarkMode = settingsProvider.themeMode == ThemeMode.dark;
    final currentLanguage = settingsProvider.getLanguageName(lang);
    final List<String> languages = ['English', 'Français', 'العربية'];
    final bool isMasterEnabled = settingsProvider.notificationsEnabled;

    // ── Local Translation Maps for hardcoded fields ───────────────────────
    final Map<String, Map<String, String>> localTranslations = {
      'en': {
        'treatment_title': 'Treatment Reminders',
        'treatment_sub': 'Alerts for taking your medication',
        'ai_title': 'Crisis Alerts (AI)',
        'ai_sub': 'Prevention of environmental risks',
        'asthma_info_sec': 'Asthma Information',
        'what_is_asthma': 'What is Asthma?',
        'asthma_triggers': 'Asthma Triggers',
        'emergency_signs': 'Emergency Signs',
        'gina_title': 'Official Guidelines',
        'gina_sub': 'Visit the GINA website (ginasthma.org)',
        // Dialog Contents
        'what_is_asthma_desc': 'Asthma is a chronic respiratory condition that affects the airways in the lungs. It causes inflammation and narrowing of the airways, making it difficult to breathe.\n\nCommon symptoms include:\n• Wheezing\n• Shortness of breath\n• Chest tightness\n• Coughing',
        'asthma_triggers_desc': 'Common triggers include:\n\n• Allergens (pollen, dust mites)\n• Air pollution\n• Irritants (smoke, fumes)\n• Weather conditions\n• Physical activity',
        'emergency_signs_desc': 'Seek immediate medical attention if you experience:\n\n• Severe shortness of breath\n• Rapid breathing\n• Bluish tint to lips/fingernails\n• Peak flow in the red zone',
      },
      'fr': {
        'treatment_title': 'Rappels de traitement',
        'treatment_sub': 'Alertes pour vos prises de médicaments',
        'ai_title': 'Alertes de Crise (IA)',
        'ai_sub': 'Préventions des risques environnementaux',
        'asthma_info_sec': 'Informations sur l\'asthme',
        'what_is_asthma': 'Qu\'est-ce que l\'asthme ?',
        'asthma_triggers': 'Facteurs déclencheurs',
        'emergency_signs': 'Signes d\'urgence',
        'gina_title': 'Directives Officielles',
        'gina_sub': 'Visiter le site web de la GINA (ginasthma.org)',
        // Dialog Contents
        'what_is_asthma_desc': 'L\'asthme est une affection respiratoire chronique qui touche les voies respiratoires pulmonaires. Elle provoque une inflammation et un rétrécissement des voies respiratoires, rendant la respiration difficile.\n\nLes symptômes courants comprennent :\n• Sifflements respiratoires\n• Essoufflement\n• Sensation d\'oppression thoracique\n• Toux',
        'asthma_triggers_desc': 'Les facteurs déclencheurs fréquents comprennent :\n\n• Les allergènes (pollen, acariens)\n• La pollution de l\'air\n• Les irritants (fumée, vapeurs)\n• Les conditions météorologiques\n• L\'activité physique',
        'emergency_signs_desc': 'Consultez immédiatement un médecin si vous présentez :\n\n• Un essoufflement sévère\n• Une respiration rapide\n• Une coloration bleutée des lèvres ou des ongles\n• Un débit de pointe (peak flow) dans la zone rouge',
      },
      'ar': {
        'treatment_title': 'تذكيرات العلاج',
        'treatment_sub': 'تنبيهات لمواعيد تناول الأدوية',
        'ai_title': 'تنبيهات النوبات (ذكاء اصطناعي)',
        'ai_sub': 'الوقاية من المخاطر البيئية',
        'asthma_info_sec': 'معلومات عن الربو',
        'what_is_asthma': 'ما هو الربو؟',
        'asthma_triggers': 'مثيرات الربو',
        'emergency_signs': 'علامات الطوارئ',
        'gina_title': 'التوجيهات العالمية',
        'gina_sub': 'زيارة الموقع الرسمي لمنظمة GINA',
        // Dialog Contents
        'what_is_asthma_desc': 'الربو هو حالة تنفسية مزمنة تؤثر على الممرات الهوائية في الرئتين. يسبب التهاب وضيق هذه الممرات، مما يجعل التنفس صعباً.\n\nالأعراض الشائعة تشمل:\n• الصفير عند التنفس (الأزيز)\n• ضيق التنفس\n• انقباض أو ثقل في الصدر\n• السعال',
        'asthma_triggers_desc': 'المثيرات الشائعة تشمل:\n\n• مسببات الحساسية (حبوب اللقاح، غبار المنزل)\n• تلوث الهواء\n• المواد المزعجة (الدخان، الأبخرة)\n• الظروف الجوية المتغيرة\n• المجهود البدني الشديد',
        'emergency_signs_desc': 'اطلب الرعاية الطبية الفورية إذا واجهت:\n\n• ضيق شديد في التنفس\n• تسارع كبير في التنفس\n• زرقة في الشفاه أو الأظافر\n• مؤشر تدفق الهواء في المنطقة الحمراء',
      },
    };

    // Fallback accessor safely pointing to current language map
    String t(String key) => localTranslations[lang]?[key] ?? localTranslations['en']![key]!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── SECTION APPARENCE ──
            _buildSectionTitle(l10n.theme, theme),
            const SizedBox(height: 8),
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest.withAlpha(76),
              child: SwitchListTile(
                title: Text(l10n.darkMode),
                value: isDarkMode,
                secondary: const Icon(Icons.dark_mode_outlined),
                activeColor: AppTheme.primaryColor,
                onChanged: (value) {
                  settingsProvider.setThemeMode(value ? ThemeMode.dark : ThemeMode.light);
                },
              ),
            ),
            const SizedBox(height: 16),

            // ── SECTION LANGUE ──
            _buildSectionTitle(l10n.language, theme),
            const SizedBox(height: 8),
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest.withAlpha(76),
              child: Column(
                children: languages.map((language) {
                  final isSelected = currentLanguage == language;
                  return ListTile(
                    title: Text(language),
                    trailing: isSelected
                        ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
                        : const Icon(Icons.circle_outlined, color: Colors.grey),
                    onTap: () {
                      if (!isSelected) {
                        String feedback = "Changement de langue...";
                        if (language == 'English') feedback = "Changing language...";
                        if (language == 'العربية') feedback = "جاري تغيير اللغة...";

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(feedback),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                        final newLocale = settingsProvider.getLocaleFromLanguageName(language);
                        settingsProvider.setLocale(newLocale);
                        AppRestart.restartApp(context);
                      }
                    },
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // ── SECTION NOTIFICATIONS ──
            _buildSectionTitle(l10n.notification, theme),
            const SizedBox(height: 8),
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest.withAlpha(76),
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text(l10n.enableNotifications),
                    value: isMasterEnabled,
                    secondary: const Icon(Icons.notifications_active_outlined),
                    activeColor: AppTheme.primaryColor,
                    onChanged: (value) async {
                      if (value) {
                        final allowed = await settingsProvider.isNotificationAllowed();
                        if (!allowed) {
                          final granted = await settingsProvider.requestNotificationPermissions();
                          if (!granted) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.notificationPermissionDenied),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                            return;
                          }
                        }
                        if (settingsProvider.treatmentRemindersEnabled) {
                          await TraitementNotificationService.instance.init();
                        }
                        if (settingsProvider.predictionAlertsEnabled) {
                          await PredictionNotificationService.instance.init();
                        }
                      } else {
                        await PredictionNotificationService.instance.cancelAllPredictionAlerts();
                      }
                      await settingsProvider.setNotificationsEnabled(value);
                    },
                  ),
                  const Divider(height: 1),
                  
                  // Sous-interrupteur : Traitements Localisés
                  SwitchListTile(
                    title: Text(t('treatment_title')),
                    subtitle: Text(t('treatment_sub')),
                    secondary: Icon(
                      Icons.medication_outlined,
                      color: isMasterEnabled ? theme.colorScheme.primary : theme.disabledColor,
                    ),
                    value: isMasterEnabled ? settingsProvider.treatmentRemindersEnabled : false,
                    activeColor: AppTheme.primaryColor,
                    onChanged: isMasterEnabled
                        ? (value) async {
                            await settingsProvider.setTreatmentRemindersEnabled(value);
                            if (value) {
                              await TraitementNotificationService.instance.init();
                            }
                          }
                        : null,
                  ),
                  
                  // Sous-interrupteur : Prédictions IA Localisées
                  SwitchListTile(
                    title: Text(t('ai_title')),
                    subtitle: Text(t('ai_sub')),
                    secondary: Icon(
                      Icons.warning_amber_outlined,
                      color: isMasterEnabled ? theme.colorScheme.primary : theme.disabledColor,
                    ),
                    value: isMasterEnabled ? settingsProvider.predictionAlertsEnabled : false,
                    activeColor: AppTheme.primaryColor,
                    onChanged: isMasterEnabled
                        ? (value) async {
                            await settingsProvider.setPredictionAlertsEnabled(value);
                            if (value) {
                              await PredictionNotificationService.instance.init();
                            } else {
                              await PredictionNotificationService.instance.cancelAllPredictionAlerts();
                            }
                          }
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // ── SECTION INFO ASTHME LOCALISÉE ──
            _buildSectionTitle(t('asthma_info_sec'), theme),
            const SizedBox(height: 8),
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest.withAlpha(76),
              child: Column(
                children: [
                  _buildListTile(
                    title: t('what_is_asthma'),
                    icon: Icons.medical_information_outlined,
                    onTap: () => _showAsthmaInfoDialog(
                      context,
                      t('what_is_asthma'),
                      t('what_is_asthma_desc'),
                    ),
                  ),
                  const Divider(height: 1),
                  _buildListTile(
                    title: t('asthma_triggers'),
                    icon: Icons.air_outlined,
                    onTap: () => _showAsthmaInfoDialog(
                      context,
                      t('asthma_triggers'),
                      t('asthma_triggers_desc'),
                    ),
                  ),
                  const Divider(height: 1),
                  _buildListTile(
                    title: t('emergency_signs'),
                    icon: Icons.emergency_outlined,
                    onTap: () => _showAsthmaInfoDialog(
                      context,
                      t('emergency_signs'),
                      t('emergency_signs_desc'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── SECTION RECOMMANDATIONS GINA (AJOUTÉE) ──
            _buildSectionTitle('Global Initiative for Asthma', theme),
            const SizedBox(height: 8),
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest.withAlpha(76),
              child: _buildListTile(
                title: t('gina_title'),
                subtitle: t('gina_sub'),
                icon: Icons.language_outlined,
                onTap: () => _launchURL('https://ginasthma.org/'),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // Fonction pour ouvrir les liens externes de manière sécurisée
  Future<void> _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not launch $urlString'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showAsthmaInfoDialog(BuildContext context, String title, String content) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(content)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, right: 8.0),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildListTile({
    required String title, 
    String? subtitle, 
    required IconData icon, 
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}