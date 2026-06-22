import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:asthmaguard2/models/trigger.dart';
import 'package:asthmaguard2/providers/trigger_provider.dart';
import 'package:asthmaguard2/screens/trigger/add_trigger_screen.dart';
import 'package:asthmaguard2/screens/trigger/edit_trigger_screen.dart';
import 'package:asthmaguard2/utils/theme.dart';
import 'package:asthmaguard2/utils/string_extensions.dart';
import 'package:asthmaguard2/widgets/common/loading_indicator.dart';
import 'package:asthmaguard2/generated/l10n/app_localizations.dart';

class TriggerListScreen extends StatefulWidget {
  const TriggerListScreen({Key? key}) : super(key: key);

  @override
  State<TriggerListScreen> createState() => _TriggerListScreenState();
}

class _TriggerListScreenState extends State<TriggerListScreen> {
  @override
  void initState() {
    super.initState();
    _loadTriggers();
  }

  Future<void> _loadTriggers() async {
    await Provider.of<TriggerProvider>(context, listen: false).fetchTriggers();
  }

  @override
  Widget build(BuildContext context) {
    final triggerProvider = Provider.of<TriggerProvider>(context);
    final triggers = triggerProvider.triggers;
    final isLoading = triggerProvider.status == TriggerStatus.loading;
    final hasError = triggerProvider.status == TriggerStatus.error;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
            AppLocalizations.of(context)?.myTriggers ?? 'Mes Déclencheurs'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadTriggers,
        child: isLoading
            ? LoadingIndicator(
                message:
                    AppLocalizations.of(context)?.loading ?? 'Chargement...')
            : hasError
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          AppLocalizations.of(context)?.errorOccurred ??
                              'Une erreur s\'est produite',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          triggerProvider.errorMessage ?? 'Unknown error',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadTriggers,
                          child: Text(AppLocalizations.of(context)?.tryAgain ??
                              'Réessayer'),
                        ),
                      ],
                    ),
                  )
                : triggers.isEmpty
                    ? _buildEmptyState(theme)
                    : _buildTriggerList(triggers, theme),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddTriggerScreen(),
            ),
          ).then((_) => _loadTriggers());
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.warning_amber_outlined,
            size: 80,
            color: theme.colorScheme.primary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)?.noTriggersAddedYet ??
                'Aucun déclencheur ajouté pour l\'instant',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)?.tapThePlusButtonToAddTrigger ??
                'Appuyez sur le bouton + pour ajouter votre premier déclencheur',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Text(
              AppLocalizations.of(context)?.triggersHelpUs ??
                  'Les déclencheurs nous aident à surveiller les facteurs environnementaux qui peuvent affecter votre asthme.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTriggerList(List<Trigger> triggers, ThemeData theme) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: triggers.length,
      itemBuilder: (context, index) {
        final trigger = triggers[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _getTriggerIcon(trigger.pollutant),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getPollutantName(trigger.pollutant),
                            style: theme.textTheme.titleLarge,
                          ),
                          Row(
                            children: [
                              _buildSeverityBadge(trigger.severity),
                              const SizedBox(width: 8),
                              Text(
                                'Threshold: ${trigger.threshold}',
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          _editTrigger(trigger);
                        } else if (value == 'delete') {
                          _confirmDeleteTrigger(trigger);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit),
                              SizedBox(width: 8),
                              Text('Edit'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete, color: Colors.red),
                              SizedBox(width: 8),
                              Text('Delete',
                                  style: TextStyle(color: Colors.red)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const Divider(),
                Text(
                  _getTriggerDescription(trigger.pollutant, trigger.threshold),
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _getTriggerIcon(String pollutant) {
    IconData icon;
    Color color;

    switch (pollutant) {
      case 'pm25':
      case 'pm10':
        icon = Icons.blur_on;
        color = Colors.brown;
        break;
      case 'o3':
        icon = Icons.air;
        color = Colors.blue;
        break;
      case 'no2':
      case 'so2':
        icon = Icons.cloud;
        color = Colors.orange;
        break;
      case 'co':
        icon = Icons.local_fire_department;
        color = Colors.red;
        break;
      case 'bc':
        icon = Icons.smoke_free;
        color = Colors.grey;
        break;
      case 'nh3':
        icon = Icons.science;
        color = Colors.purple;
        break;
      default:
        icon = Icons.warning_amber;
        color = AppTheme.primaryColor;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        icon,
        color: color,
        size: 28,
      ),
    );
  }

  String _getPollutantName(String pollutant) {
    switch (pollutant) {
      case 'pm25':
        return 'PM2.5 (Fine Particles)';
      case 'pm10':
        return 'PM10 (Coarse Particles)';
      case 'o3':
        return 'Ozone (O₃)';
      case 'no2':
        return 'Nitrogen Dioxide (NO₂)';
      case 'so2':
        return 'Sulfur Dioxide (SO₂)';
      case 'co':
        return 'Carbon Monoxide (CO)';
      case 'bc':
        return 'Black Carbon (BC)';
      case 'nh3':
        return 'Ammonia (NH₃)';
      default:
        return pollutant.toUpperCase();
    }
  }

  Widget _buildSeverityBadge(String severity) {
    Color color;

    switch (severity) {
      case 'low':
        color = Colors.green;
        break;
      case 'moderate':
        color = Colors.orange;
        break;
      case 'high':
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color),
      ),
      child: Text(
        severity.capitalize(),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  String _getTriggerDescription(String pollutant, double threshold) {
    String unit;
    String description;

    switch (pollutant) {
      case 'pm25':
        unit = 'µg/m³';
        description =
            'Fine particulate matter that can penetrate deep into the lungs.';
        break;
      case 'pm10':
        unit = 'µg/m³';
        description = 'Coarse particulate matter from dust, pollen, and mold.';
        break;
      case 'o3':
        unit = 'ppm';
        description =
            'Ground-level ozone formed by chemical reactions between pollutants.';
        break;
      case 'no2':
        unit = 'ppm';
        description =
            'Nitrogen dioxide from vehicle emissions and power plants.';
        break;
      case 'so2':
        unit = 'ppm';
        description =
            'Sulfur dioxide from fossil fuel combustion and industrial processes.';
        break;
      case 'co':
        unit = 'ppm';
        description = 'Carbon monoxide from incomplete combustion of fuels.';
        break;
      case 'bc':
        unit = 'µg/m³';
        description = 'Black carbon from diesel engines and biomass burning.';
        break;
      case 'nh3':
        unit = 'ppm';
        description =
            'Ammonia from agricultural activities and waste management.';
        break;
      default:
        unit = '';
        description =
            'Environmental pollutant that may trigger asthma symptoms.';
        break;
    }

    return 'You will be alerted when $pollutant levels exceed $threshold $unit. $description';
  }

  void _editTrigger(Trigger trigger) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditTriggerScreen(trigger: trigger),
      ),
    ).then((_) => _loadTriggers());
  }

  void _confirmDeleteTrigger(Trigger trigger) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Trigger'),
        content: Text(
            'Are you sure you want to delete the ${_getPollutantName(trigger.pollutant)} trigger?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);

              final triggerProvider =
                  Provider.of<TriggerProvider>(context, listen: false);
              final success =
                  await triggerProvider.deleteTrigger(trigger.id.toString());

              if (mounted) {
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Trigger deleted successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(triggerProvider.errorMessage ??
                          'Failed to delete trigger'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
