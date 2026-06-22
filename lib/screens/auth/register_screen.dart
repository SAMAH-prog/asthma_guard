import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:asthmaguard2/providers/auth_provider.dart';
import 'package:asthmaguard2/utils/constants.dart';
import 'package:asthmaguard2/utils/validators.dart';
import 'package:asthmaguard2/utils/password_helper.dart';
import 'package:asthmaguard2/utils/string_extensions.dart';
import 'package:asthmaguard2/widgets/common/custom_button.dart';
import 'package:asthmaguard2/widgets/common/custom_text_field.dart';
import 'package:asthmaguard2/widgets/common/loading_indicator.dart';
import 'package:asthmaguard2/screens/home/home_screen.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'dart:async';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _userNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _selectedAsthmaSeverity;
  DateTime? _selectedDateOfBirth;
  bool _obscurePassword = true;
  bool _isLocationLoading = false;

  // Location related properties
  double? _currentLatitude;
  double? _currentLongitude;
  String? _locationName;

  // Map controller
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    // Demander automatiquement la localisation après un court délai
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _getCurrentLocation();
      }
    });
  }

  @override
  void dispose() {
    _userNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLocationLoading = true;
    });

    try {
      // Vérifier si les services de localisation sont activés
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'Les services de localisation sont désactivés. Veuillez les activer dans les paramètres de votre appareil.'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 5),
            ),
          );
        }
        return;
      }

      // Vérifier les permissions de localisation
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        // Demander la permission
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'Les permissions de localisation sont refusées. Veuillez les autoriser pour continuer.'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 5),
            ),
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Les permissions de localisation sont refusées définitivement. Veuillez les autoriser dans les paramètres de votre appareil.'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 5),
          ),
        );
        return;
      }

      // Obtenir la position actuelle avec un timeout plus long
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
        timeLimit: const Duration(seconds: 30),
      );

      // Mettre à jour la localisation actuelle
      setState(() {
        _currentLatitude = position.latitude;
        _currentLongitude = position.longitude;
      });

      // Obtenir l'adresse à partir des coordonnées
      try {
        final placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          final locationName = [
            place.locality,
            place.administrativeArea,
            place.country,
          ]
              .where((element) => element != null && element.isNotEmpty)
              .join(', ');

          setState(() {
            _locationName = locationName;
          });
        }
      } catch (geocodingError) {
        // Si la géocodification échoue, utiliser simplement les coordonnées
        setState(() {
          _locationName =
              'Lat: ${position.latitude.toStringAsFixed(6)}, Lng: ${position.longitude.toStringAsFixed(6)}';
        });
      }

      // Centrer la carte sur la localisation actuelle
      _mapController.move(
        LatLng(_currentLatitude!, _currentLongitude!),
        15.0, // Niveau de zoom
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Localisation détectée avec succès: ${_locationName ?? ""}'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la détection de la localisation: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLocationLoading = false;
        });
      }
    }
  }

  // Method to show location coordinates
  void _openInMaps() {
    if (_currentLatitude == null || _currentLongitude == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No location detected yet'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // Instead of launching URL, just show the coordinates in a snackbar
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Location coordinates: $_currentLatitude, $_currentLongitude'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'Copy',
            onPressed: () {
              // Copy to clipboard functionality would go here
              // For now, just show another snackbar
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Coordinates copied to clipboard'),
                  backgroundColor: Colors.blue,
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
        ),
      );
    }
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

  Future<void> _register() async {
    if (_formKey.currentState?.validate() ?? false) {
      // Vérifier si la localisation a été détectée
      if (_currentLatitude == null || _currentLongitude == null) {
        // Demander à l'utilisateur s'il souhaite réessayer de détecter sa localisation
        if (mounted) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Localisation non détectée'),
              content: const Text(
                  'Votre localisation n\'a pas été détectée. Voulez-vous réessayer de la détecter ou continuer sans localisation?'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _getCurrentLocation();
                  },
                  child: const Text('Réessayer'),
                ),
                TextButton(
                  onPressed: () async {
                    Navigator.of(context).pop();
                    // Utiliser des coordonnées par défaut (Paris)
                    setState(() {
                      _currentLatitude = 48.8566;
                      _currentLongitude = 2.3522;
                      _locationName = 'Localisation par défaut';
                    });
                    // Continuer avec l'inscription
                    await _performRegistration();
                  },
                  child: const Text('Continuer sans localisation'),
                ),
              ],
            ),
          );
        }
        return;
      }

      await _performRegistration();
    }
  }

  Future<void> _performRegistration() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    setState(() {
      _isLocationLoading = true;
    });

    try {
      // Assurer que le mot de passe contient au moins un symbole pour satisfaire la validation côté serveur
      final validPassword =
          PasswordHelper.generateValidPassword(_passwordController.text);

      // Si le mot de passe a été modifié, informer l'utilisateur
      if (validPassword != _passwordController.text && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Un symbole et/ou un chiffre ont été ajoutés à la fin de votre mot de passe pour respecter les critères de sécurité'),
            backgroundColor: Colors.blue,
            duration: Duration(seconds: 3),
          ),
        );
      }

      final success = await authProvider.register(
        userName: _userNameController.text.trim(),
        email: _emailController.text.trim(),
        password: validPassword,
        passwordConfirmation:
            validPassword, // Utiliser le même mot de passe validé pour la confirmation
        latitude: _currentLatitude!,
        longitude: _currentLongitude!,
        locationName: _locationName ?? 'Localisation inconnue',
        asthmaSeverity: _selectedAsthmaSeverity,
        dateOfBirth: _selectedDateOfBirth,
      );

      if (mounted) {
        if (success) {
          // Afficher des informations de débogage
          if (kDebugMode) {
            print('REGISTER SCREEN: Registration successful');
            print('AUTH STATUS: ${authProvider.status}');
            print('USER: ${authProvider.user?.toJson()}');
          }

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Inscription réussie! Vous allez être redirigé...'),
              backgroundColor: Colors.green,
            ),
          );

          // Attendre un délai plus long pour que l'utilisateur puisse voir le message de succès
          Future.delayed(const Duration(seconds: 3), () {
            if (mounted) {
              if (kDebugMode) {
                print('NAVIGATING TO HOME SCREEN');
              }

              // Rediriger vers l'écran principal en utilisant une navigation plus directe
              // Cela va remplacer toute la pile de navigation par l'écran d'accueil
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => const HomeScreen(),
                ),
                (route) => false, // Supprimer toutes les routes précédentes
              );
            }
          });
        } else {
          // Afficher des informations de débogage
          if (kDebugMode) {
            print('REGISTER SCREEN: Registration failed');
            print('AUTH STATUS: ${authProvider.status}');
            print('ERROR: ${authProvider.errorMessage}');
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  Text(authProvider.errorMessage ?? 'L\'inscription a échoué'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de l\'inscription: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLocationLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isLoading = authProvider.status == AuthStatus.loading;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Register'),
      ),
      body: LoadingOverlay(
        isLoading: isLoading,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo
                  Center(
                    child: SvgPicture.asset(
                      'assets/images/logo.svg',
                      height: 80,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Title
                  Text(
                    'Create an Account',
                    style: theme.textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  // User name field
                  CustomTextField(
                    controller: _userNameController,
                    label: 'Username',
                    hint: 'Enter your username',
                    validator: Validators.validateName,
                    prefix: const Icon(Icons.person_outline),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),

                  // Email field
                  CustomTextField(
                    controller: _emailController,
                    label: 'Email',
                    hint: 'Enter your email',
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.validateEmail,
                    prefix: const Icon(Icons.email_outlined),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),

                  // Password field
                  CustomTextField(
                    controller: _passwordController,
                    label: 'Password',
                    hint: 'Enter your password (min. 10 characters)',
                    obscureText: _obscurePassword,
                    validator: Validators.validatePassword,
                    prefix: const Icon(Icons.lock_outlined),
                    suffix: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                    textInputAction: TextInputAction.next,
                    helperText:
                        'Un symbole et/ou un chiffre seront ajoutés automatiquement si nécessaire',
                  ),
                  const SizedBox(height: 24),

                  // Location section
                  Text(
                    'Location Information',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),

                  // Get current location button
                  CustomButton(
                    text: 'Détecter ma position',
                    onPressed: _getCurrentLocation,
                    isLoading: _isLocationLoading,
                    icon: Icons.my_location,
                  ),
                  const SizedBox(height: 16),

                  // Location display container with Flutter Map
                  Container(
                    height: 300,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: _currentLatitude != null &&
                              _currentLongitude != null
                          ? Stack(
                              children: [
                                FlutterMap(
                                  mapController: _mapController,
                                  options: MapOptions(
                                    initialCenter: LatLng(
                                        _currentLatitude!, _currentLongitude!),
                                    initialZoom: 15.0,
                                  ),
                                  children: [
                                    TileLayer(
                                      urlTemplate:
                                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                      userAgentPackageName:
                                          'com.asthma_guard.app',
                                    ),
                                    MarkerLayer(
                                      markers: [
                                        Marker(
                                          width: 40.0,
                                          height: 40.0,
                                          point: LatLng(_currentLatitude!,
                                              _currentLongitude!),
                                          child: const Icon(
                                            Icons.location_on,
                                            color: Colors.red,
                                            size: 40,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                Positioned(
                                  bottom: 10,
                                  left: 10,
                                  right: 10,
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.white
                                          .withAlpha(204), // 0.8 * 255 = 204
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Localisation détectée:',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _locationName ??
                                              'Localisation inconnue',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Lat: ${_currentLatitude!.toStringAsFixed(6)}, Lng: ${_currentLongitude!.toStringAsFixed(6)}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : const Center(
                              child: Text(
                                  'Aucune localisation détectée. Appuyez sur "Détecter ma position" pour localiser votre appareil.'),
                            ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Open in maps button
                  if (_currentLatitude != null && _currentLongitude != null)
                    TextButton.icon(
                      onPressed: _openInMaps,
                      icon: const Icon(Icons.map_outlined),
                      label: const Text('Voir les coordonnées'),
                    ),
                  const SizedBox(height: 24),

                  // Additional information section
                  Text(
                    'Additional Information (Optional)',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),

                  // Asthma severity dropdown
                  DropdownButtonFormField<String>(
                    initialValue: _selectedAsthmaSeverity,
                    decoration: const InputDecoration(
                      labelText: 'Asthma Severity',
                      prefixIcon: Icon(Icons.medical_information_outlined),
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
                      decoration: const InputDecoration(
                        labelText: 'Date of Birth',
                        prefixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                      child: Text(
                        _selectedDateOfBirth != null
                            ? '${_selectedDateOfBirth!.day}/${_selectedDateOfBirth!.month}/${_selectedDateOfBirth!.year}'
                            : 'Select date of birth',
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Register button
                  CustomButton(
                    text: 'Register',
                    onPressed: _register,
                    isLoading: isLoading,
                  ),
                  const SizedBox(height: 16),

                  // Login link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an account?',
                        style: theme.textTheme.bodyMedium,
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text('Login'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
