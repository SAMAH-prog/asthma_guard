import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:asthmaguard2/models/emergency_contact.dart';
import 'package:asthmaguard2/providers/emergency_provider.dart';
import 'package:asthmaguard2/widgets/common/custom_text_field.dart';
import 'package:asthmaguard2/widgets/common/custom_button.dart';
import 'package:asthmaguard2/generated/l10n/app_localizations.dart';
import 'package:asthmaguard2/utils/validators.dart';

class EmergencyContactScreen extends StatefulWidget {
  const EmergencyContactScreen({super.key});

  @override
  State<EmergencyContactScreen> createState() => _EmergencyContactScreenState();
}

class _EmergencyContactScreenState extends State<EmergencyContactScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadContact();
  }

  Future<void> _loadContact() async {
    final provider = Provider.of<EmergencyProvider>(context, listen: false);
    await provider.loadContact();

    if (provider.contact != null && mounted) {
      _nameController.text = provider.contact!.name;
      _phoneController.text = provider.contact!.phoneNumber;
    }
  }

  Future<void> _saveContact() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = Provider.of<EmergencyProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context)!;

    setState(() => _isLoading = true);

    final contact = EmergencyContact(
      name: _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
    );

    final success = await provider.saveContact(contact);

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations.successfulSave),
          backgroundColor: Colors.green,
        ),
      );
      if (mounted) Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? localizations.unknownError),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _deleteContact() async {
    final localizations = AppLocalizations.of(context)!;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizations.confirmDelete),
        content: Text(localizations.confirmDeleteContact),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(localizations.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              localizations.delete,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _isLoading = true);

    final provider = Provider.of<EmergencyProvider>(context, listen: false);
    await provider.deleteContact();

    if (!mounted) return;

    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(localizations.successfulDelete),
        backgroundColor: Colors.green,
      ),
    );

    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final provider = Provider.of<EmergencyProvider>(context);
    final theme = Theme.of(context);
    final hasContact = provider.contact != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.emergencyContact),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Icon(
                        Icons.emergency,
                        size: 64,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        localizations.emergencyContactDescription,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              CustomTextField(
                label: localizations.contactName,
                hint: localizations.enterContactName,
                controller: _nameController,
                validator: Validators.validateName,
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                label: localizations.phoneNumber,
                hint: localizations.enterPhoneNumber,
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return localizations.phoneRequired;
                  }
                  final contact = EmergencyContact(name: '', phoneNumber: value);
                  if (!contact.isValid) {
                    return localizations.invalidPhone;
                  }
                  return null;
                },
              ),

              const SizedBox(height: 32),

              CustomButton(
                text: hasContact 
                    ? localizations.updateContact 
                    : localizations.saveContact,
                onPressed: _saveContact,
                isLoading: _isLoading,
                type: ButtonType.primary,
              ),

              if (hasContact) ...[
                const SizedBox(height: 12),
                CustomButton(
                  text: localizations.deleteContact,
                  onPressed: _deleteContact,
                  type: ButtonType.outline,
                  isDisabled: _isLoading,
                ),
              ],

              const SizedBox(height: 24),
              Text(
                localizations.emergencyNote,
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}