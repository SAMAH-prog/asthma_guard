import 'package:flutter/foundation.dart';
import 'package:asthmaguard2/api/auth_api.dart';
import 'package:asthmaguard2/models/user.dart';

enum AuthStatus {
  initial,
  authenticated,
  unauthenticated,
  loading,
  error,
}

class AuthProvider with ChangeNotifier {
  final AuthApi _authApi;

  AuthStatus _status = AuthStatus.initial;
  User? _user;
  String? _errorMessage;

  AuthProvider(this._authApi);

  AuthStatus get status => _status;
  User? get user => _user;
  String? get errorMessage => _errorMessage;

  /// Vérifie si l'utilisateur est authentifié
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  Future<void> checkAuthStatus() async {
    try {
      _status = AuthStatus.loading;
      notifyListeners();

      // Use AuthApi method to get the token
      final token = await _authApi.getToken();

      if (token != null) {
        await getUserProfile();
        _status = AuthStatus.authenticated;
      } else {
        _status = AuthStatus.unauthenticated;
      }
    } catch (e) {
      _status = AuthStatus.unauthenticated;
      _errorMessage = e.toString();
    } finally {
      notifyListeners();
    }
  }

  Future<bool> register({
    required String userName,
    required String email,
    required String password,
    required String passwordConfirmation,
    required double latitude,
    required double longitude,
    required String locationName,
    String? asthmaSeverity,
    DateTime? dateOfBirth,
  }) async {
    try {
      _status = AuthStatus.loading;
      _errorMessage = null;
      notifyListeners();

      // Afficher les données d'inscription pour le débogage
      if (kDebugMode) {
        print('REGISTER DATA: userName=$userName, email=$email, latitude=$latitude, longitude=$longitude');
      }

      final response = await _authApi.register(
        userName: userName,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
        latitude: latitude,
        longitude: longitude,
        locationName: locationName,
        asthmaSeverity: asthmaSeverity,
        dateOfBirth: dateOfBirth,
      );

      // Afficher la réponse complète pour le débogage
      if (kDebugMode) {
        print('REGISTER RESPONSE: $response');
      }

      if (response['user'] != null) {
        try {
          _user = User.fromJson(response['user']);
          _status = AuthStatus.authenticated;

          // Afficher des informations de débogage
          if (kDebugMode) {
            print('REGISTER SUCCESS: User authenticated');
            print('USER: ${_user?.toJson()}');
            print('AUTH STATUS: $_status');
          }

          // Le token est déjà sauvegardé dans la méthode register de AuthApi
          if (kDebugMode && response['token'] != null) {
            print('TOKEN RECEIVED: ${response['token']}');
          }

          notifyListeners();
          return true;
        } catch (parseError) {
          // Erreur lors de la conversion des données utilisateur
          _status = AuthStatus.error;
          _errorMessage = 'Error parsing user data: $parseError';

          if (kDebugMode) {
            print('USER PARSING ERROR: $parseError');
            print('USER JSON: ${response['user']}');
          }

          notifyListeners();
          return false;
        }
      } else {
        _status = AuthStatus.error;
        _errorMessage = 'Registration failed';

        // Afficher des informations de débogage
        if (kDebugMode) {
          print('REGISTER FAILED: No user data in response');
          print('RESPONSE: $response');
        }

        notifyListeners();
        return false;
      }
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString();

      if (kDebugMode) {
        print('REGISTER EXCEPTION: $e');
      }

      notifyListeners();
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      _status = AuthStatus.loading;
      _errorMessage = null;
      notifyListeners();

      final response = await _authApi.login(
        email: email,
        password: password,
      );

      if (response['user'] != null) {
        _user = User.fromJson(response['user']);
        _status = AuthStatus.authenticated;
        notifyListeners();
        return true;
      } else {
        await getUserProfile();
        _status = AuthStatus.authenticated;
        notifyListeners();
        return true;
      }
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      _status = AuthStatus.loading;
      notifyListeners();

      // Appeler la méthode de déconnexion de l'API
      await _authApi.logout();

      // Réinitialiser les données utilisateur et mettre à jour le statut
      _user = null;
      _status = AuthStatus.unauthenticated;
      _errorMessage = null;

      if (kDebugMode) {
        print('LOGOUT SUCCESS: User logged out successfully');
      }
    } catch (e) {
      // En cas d'erreur, mettre à jour le message d'erreur et le statut
      _errorMessage = e.toString();
      _status = AuthStatus.error;

      if (kDebugMode) {
        print('LOGOUT ERROR: $e');
      }

      // Même en cas d'erreur, considérer l'utilisateur comme déconnecté
      // car le token a été supprimé dans la méthode logout de AuthApi
      _user = null;
      _status = AuthStatus.unauthenticated;
    } finally {
      notifyListeners();
    }
  }

  Future<void> getUserProfile() async {
    try {
      if (kDebugMode) {
        print('GETTING USER PROFILE...');
      }

      final user = await _authApi.getProfile();
      _user = user;

      if (kDebugMode) {
        print('USER PROFILE LOADED: ${_user?.toJson()}');
      }
    } catch (e) {
      _errorMessage = e.toString();

      if (kDebugMode) {
        print('ERROR GETTING USER PROFILE: $_errorMessage');
      }

      // Ne pas relancer l'exception pour éviter de bloquer l'application
      // Mettre à jour le statut pour indiquer qu'il y a eu une erreur
      _status = AuthStatus.error;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> updateProfile({
    String? userName,
    String? email,
    double? latitude,
    double? longitude,
    String? locationName,
    String? asthmaSeverity,
    DateTime? dateOfBirth,
  }) async {
    try {
      final updatedUser = await _authApi.updateProfile(
        userName: userName,
        email: email,
        latitude: latitude,
        longitude: longitude,
        locationName: locationName,
        asthmaSeverity: asthmaSeverity,
        dateOfBirth: dateOfBirth,
      );

      _user = updatedUser;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }
}
