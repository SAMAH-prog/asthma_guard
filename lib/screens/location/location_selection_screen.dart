import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:asthmaguard2/widgets/common/custom_button.dart';

class LocationData {
  final double latitude;
  final double longitude;
  final String locationName;
  final bool updateProfile; // Indique si nous voulons mettre à jour le profil directement

  LocationData({
    required this.latitude,
    required this.longitude,
    required this.locationName,
    this.updateProfile = false, // Par défaut, ne pas mettre à jour directement
  });
}

class LocationSelectionScreen extends StatefulWidget {
  final double? initialLatitude;
  final double? initialLongitude;
  final String? initialLocationName;
  final bool allowDirectUpdate; // Nouvelle option pour permettre la mise à jour directe

  const LocationSelectionScreen({
    super.key,
    this.initialLatitude,
    this.initialLongitude,
    this.initialLocationName,
    this.allowDirectUpdate = true, // Activé par défaut
  });

  @override
  State<LocationSelectionScreen> createState() => _LocationSelectionScreenState();
}

class _LocationSelectionScreenState extends State<LocationSelectionScreen> {
  late MapController _mapController;
  bool _isLocationLoading = false;

  double? _currentLatitude;
  double? _currentLongitude;
  String? _locationName;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();

    // Initialize with provided values or get current location
    if (widget.initialLatitude != null && widget.initialLongitude != null) {
      _currentLatitude = widget.initialLatitude;
      _currentLongitude = widget.initialLongitude;
      _locationName = widget.initialLocationName;

      // Delay to ensure the map is loaded before moving
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted && _currentLatitude != null && _currentLongitude != null) {
          _mapController.move(
            LatLng(_currentLatitude!, _currentLongitude!),
            15.0,
          );
        }
      });
    } else {
      // Get current location automatically
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          _getCurrentLocation();
        }
      });
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLocationLoading = true;
    });

    try {
      // Check location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        // Request permission
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Location permissions are denied. Please allow to continue.'),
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
            content: Text('Location permissions are permanently denied. Please enable in device settings.'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 5),
          ),
        );
        return;
      }

      // Get current position with longer timeout
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
        timeLimit: const Duration(seconds: 30),
      );

      // Update current location
      setState(() {
        _currentLatitude = position.latitude;
        _currentLongitude = position.longitude;
      });

      // Get address from coordinates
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
          ].where((element) => element != null && element.isNotEmpty).join(', ');

          setState(() {
            _locationName = locationName;
          });
        }
      } catch (geocodingError) {
        // If geocoding fails, just use coordinates
        setState(() {
          _locationName = 'Lat: ${position.latitude.toStringAsFixed(6)}, Lng: ${position.longitude.toStringAsFixed(6)}';
        });
      }

      // Center map on current location
      _mapController.move(
        LatLng(_currentLatitude!, _currentLongitude!),
        15.0, // Zoom level
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Location detected successfully: ${_locationName ?? ""}'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error detecting location: $e'),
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

  void _saveLocation({bool updateProfile = false}) {
    if (_currentLatitude == null || _currentLongitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No location detected yet'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Create location data
    final locationData = LocationData(
      latitude: _currentLatitude!,
      longitude: _currentLongitude!,
      locationName: _locationName ?? 'Unknown location',
      updateProfile: updateProfile, // Indiquer si nous voulons mettre à jour le profil directement
    );

    // Return the selected location data to the previous screen
    Navigator.pop(context, locationData);
  }

  // Méthode pour sauvegarder et mettre à jour directement le profil
  void _saveAndUpdateProfile() {
    _saveLocation(updateProfile: true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Location'),
        actions: [
          // Bouton pour sauvegarder et revenir
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveLocation,
            tooltip: 'Save Location',
          ),
          // Bouton pour sauvegarder et mettre à jour directement
          if (widget.allowDirectUpdate)
            IconButton(
              icon: const Icon(Icons.check_circle),
              onPressed: _saveAndUpdateProfile,
              tooltip: 'Save and Update Profile',
            ),
        ],
      ),
      body: LoadingOverlay(
        isLoading: _isLocationLoading,
        child: Column(
          children: [
            // Get current location button
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: CustomButton(
                text: 'Detect My Location',
                onPressed: _getCurrentLocation,
                isLoading: _isLocationLoading,
                icon: Icons.my_location,
              ),
            ),

            // Map container
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16.0),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: _currentLatitude != null && _currentLongitude != null
                    ? Stack(
                        children: [
                          FlutterMap(
                            mapController: _mapController,
                            options: MapOptions(
                              initialCenter: LatLng(_currentLatitude!, _currentLongitude!),
                              initialZoom: 15.0,
                              onTap: (tapPosition, latLng) {
                                setState(() {
                                  _currentLatitude = latLng.latitude;
                                  _currentLongitude = latLng.longitude;
                                });

                                // Update location name from tapped coordinates
                                placemarkFromCoordinates(latLng.latitude, latLng.longitude)
                                  .then((placemarks) {
                                    if (placemarks.isNotEmpty && mounted) {
                                      final place = placemarks.first;
                                      final locationName = [
                                        place.locality,
                                        place.administrativeArea,
                                        place.country,
                                      ].where((element) => element != null && element.isNotEmpty).join(', ');

                                      setState(() {
                                        _locationName = locationName;
                                      });
                                    }
                                  })
                                  .catchError((e) {
                                    // If geocoding fails, just use coordinates
                                    if (mounted) {
                                      setState(() {
                                        _locationName = 'Lat: ${latLng.latitude.toStringAsFixed(6)}, Lng: ${latLng.longitude.toStringAsFixed(6)}';
                                      });
                                    }
                                  });
                              },
                            ),
                            children: [
                              TileLayer(
                                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName: 'com.asthma_guard.app',
                              ),
                              MarkerLayer(
                                markers: [
                                  Marker(
                                    width: 40.0,
                                    height: 40.0,
                                    point: LatLng(_currentLatitude!, _currentLongitude!),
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
                                color: Colors.white.withAlpha(204), // 0.8 * 255 = 204
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Detected Location:',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _locationName ?? 'Unknown location',
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Lat: ${_currentLatitude!.toStringAsFixed(6)}, Lng: ${_currentLongitude!.toStringAsFixed(6)}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                    : Center(
                        child: const Text(
                          'No location detected. Tap "Detect My Location" to locate your device.'),
                      ),
                ),
              ),
            ),

            // Buttons at the bottom
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  CustomButton(
                    text: 'Save Location Only',
                    onPressed: _saveLocation,
                    icon: Icons.save,
                  ),
                  if (widget.allowDirectUpdate) ...[
                    const SizedBox(height: 8),
                    CustomButton(
                      text: 'Save and Update Profile Directly',
                      onPressed: _saveAndUpdateProfile,
                      icon: Icons.check_circle,
                      type: ButtonType.primary,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'This will save the location and update your profile immediately',
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Helper widget to show loading overlay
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
            color: Colors.black.withAlpha(77), // 0.3 * 255 = 77
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          ),
      ],
    );
  }
}
