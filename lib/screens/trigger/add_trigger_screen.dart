import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:asthmaguard2/providers/trigger_provider.dart';
import 'package:asthmaguard2/utils/constants.dart';
import 'package:asthmaguard2/utils/validators.dart';
import 'package:asthmaguard2/widgets/common/custom_button.dart';
import 'package:asthmaguard2/widgets/common/custom_text_field.dart';
import 'package:asthmaguard2/widgets/common/loading_indicator.dart';
import 'package:asthmaguard2/generated/l10n/app_localizations.dart';

class AddTriggerScreen extends StatefulWidget {
  const AddTriggerScreen({Key? key}) : super(key: key);

  @override
  State<AddTriggerScreen> createState() => _AddTriggerScreenState();
}

class _AddTriggerScreenState extends State<AddTriggerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _thresholdController = TextEditingController();
  String _selectedPollutant = 'pm25';

  @override
  void initState() {
    super.initState();
    // Initialiser le champ de seuil avec la valeur recommandée pour le polluant sélectionné
    _thresholdController.text = _getRecommendedThreshold(_selectedPollutant);
  }

  @override
  void dispose() {
    _thresholdController.dispose();
    super.dispose();
  }

  Future<void> _addTrigger() async {
    if (_formKey.currentState?.validate() ?? false) {
      final triggerProvider =
          Provider.of<TriggerProvider>(context, listen: false);

      if (kDebugMode) {
        print(
            'AddTriggerScreen: Adding trigger: pollutant=$_selectedPollutant, threshold=${_thresholdController.text.trim()}');
      }

      // Convertir la valeur du seuil en double
      double threshold;
      try {
        threshold = double.parse(_thresholdController.text.trim());
      } catch (e) {
        if (kDebugMode) {
          print('AddTriggerScreen: Error parsing threshold: $e');
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invalid threshold value'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Vérifier que le polluant est valide
      if (!AppConstants.pollutantTypes.contains(_selectedPollutant)) {
        if (kDebugMode) {
          print(
              'AddTriggerScreen: Invalid parameter type: $_selectedPollutant');
          print(
              'AddTriggerScreen: Valid parameter types: ${AppConstants.pollutantTypes}');
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Invalid parameter type. Must be one of: ${AppConstants.pollutantTypes.join(", ")}'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final success = await triggerProvider.addTrigger(
        pollutant: _selectedPollutant,
        threshold: threshold,
      );

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  AppLocalizations.of(context)?.successfulTriggerAdd ??
                      'Trigger added successfully'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        } else {
          // Extraire le message d'erreur
          String errorMessage =
              triggerProvider.errorMessage ?? 'Failed to add trigger';

          // Vérifier si l'erreur concerne le type de polluant
          if (errorMessage.contains('pollutant') ||
              errorMessage.contains('parameter')) {
            errorMessage =
                'The parameter type is required. Please select a valid pollutant.';
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final triggerProvider = Provider.of<TriggerProvider>(context);
    final isLoading = triggerProvider.status == TriggerStatus.loading;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Trigger'),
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
                Text(
                  'Add a New Trigger',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Set up environmental triggers that affect your asthma',
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),

                // Pollutant Selection
                Text(
                  'Select Pollutant',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                _buildPollutantDropdown(theme),
                const SizedBox(height: 24),

                // Pollutant Information
                _buildPollutantInfo(theme),
                const SizedBox(height: 24),

                // Threshold
                Text(
                  'Set Threshold',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'You will be notified when the pollutant level exceeds this threshold',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _thresholdController,
                  label: 'Threshold',
                  hint: 'Enter threshold value',
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: Validators.validateThreshold,
                  prefix: const Icon(Icons.warning_amber_outlined),
                  suffix: Text(_getPollutantUnit(_selectedPollutant)),
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _addTrigger(),
                ),
                const SizedBox(height: 32),

                // Add Button
                CustomButton(
                  text: 'Add Trigger',
                  onPressed: _addTrigger,
                  isLoading: isLoading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPollutantDropdown(ThemeData theme) {
    return DropdownButtonFormField<String>(
      value: _selectedPollutant,
      decoration: const InputDecoration(
        labelText: 'Pollutant',
        prefixIcon: Icon(Icons.warning_amber_outlined),
      ),
      items: AppConstants.pollutantTypes.map((pollutant) {
        return DropdownMenuItem<String>(
          value: pollutant,
          child: Text(_getPollutantName(pollutant)),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          setState(() {
            _selectedPollutant = value;
            // Mettre à jour le champ de seuil avec la valeur recommandée pour le polluant sélectionné
            _thresholdController.text = _getRecommendedThreshold(value);
          });
        }
      },
    );
  }

  Widget _buildPollutantInfo(ThemeData theme) {
    return Card(
      elevation: 1,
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
                _getPollutantIcon(_selectedPollutant),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getPollutantName(_selectedPollutant),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Measured in ${_getPollutantUnit(_selectedPollutant)}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              _getPollutantDescription(_selectedPollutant),
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Recommended threshold: ${_getRecommendedThreshold(_selectedPollutant)} ${_getPollutantUnit(_selectedPollutant)}',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _getPollutantIcon(String pollutant) {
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
        color = Theme.of(context).colorScheme.primary;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withAlpha(25), // 0.1 * 255 = 25.5, arrondi à 25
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

  String _getPollutantUnit(String pollutant) {
    switch (pollutant) {
      case 'pm25':
      case 'pm10':
      case 'bc':
        return 'µg/m³';
      case 'o3':
      case 'no2':
      case 'so2':
      case 'co':
      case 'nh3':
        return 'ppm';
      default:
        return '';
    }
  }

  String _getPollutantDescription(String pollutant) {
    switch (pollutant) {
      case 'pm25':
        return 'Fine particulate matter that can penetrate deep into the lungs and bloodstream. Sources include vehicle emissions, industrial processes, and wildfires.';
      case 'pm10':
        return 'Coarse particulate matter from dust, pollen, and mold. Can cause irritation of the airways and trigger asthma symptoms.';
      case 'o3':
        return 'Ground-level ozone formed by chemical reactions between pollutants. Can cause inflammation and damage to lung tissues.';
      case 'no2':
        return 'Nitrogen dioxide from vehicle emissions and power plants. Can irritate airways and increase susceptibility to respiratory infections.';
      case 'so2':
        return 'Sulfur dioxide from fossil fuel combustion and industrial processes. Can cause constriction of airways and trigger asthma attacks.';
      case 'co':
        return 'Carbon monoxide from incomplete combustion of fuels. Reduces oxygen delivery to the body\'s organs and tissues.';
      case 'bc':
        return 'Black carbon from diesel engines and biomass burning. Can penetrate deep into the lungs and cause respiratory issues.';
      case 'nh3':
        return 'Ammonia from agricultural activities and waste management. Can irritate the respiratory system and form secondary particles.';
      default:
        return 'Environmental pollutant that may trigger asthma symptoms.';
    }
  }

  String _getRecommendedThreshold(String pollutant) {
    switch (pollutant) {
      case 'pm25':
        return '12';
      case 'pm10':
        return '50';
      case 'o3':
        return '0.07';
      case 'no2':
        return '0.1';
      case 'so2':
        return '0.075';
      case 'co':
        return '9';
      case 'bc':
        return '5';
      case 'nh3':
        return '0.5';
      default:
        return '0';
    }
  }
}
