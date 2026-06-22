import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:asthmaguard2/providers/auth_provider.dart';
import 'package:asthmaguard2/models/user.dart';
import 'package:asthmaguard2/utils/constants.dart';
import 'package:asthmaguard2/utils/validators.dart';
import 'package:asthmaguard2/utils/string_extensions.dart';
import 'package:asthmaguard2/widgets/common/custom_button.dart';
import 'package:asthmaguard2/widgets/common/custom_text_field.dart';
import 'package:asthmaguard2/screens/trigger/trigger_list_screen.dart';
import 'package:asthmaguard2/screens/location/location_selection_screen.dart';
import 'package:intl/intl.dart';
import 'package:asthmaguard2/generated/l10n/app_localizations.dart';
import 'package:asthmaguard2/providers/emergency_provider.dart';
import 'package:asthmaguard2/screens/medical_record/medical_record_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _userNameController;
  late TextEditingController _emailController;
  late TextEditingController _locationNameController;

  String? _selectedAsthmaSeverity;
  DateTime? _selectedDateOfBirth;
  bool _isEditing = false;

  // Location data
  double? _latitude;
  double? _longitude;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  @override
  void dispose() {
    _userNameController.dispose();
    _emailController.dispose();
    _locationNameController.dispose();
    super.dispose();
  }

  void _initializeControllers() {
    final user = Provider.of<AuthProvider>(context, listen: false).user;

    if (user == null) {
      if (kDebugMode) {
        print('WARNING: User is null in _initializeControllers');
      }

      // Initialiser avec des valeurs par défaut
      _userNameController = TextEditingController();
      _emailController = TextEditingController();
      _locationNameController = TextEditingController();

      _latitude = 0.0;
      _longitude = 0.0;
      _selectedAsthmaSeverity = null;
      _selectedDateOfBirth = null;

      return;
    }

    // Afficher les informations de l'utilisateur pour le débogage
    if (kDebugMode) {
      print('INITIALIZING CONTROLLERS WITH USER: ${user.toJson()}');
    }

    _userNameController = TextEditingController(text: user.userName);
    _emailController = TextEditingController(text: user.email);
    _locationNameController = TextEditingController(text: user.locationName);

    _latitude = user.latitude;
    _longitude = user.longitude;
    _selectedAsthmaSeverity = user.asthmaSeverity;
    _selectedDateOfBirth = user.dateOfBirth;
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateOfBirth ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null && picked != _selectedDateOfBirth) {
      setState(() {
        _selectedDateOfBirth = picked;
      });
    }
  }

  Future<void> _openLocationSelection(BuildContext context) async {
    final result = await Navigator.push<LocationData>(
      context,
      MaterialPageRoute(
        builder: (context) => LocationSelectionScreen(
          initialLatitude: _latitude,
          initialLongitude: _longitude,
          initialLocationName: _locationNameController.text,
          allowDirectUpdate: true, // Permettre la mise à jour directe
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _latitude = result.latitude;
        _longitude = result.longitude;
        _locationNameController.text = result.locationName;
      });

      // Si l'utilisateur a choisi de mettre à jour directement le profil
      if (result.updateProfile) {
        await _updateProfile();
      }
    }
  }

  Future<void> _updateProfile() async {
    if (_formKey.currentState?.validate() ?? false) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      final success = await authProvider.updateProfile(
        userName: _userNameController.text.trim(),
        email: _emailController.text.trim(),
        latitude: _latitude,
        longitude: _longitude,
        locationName: _locationNameController.text.trim(),
        asthmaSeverity: _selectedAsthmaSeverity,
        dateOfBirth: _selectedDateOfBirth,
      );

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  AppLocalizations.of(context)!.profileUpdatedSuccessfully),
              backgroundColor: Colors.green,
            ),
          );
          setState(() {
            _isEditing = false;
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(authProvider.errorMessage ??
                  AppLocalizations.of(context)!.failedToUpdateProfile),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;
    final isLoading = authProvider.status == AuthStatus.loading;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    if (user == null) {
      return Center(
        child: Text(l10n.userNotFound),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profile),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                setState(() {
                  _isEditing = true;
                });
              },
            )
          else
            IconButton(
              icon: const Icon(Icons.cancel),
              onPressed: () {
                setState(() {
                  _isEditing = false;
                  _initializeControllers();
                });
              },
            ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: _isEditing
                ? _buildEditForm(theme)
                : _buildProfileView(user, theme),
          ),
          if (isLoading)
            Container(
              color: Colors.black.withAlpha(77), // 0.3 * 255 = 77
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProfileView(User user, ThemeData theme) {
    // Obtenir les traductions
    final l10n = AppLocalizations.of(context)!;

    // Afficher les informations de l'utilisateur pour le débogage
    if (kDebugMode) {
      print('BUILDING PROFILE VIEW FOR USER: ${user.toJson()}');
    }

    // Extraire les valeurs avec des valeurs par défaut pour éviter les erreurs
    final userName = user.userName.isNotEmpty ? user.userName : l10n.user;
    final email = user.email.isNotEmpty ? user.email : l10n.noData;
    final locationName =
        user.locationName.isNotEmpty ? user.locationName : l10n.noData;

    // Obtenir l'initiale du nom d'utilisateur de manière sécurisée
    final initial = userName.isNotEmpty ? userName[0].toUpperCase() : 'U';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Profile header
        Center(
          child: Column(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: theme.colorScheme.primary,
                child: Text(
                  initial,
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                userName,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                email,
                style: theme.textTheme.bodyLarge,
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),

        // Personal Information
        _buildSectionTitle(l10n.personalInformation, theme),
        const SizedBox(height: 8),
        _buildInfoItem(l10n.userName, userName, Icons.person, theme),
        _buildInfoItem(l10n.email, email, Icons.email, theme),
        if (user.dateOfBirth != null)
          _buildInfoItem(
            l10n.dateOfBirth,
            DateFormat('MMM dd, yyyy').format(user.dateOfBirth!),
            Icons.calendar_today,
            theme,
          ),
        if (user.asthmaSeverity != null && user.asthmaSeverity!.isNotEmpty)
          _buildInfoItem(
            l10n.asthmaSeverity,
            user.asthmaSeverity!.capitalize(),
            Icons.medical_information,
            theme,
          ),
        const SizedBox(height: 24),

       _buildSectionTitle(l10n.emergencyContact, theme),
const SizedBox(height: 8),

Consumer<EmergencyProvider>(
  builder: (context, emergencyProvider, child) {
    final contact = emergencyProvider.contact;

    if (contact == null) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.emergency, color: Colors.red),
          title: Row(
            children: [
              Text(l10n.noEmergencyContact),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration( 
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  l10n.urgent,       
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          subtitle: Text(
            l10n.addEmergencyContact,
          ),
          trailing: const Icon(Icons.add_circle_outline, color: Colors.red),
          onTap: () => Navigator.pushNamed(context, '/emergency-contact'),
        ),
      );
    }

    // When contact exists
    return Card(
      child: ListTile(
        leading: const Icon(Icons.emergency, color: Colors.red),
        title: Text(contact.name),
        subtitle: Text(contact.phoneNumber),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: () => Navigator.pushNamed(context, '/emergency-contact'),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(l10n.confirmDelete),
                    content: Text(l10n.confirmDeleteContact),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(l10n.cancel),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  await emergencyProvider.deleteContact();
                }
              },
            ),
          ],
        ),
      ),
    );
  },
),
const SizedBox(height: 24),

        // Location Information
        _buildSectionTitle(l10n.locationInformation, theme),
        const SizedBox(height: 8),
        _buildInfoItem(l10n.locationName, locationName, Icons.place, theme),
        const SizedBox(height: 32),

        // Asthma Management
        _buildSectionTitle(l10n.medicalRecord, theme), // using medicalRecord string or similar
        const SizedBox(height: 16),
        CustomButton(
          text: l10n.medicalRecord,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const MedicalRecordScreen()),
            );
          },
          type: ButtonType.outline,
          icon: Icons.assignment_outlined,
        ),
        const SizedBox(height: 16),
        CustomButton(
          text: l10n.myTriggers,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const TriggerListScreen()),
            );
          },
          type: ButtonType.outline,
          icon: Icons.warning_amber_outlined,
        ),
        const SizedBox(height: 32),

        // Account Actions
        _buildSectionTitle(l10n.accountActions, theme),
        const SizedBox(height: 16),
        CustomButton(
          text: l10n.logout,
          onPressed: () async {
            await Provider.of<AuthProvider>(context, listen: false).logout();
          },
          type: ButtonType.outline,
          icon: Icons.logout,
        ),
      ],
    );
  }

  Widget _buildEditForm(ThemeData theme) {
    final l10n = AppLocalizations.of(context)!;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.editProfile,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),

          // Personal Information
          _buildSectionTitle(l10n.personalInformation, theme),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _userNameController,
            label: l10n.userName,
            hint: l10n.enterYourUsername,
            validator: Validators.validateName,
            prefix: const Icon(Icons.person_outline),
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _emailController,
            label: l10n.email,
            hint: l10n.enterYourEmail,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.validateEmail,
            prefix: const Icon(Icons.email_outlined),
          ),
          const SizedBox(height: 16),

          // Asthma severity dropdown
          DropdownButtonFormField<String>(
            initialValue: _selectedAsthmaSeverity,
            decoration: InputDecoration(
              labelText: l10n.asthmaSeverity,
              prefixIcon: const Icon(Icons.medical_information_outlined),
            ),
            items: AppConstants.asthmaSeverityOptions.map((severity) {
              return DropdownMenuItem<String>(
                value: severity,
                child: Text(severity.capitalize()),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedAsthmaSeverity = value;
              });
            },
          ),
          const SizedBox(height: 16),

          // Date of birth field
          InkWell(
            onTap: () => _selectDate(context),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: l10n.dateOfBirth,
                prefixIcon: const Icon(Icons.calendar_today_outlined),
              ),
              child: Text(
                _selectedDateOfBirth != null
                    ? DateFormat('MMM dd, yyyy').format(_selectedDateOfBirth!)
                    : l10n.selectDate,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Location Information
          _buildSectionTitle(l10n.locationInformation, theme),
          const SizedBox(height: 16),

          // Location display
          InputDecorator(
            decoration: InputDecoration(
              labelText: l10n.locationName,
              prefixIcon: const Icon(Icons.place_outlined),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _locationNameController.text.isNotEmpty
                        ? _locationNameController.text
                        : l10n.noData,
                    style: theme.textTheme.bodyMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.map),
                  label: Text(l10n
                      .selectDate), // Utiliser une chaîne existante comme solution de contournement
                  onPressed: () => _openLocationSelection(context),
                ),
              ],
            ),
          ),

          // Show coordinates if available
          if (_latitude != null && _longitude != null)
            Padding(
              padding: const EdgeInsets.only(top: 8.0, left: 12.0),
              child: Text(
                'Lat: ${_latitude!.toStringAsFixed(6)}, Lng: ${_longitude!.toStringAsFixed(6)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface
                      .withAlpha(153), // 0.6 * 255 = 153
                ),
              ),
            ),
          const SizedBox(height: 32),

          // Save button
          CustomButton(
            text: l10n.saveChanges,
            onPressed: _updateProfile,
            isLoading:
                Provider.of<AuthProvider>(context).status == AuthStatus.loading,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const Divider(),
      ],
    );
  }

  

  Widget _buildInfoItem(
      String label, String value, IconData icon, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface
                        .withAlpha(153), // 0.6 * 255 = 153
                  ),
                ),
                Text(
                  value,
                  style: theme.textTheme.bodyLarge,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
