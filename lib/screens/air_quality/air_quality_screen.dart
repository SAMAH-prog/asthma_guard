import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:asthmaguard2/models/air_quality.dart';
import 'package:asthmaguard2/providers/air_quality_provider.dart';
import 'package:asthmaguard2/providers/auth_provider.dart';
import 'package:asthmaguard2/widgets/common/loading_indicator.dart';
import 'package:intl/intl.dart';
import 'package:asthmaguard2/generated/l10n/app_localizations.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class AirQualityScreen extends StatefulWidget {
  const AirQualityScreen({super.key});

  @override
  State<AirQualityScreen> createState() => _AirQualityScreenState();
}

class _AirQualityScreenState extends State<AirQualityScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadAirQuality();
  }

  Future<void> _loadAirQuality() async {
    final airQualityProvider =
        Provider.of<AirQualityProvider>(context, listen: false);
    airQualityProvider.setSelectedDate(_selectedDate);
    await airQualityProvider.fetchAirQualitiesByDay(_selectedDate);
  }

  Future<void> _selectDate(BuildContext context) async {
    // Get provider before async gap
    final airQualityProvider =
        Provider.of<AirQualityProvider>(context, listen: false);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null && picked != _selectedDate && mounted) {
      setState(() {
        _selectedDate = picked;
      });

      airQualityProvider.setSelectedDate(_selectedDate);
      await airQualityProvider.fetchAirQualitiesByDay(_selectedDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    final airQualityProvider = Provider.of<AirQualityProvider>(context);
    final user = Provider.of<AuthProvider>(context).user;
    final airQualities = airQualityProvider.airQualities;
    final isLoading = airQualityProvider.status == AirQualityStatus.loading;
    final hasError = airQualityProvider.status == AirQualityStatus.error;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)?.airQuality ?? 'Air Quality'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearchDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () => _selectDate(context),
          ),
        ],
      ),
      // Utiliser un padding horizontal pour éviter le débordement
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: Column(
          children: [
            // Date selector
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
              color: theme.colorScheme.surface,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, size: 18),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      setState(() {
                        _selectedDate =
                            _selectedDate.subtract(const Duration(days: 1));
                      });
                      _loadAirQuality();
                    },
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _selectDate(context),
                      child: Text(
                        _isToday(_selectedDate)
                            ? AppLocalizations.of(context)?.today ?? 'Today'
                            : _isYesterday(_selectedDate)
                                ? AppLocalizations.of(context)?.yesterday ??
                                    'Yesterday'
                                : DateFormat('EEE, MMM d')
                                    .format(_selectedDate),
                        style: theme.textTheme.titleMedium,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios, size: 18),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: _selectedDate.isBefore(
                            DateTime.now().subtract(const Duration(days: 1)))
                        ? () {
                            setState(() {
                              _selectedDate =
                                  _selectedDate.add(const Duration(days: 1));
                            });
                            _loadAirQuality();
                          }
                        : null,
                  ),
                ],
              ),
            ),

            // Air quality data
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadAirQuality,
                child: isLoading
                    ? LoadingIndicator(
                        message: AppLocalizations.of(context)
                                ?.loadingAirQualityData ??
                            'Loading air quality data...')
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
                                      'An error occurred',
                                  style: theme.textTheme.titleLarge,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  airQualityProvider.errorMessage ??
                                      'Unknown error',
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: _loadAirQuality,
                                  child: Text(
                                      AppLocalizations.of(context)?.tryAgain ??
                                          'Try Again'),
                                ),
                              ],
                            ),
                          )
                        : airQualities.isEmpty
                            ? _buildEmptyState(theme)
                            : _buildAirQualityList(airQualities, theme),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _isToday(_selectedDate)
              ? _loadCurrentLocationAirQuality()
              : _calculateRiskScore(user);
        },
        tooltip: 'Refresh Air Quality Data',
        child: const Icon(Icons.refresh),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.air_outlined,
            size: 80,
            color: theme.colorScheme.primary
                .withAlpha(128), // 0.5 * 255 = 127.5 ≈ 128
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)?.noAirQualityData ??
                'Aucune donnée de qualité d\'air disponible',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            _isToday(_selectedDate)
                ? AppLocalizations.of(context)?.tapThePlusButton ??
                    'Appuyez sur le bouton de rafraîchissement pour obtenir les dernières données'
                : AppLocalizations.of(context)?.noData ??
                    'Aucune donnée n\'a été enregistrée ce jour-là',
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAirQualityList(List<AirQuality> airQualities, ThemeData theme) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(
          horizontal: 8, vertical: 16), // Réduire le padding horizontal
      itemCount: airQualities.length,
      itemBuilder: (context, index) {
        final airQuality = airQualities[index];
        return Card(
          margin: const EdgeInsets.only(
              bottom: 16,
              left: 4,
              right: 4), // Ajouter des marges horizontales plus petites
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0), // Réduire le padding
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment
                      .start, // Aligner en haut pour éviter les débordements
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6), // Réduire le padding
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary
                            .withAlpha(25), // 0.1 * 255 = 25
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.air,
                        color: theme.colorScheme.primary,
                        size: 24, // Réduire la taille
                      ),
                    ),
                    const SizedBox(width: 8), // Réduire l'espacement
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            airQuality.locationName ?? 'Unknown Location',
                            style: theme.textTheme
                                .titleMedium, // Réduire la taille du texte
                            maxLines: 1, // Limiter à une ligne
                            overflow: TextOverflow
                                .ellipsis, // Ajouter des points de suspension
                          ),
                          Text(
                            '${AppLocalizations.of(context)?.source ?? 'Source'}: ${airQuality.source} • ${DateFormat('h:mm a').format(airQuality.date)}',
                            style: theme.textTheme
                                .bodySmall, // Réduire la taille du texte
                            maxLines: 1, // Limiter à une ligne
                            overflow: TextOverflow
                                .ellipsis, // Ajouter des points de suspension
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4), // Ajouter un petit espacement
                    if (airQuality.riskScore != null)
                      _buildRiskScoreBadge(airQuality.riskScore!),
                  ],
                ),
                const Divider(),
                if (airQuality.parameters != null) ...[
                  Text(
                    AppLocalizations.of(context)?.airQualityParameters ??
                        'Paramètres de qualité d\'air',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildParameterGrid(airQuality.parameters!, theme),
                ],
                if (airQuality.predictionNotes != null &&
                    airQuality.predictionNotes!.isNotEmpty) ...[
                  const Divider(),
                  Text(
                    AppLocalizations.of(context)?.predictionNotes ??
                        'Notes de prédiction:',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    airQuality.predictionNotes!,
                    style:
                        theme.textTheme.bodySmall, // Réduire la taille du texte
                    maxLines: 3, // Limiter à trois lignes
                    overflow: TextOverflow
                        .ellipsis, // Ajouter des points de suspension
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRiskScoreBadge(double riskScore) {
    String riskLevel;
    Color badgeColor;

    if (riskScore < 25) {
      riskLevel = 'Low';
      badgeColor = Colors.green;
    } else if (riskScore < 50) {
      riskLevel = 'Moderate';
      badgeColor = Colors.orange;
    } else if (riskScore < 75) {
      riskLevel = 'High';
      badgeColor = Colors.red;
    } else {
      riskLevel = 'Severe';
      badgeColor = Colors.purple;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Minimiser la hauteur
        children: [
          Text(
            riskScore.toStringAsFixed(0),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          Text(
            riskLevel,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParameterGrid(parameter, ThemeData theme) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 3.0, // Augmenté pour donner plus d'espace horizontal
      crossAxisSpacing: 8, // Ajouter un espacement horizontal
      mainAxisSpacing: 8, // Ajouter un espacement vertical
      padding: EdgeInsets.zero, // Supprimer le padding par défaut
      children: [
        if (parameter.pm25 != null)
          _buildParameterTile('PM2.5', parameter.pm25, 'µg/m³', theme),
        if (parameter.pm10 != null)
          _buildParameterTile('PM10', parameter.pm10, 'µg/m³', theme),
        if (parameter.o3 != null)
          _buildParameterTile('O₃', parameter.o3, 'ppm', theme),
        if (parameter.no2 != null)
          _buildParameterTile('NO₂', parameter.no2, 'ppm', theme),
        if (parameter.so2 != null)
          _buildParameterTile('SO₂', parameter.so2, 'ppm', theme),
        if (parameter.co != null)
          _buildParameterTile('CO', parameter.co, 'ppm', theme),
        if (parameter.bc != null)
          _buildParameterTile('BC', parameter.bc, 'µg/m³', theme),
        if (parameter.nh3 != null)
          _buildParameterTile('NH₃', parameter.nh3, 'ppm', theme),
        if (parameter.temperature != null)
          _buildParameterTile('Temp', parameter.temperature, '°C', theme),
        if (parameter.humidity != null)
          _buildParameterTile('Humidity', parameter.humidity, '%', theme),
      ],
    );
  }

  Widget _buildParameterTile(
      String name, double value, String unit, ThemeData theme) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero, // Supprimer les marges par défaut
      color: theme.colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: 8.0, vertical: 4.0), // Réduire le padding vertical
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // Minimiser la hauteur
          children: [
            Text(
              name,
              style: theme.textTheme.bodySmall,
              overflow: TextOverflow
                  .ellipsis, // Ajouter des points de suspension si le texte est trop long
            ),
            const SizedBox(height: 2), // Réduire l'espace entre les textes
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                '${value.toStringAsFixed(1)} $unit',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _calculateRiskScore(user) async {
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User not found'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Get the latest user data to ensure we have the most up-to-date location
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final currentUser = authProvider.user;

    // Use the most current user data
    final userData = currentUser ?? user;

    final airQualityProvider =
        Provider.of<AirQualityProvider>(context, listen: false);

    // Prepare air quality data with the structure expected by the API
    final airQualityData = {
      'latitude': userData.latitude,
      'longitude': userData.longitude,
      'location_name': userData.locationName,
      'source': 'app_refresh',
      'prediction_notes':
          AppLocalizations.of(context)?.generatedFromMobileApp ??
              'Generated from mobile app',
      'parameters': {
        'pm25': {'value': 10.5, 'unit': 'µg/m³'},
        'pm10': {'value': 25.3, 'unit': 'µg/m³'},
        'o3': {'value': 0.035, 'unit': 'ppm'},
        'no2': {'value': 0.021, 'unit': 'ppm'},
        'so2': {'value': 0.005, 'unit': 'ppm'},
        'co': {'value': 0.8, 'unit': 'ppm'},
        'temperature': {'value': 22.5, 'unit': '°C'},
        'humidity': {'value': 65, 'unit': '%'},
      },
    };

    final success = await airQualityProvider.calculateRiskScore(
      date: _selectedDate,
      airQualityData: airQualityData,
    );

    if (mounted) {
      if (success) {
        setState(() {
          // Refresh the interface
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Air quality data refreshed successfully'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(airQualityProvider.errorMessage ??
                'Failed to refresh air quality data'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadCurrentLocationAirQuality() async {
    final airQualityProvider =
        Provider.of<AirQualityProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    try {
      // First try to use the user's stored location
      if (authProvider.user != null) {
        // Fetch air quality using the user's location from storage
        await airQualityProvider.fetchAirQualityFromUserLocation(authProvider);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  'Air quality data loaded for ${authProvider.user!.locationName}'),
              backgroundColor: Colors.green,
            ),
          );
        }

        return;
      }

      // If no user is available, get current location
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Get location name from coordinates
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      String locationName = 'Unknown location';
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        locationName = place.locality ??
            place.subLocality ??
            place.administrativeArea ??
            'Unknown location';
      }

      // Update user profile with new location
      if (authProvider.user != null) {
        await authProvider.updateProfile(
          latitude: position.latitude,
          longitude: position.longitude,
          locationName: locationName,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Location updated to $locationName'),
              backgroundColor: Colors.green,
            ),
          );
        }

        // Now fetch air quality using the updated user location
        await airQualityProvider.fetchAirQualityFromUserLocation(authProvider);
      } else {
        // If no user, use the location directly
        await airQualityProvider.fetchAirQualityByLocation(
          position.latitude,
          position.longitude,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('Air quality data loaded successfully for $locationName'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load air quality data: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showSearchDialog(BuildContext context) async {
    final TextEditingController searchController = TextEditingController();
    final airQualityProvider =
        Provider.of<AirQualityProvider>(context, listen: false);
    List<Map<String, dynamic>> searchResults = [];
    bool isSearching = false;

    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(AppLocalizations.of(context)?.searchLocation ??
                  'Search Location'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      hintText:
                          AppLocalizations.of(context)?.enterCityOrLocation ??
                              'Enter city or location name',
                      prefixIcon: const Icon(Icons.search),
                    ),
                    onSubmitted: (value) async {
                      if (value.isNotEmpty) {
                        setState(() {
                          isSearching = true;
                          searchResults = [];
                        });

                        try {
                          final results = await airQualityProvider
                              .searchLocationsByName(value);
                          setState(() {
                            searchResults = results;
                            isSearching = false;
                          });
                        } catch (e) {
                          setState(() {
                            isSearching = false;
                          });
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error searching: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  if (isSearching)
                    const CircularProgressIndicator()
                  else if (searchResults.isNotEmpty)
                    SizedBox(
                      height: 200,
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: searchResults.length,
                        itemBuilder: (context, index) {
                          final location = searchResults[index];
                          return ListTile(
                            title: Text(location['name'] ?? 'Unknown'),
                            subtitle: Text(
                              '${location['country']?['name'] ?? 'Unknown'} • ${location['coordinates']?['latitude']?.toStringAsFixed(4)}, ${location['coordinates']?['longitude']?.toStringAsFixed(4)}',
                            ),
                            onTap: () async {
                              Navigator.of(context).pop();

                              // Fetch air quality for the selected location
                              if (location['coordinates'] != null) {
                                final lat = location['coordinates']['latitude'];
                                final lng =
                                    location['coordinates']['longitude'];
                                final locationName =
                                    location['name'] ?? 'Selected location';

                                if (lat != null && lng != null) {
                                  // Get the AuthProvider before the async gap
                                  final authProvider =
                                      Provider.of<AuthProvider>(context,
                                          listen: false);

                                  // Update user profile with new location
                                  if (authProvider.user != null) {
                                    await authProvider.updateProfile(
                                      latitude: lat,
                                      longitude: lng,
                                      locationName: locationName,
                                    );

                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                              'Location updated to $locationName'),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                    }
                                  }

                                  await airQualityProvider
                                      .fetchAirQualityByLocation(lat, lng);

                                  // Refresh the air quality list
                                  await _loadAirQuality();
                                }
                              }
                            },
                          );
                        },
                      ),
                    )
                  else if (searchController.text.isNotEmpty)
                    Text(AppLocalizations.of(context)?.noResultsFound ??
                        'No results found'),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text(AppLocalizations.of(context)?.cancel ?? 'Cancel'),
                ),
                TextButton(
                  onPressed: () async {
                    Navigator.of(context).pop();

                    // Get the providers before the async gap
                    final authProvider =
                        Provider.of<AuthProvider>(context, listen: false);

                    // Get current location
                    try {
                      final position = await Geolocator.getCurrentPosition(
                        desiredAccuracy: LocationAccuracy.high,
                      );

                      // Get location name from coordinates
                      List<Placemark> placemarks =
                          await placemarkFromCoordinates(
                        position.latitude,
                        position.longitude,
                      );

                      String locationName = 'Current location';
                      if (placemarks.isNotEmpty) {
                        final place = placemarks.first;
                        locationName = place.locality ??
                            place.subLocality ??
                            place.administrativeArea ??
                            'Current location';
                      }

                      // Update user profile with new location
                      if (authProvider.user != null) {
                        await authProvider.updateProfile(
                          latitude: position.latitude,
                          longitude: position.longitude,
                          locationName: locationName,
                        );

                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content:
                                  Text('Location updated to $locationName'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      }

                      await airQualityProvider.fetchAirQualityByLocation(
                        position.latitude,
                        position.longitude,
                      );

                      // Refresh the air quality list
                      await _loadAirQuality();
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Error getting location: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  },
                  child: Text(
                      AppLocalizations.of(context)?.useCurrentLocation ??
                          'Use Current Location'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  bool _isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day;
  }
}
