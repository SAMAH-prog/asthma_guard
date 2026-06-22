import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:asthmaguard2/models/trigger.dart';
import 'package:asthmaguard2/providers/trigger_provider.dart';
import 'package:asthmaguard2/utils/constants.dart';
import 'package:asthmaguard2/utils/validators.dart';
import 'package:asthmaguard2/widgets/common/custom_button.dart';
import 'package:asthmaguard2/widgets/common/custom_text_field.dart';
import 'package:asthmaguard2/widgets/common/loading_indicator.dart';
import 'package:asthmaguard2/utils/theme.dart';
import 'package:asthmaguard2/utils/string_extensions.dart';

class EditTriggerScreen extends StatefulWidget {
  final Trigger trigger;

  const EditTriggerScreen({
    super.key,
    required this.trigger,
  });

  @override
  State<EditTriggerScreen> createState() => _EditTriggerScreenState();
}

class _EditTriggerScreenState extends State<EditTriggerScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _thresholdController;
  late String _selectedSeverity;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _thresholdController = TextEditingController(text: widget.trigger.threshold.toString());
    _selectedSeverity = widget.trigger.severity;

    // Add listener to detect changes
    _thresholdController.addListener(_onFieldChanged);
  }

  @override
  void dispose() {
    _thresholdController.dispose();
    super.dispose();
  }

  void _onFieldChanged() {
    final newThreshold = double.tryParse(_thresholdController.text.trim()) ?? widget.trigger.threshold;
    final thresholdChanged = newThreshold != widget.trigger.threshold;
    final severityChanged = _selectedSeverity != widget.trigger.severity;

    setState(() {
      _hasChanges = thresholdChanged || severityChanged;
    });
  }

  Future<void> _updateTrigger() async {
    if (_formKey.currentState?.validate() ?? false) {
      final triggerProvider = Provider.of<TriggerProvider>(context, listen: false);

      if (kDebugMode) {
        print('EditTriggerScreen: Updating trigger: id=${widget.trigger.id}, threshold=${_thresholdController.text.trim()}, severity=$_selectedSeverity');
      }

      // Convert threshold to double
      double threshold;
      try {
        threshold = double.parse(_thresholdController.text.trim());
      } catch (e) {
        if (kDebugMode) {
          print('EditTriggerScreen: Error parsing threshold: $e');
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invalid threshold value'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Validate threshold is non-negative
      if (threshold < 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Threshold must be at least 0'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Validate severity is one of the allowed values
      if (!AppConstants.triggerSeverityLevels.contains(_selectedSeverity)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Invalid severity level. Must be one of: ${AppConstants.triggerSeverityLevels.join(", ")}'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final success = await triggerProvider.updateTrigger(
        id: widget.trigger.id.toString(),
        threshold: threshold,
        severity: _selectedSeverity,
      );

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Trigger updated successfully'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(triggerProvider.errorMessage ?? 'Failed to update trigger'),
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
    // Use direct strings instead of localization for now
    // final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Trigger'),
        actions: [
          if (_hasChanges)
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: isLoading ? null : _updateTrigger,
              tooltip: 'Save Changes',
            ),
        ],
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
                  'Edit Trigger',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Update the threshold and severity for this trigger',
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),

                // Pollutant Information (non-editable)
                _buildPollutantInfo(theme),
                const SizedBox(height: 24),

                // Threshold Input
                Text(
                  'Threshold',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _thresholdController,
                  label: 'Threshold',
                  hint: 'Enter threshold value',
                  validator: Validators.validateThreshold,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  prefix: const Icon(Icons.warning_amber),
                ),
                const SizedBox(height: 24),

                // Severity Selection
                Text(
                  'Severity',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                _buildSeveritySelector(theme),
                const SizedBox(height: 32),

                // Update Button
                CustomButton(
                  text: 'Save Changes',
                  onPressed: _hasChanges ? _updateTrigger : null,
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

  Widget _buildPollutantInfo(ThemeData theme) {
    return Card(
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
                _getPollutantIcon(widget.trigger.pollutant),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getPollutantName(widget.trigger.pollutant),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Measured in ${_getPollutantUnit(widget.trigger.pollutant)}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              _getPollutantDescription(widget.trigger.pollutant),
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeveritySelector(ThemeData theme) {
    return Row(
      children: AppConstants.triggerSeverityLevels.map((severity) {
        return Expanded(
          child: _buildSeverityOption(
            severity.capitalize(),
            severity,
            _getSeverityColor(severity),
            theme,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSeverityOption(
    String label,
    String value,
    Color color,
    ThemeData theme,
  ) {
    final isSelected = _selectedSeverity == value;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedSeverity = value;
            _onFieldChanged();
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          decoration: BoxDecoration(
            color: isSelected ? color.withAlpha(51) : Colors.transparent, // 0.2 opacity = 51/255
            border: Border.all(
              color: isSelected ? color : Colors.grey.shade300,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Icon(
                Icons.warning_amber,
                color: isSelected ? color : Colors.grey,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? color : Colors.grey,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _getPollutantIcon(String pollutant) {
    IconData iconData;
    Color iconColor = AppTheme.primaryColor;

    switch (pollutant) {
      case 'pm25':
        iconData = Icons.air;
        break;
      case 'pm10':
        iconData = Icons.air;
        break;
      case 'o3':
        iconData = Icons.cloud;
        break;
      case 'no2':
        iconData = Icons.factory;
        break;
      case 'so2':
        iconData = Icons.factory;
        break;
      case 'co':
        iconData = Icons.local_fire_department;
        break;
      case 'bc':
        iconData = Icons.smoke_free;
        break;
      case 'nh3':
        iconData = Icons.science;
        break;
      default:
        iconData = Icons.warning_amber;
        break;
    }

    return Icon(iconData, color: iconColor, size: 32);
  }

  String _getPollutantName(String pollutant) {
    switch (pollutant) {
      case 'pm25':
        return 'PM2.5';
      case 'pm10':
        return 'PM10';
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
        return 'μg/m³';
      case 'o3':
      case 'no2':
      case 'so2':
      case 'nh3':
        return 'ppm';
      case 'co':
        return 'ppm';
      default:
        return 'units';
    }
  }

  String _getPollutantDescription(String pollutant) {
    switch (pollutant) {
      case 'pm25':
        return 'Fine particulate matter with a diameter of 2.5 micrometers or less. Can penetrate deep into the lungs and bloodstream.';
      case 'pm10':
        return 'Particulate matter with a diameter of 10 micrometers or less. Can cause respiratory issues.';
      case 'o3':
        return 'Ground-level ozone formed by chemical reactions between oxides of nitrogen and volatile organic compounds in sunlight.';
      case 'no2':
        return 'Nitrogen dioxide from vehicle emissions and power plants. Can cause inflammation of airways.';
      case 'so2':
        return 'Sulfur dioxide from fossil fuel combustion. Can cause respiratory symptoms and breathing difficulties.';
      case 'co':
        return 'Carbon monoxide from incomplete combustion of fuels. Reduces oxygen delivery to organs.';
      case 'bc':
        return 'Black carbon from diesel engines and biomass burning. Can cause respiratory and cardiovascular issues.';
      case 'nh3':
        return 'Ammonia from agricultural activities and waste management. Can irritate airways.';
      default:
        return 'Environmental pollutant that may trigger asthma symptoms.';
    }
  }

  Color _getSeverityColor(String severity) {
    switch (severity) {
      case 'low':
        return Colors.green;
      case 'moderate':
        return Colors.orange;
      case 'high':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

// Using StringExtension from utils/string_extensions.dart

class LoadingOverlay extends StatelessWidget {
  final bool isLoading;
  final Widget child;

  const LoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Container(
            color: Colors.black.withAlpha(77), // 0.3 opacity = 77/255
            child: const Center(
              child: LoadingIndicator(),
            ),
          ),
      ],
    );
  }
}
