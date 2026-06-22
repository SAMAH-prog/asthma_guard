class Validators {
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }

    final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegExp.hasMatch(value)) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 8) {
      return 'Password must be at least 8 characters long';
    }

    // Vérifier si le mot de passe contient au moins une lettre
    final letterRegex = RegExp(r'[a-zA-Z]');
    if (!letterRegex.hasMatch(value)) {
      return 'Password must contain at least one letter';
    }

    // Vérifier si le mot de passe contient au moins un chiffre
    final numberRegex = RegExp(r'[0-9]');
    if (!numberRegex.hasMatch(value)) {
      return 'Password must contain at least one number';
    }

    // Vérifier si le mot de passe contient au moins un symbole
    final symbolRegex = RegExp(r'[!@#$%^&*(),.?":{}|<>]');
    if (!symbolRegex.hasMatch(value)) {
      return 'Password must contain at least one special character';
    }

    return null;
  }

  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }

    if (value.length > 255) {
      return 'Name must not exceed 255 characters';
    }

    return null;
  }

  static String? validateLatitude(String? value) {
    if (value == null || value.isEmpty) {
      return 'Latitude is required';
    }

    final double? latitude = double.tryParse(value);
    if (latitude == null) {
      return 'Please enter a valid number';
    }

    if (latitude < -90 || latitude > 90) {
      return 'Latitude must be between -90 and 90';
    }

    return null;
  }

  static String? validateLongitude(String? value) {
    if (value == null || value.isEmpty) {
      return 'Longitude is required';
    }

    final double? longitude = double.tryParse(value);
    if (longitude == null) {
      return 'Please enter a valid number';
    }

    if (longitude < -180 || longitude > 180) {
      return 'Longitude must be between -180 and 180';
    }

    return null;
  }

  static String? validateLocationName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Location name is required';
    }

    if (value.length > 255) {
      return 'Location name must not exceed 255 characters';
    }

    return null;
  }

  static String? validateDateOfBirth(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Optional field
    }

    try {
      final date = DateTime.parse(value);
      final now = DateTime.now();

      if (date.isAfter(now)) {
        return 'Date of birth cannot be in the future';
      }

      return null;
    } catch (e) {
      return 'Please enter a valid date';
    }
  }

  static String? validateTraitementName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le nom du traitement est requis';
    }

    if (value.length > 255) {
      return 'Le nom du traitement ne doit pas dépasser 255 caractères';
    }

    return null;
  }

  static String? validateMedicationName(String? value) {
    return validateTraitementName(value);
  }

  static String? validateDosage(String? value) {
    if (value == null || value.isEmpty) {
      return 'Dosage is required';
    }

    if (value.length > 100) {
      return 'Dosage must not exceed 100 characters';
    }

    return null;
  }

  static String? validateFrequency(String? value) {
    if (value == null || value.isEmpty) {
      return 'Frequency is required';
    }

    if (value.length > 100) {
      return 'Frequency must not exceed 100 characters';
    }

    return null;
  }

  static String? validateThreshold(String? value) {
    if (value == null || value.isEmpty) {
      return 'Threshold is required';
    }

    final double? threshold = double.tryParse(value);
    if (threshold == null) {
      return 'Please enter a valid number';
    }

    if (threshold < 0) {
      return 'Threshold must be at least 0';
    }

    return null;
  }

  static String? validateSymptomSeverity(String? value) {
    if (value == null || value.isEmpty) {
      return 'Severity is required';
    }

    final int? severity = int.tryParse(value);
    if (severity == null) {
      return 'Please enter a valid number';
    }

    if (severity < 1 || severity > 10) {
      return 'Severity must be between 1 and 10';
    }

    return null;
  }

  static String? validateNotes(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Optional field
    }

    if (value.length > 1000) {
      return 'Notes must not exceed 1000 characters';
    }

    return null;
  }

  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }

    return null;
  }
}
