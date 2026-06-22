import 'dart:math';

class PasswordHelper {
  /// Vérifie si un mot de passe contient au moins un symbole
  static bool containsSymbol(String password) {
    final symbolRegex = RegExp(r'[!@#$%^&*(),.?":{}|<>]');
    return symbolRegex.hasMatch(password);
  }

  /// Vérifie si un mot de passe contient au moins un chiffre
  static bool containsNumber(String password) {
    final numberRegex = RegExp(r'[0-9]');
    return numberRegex.hasMatch(password);
  }

  /// Ajoute un symbole aléatoire à un mot de passe s'il n'en contient pas déjà un
  static String ensureSymbol(String password) {
    if (containsSymbol(password)) {
      return password;
    }

    // Liste de symboles courants
    const List<String> symbols = ['!', '@', '#', '\$', '%', '^', '&', '*', '(', ')', ',', '.', '?', '"', ':', '{', '}', '|', '<', '>'];
    final random = Random();
    final symbol = symbols[random.nextInt(symbols.length)];

    // Ajouter le symbole à la fin du mot de passe pour plus de transparence
    return password + symbol;
  }

  /// Ajoute un chiffre aléatoire à un mot de passe s'il n'en contient pas déjà un
  static String ensureNumber(String password) {
    if (containsNumber(password)) {
      return password;
    }

    // Générer un chiffre aléatoire
    final random = Random();
    final number = random.nextInt(10).toString();

    // Ajouter le chiffre à la fin du mot de passe pour plus de transparence
    return password + number;
  }

  /// Vérifie si un mot de passe est valide selon les critères requis
  /// Cette méthode ne modifie plus le mot de passe, elle vérifie simplement s'il est valide
  static bool isValidPassword(String userPassword) {
    // Vérifier la longueur minimale
    if (userPassword.length < 8) {
      return false;
    }

    // Vérifier la présence d'une lettre
    final letterRegex = RegExp(r'[a-zA-Z]');
    if (!letterRegex.hasMatch(userPassword)) {
      return false;
    }

    // Vérifier la présence d'un chiffre
    if (!containsNumber(userPassword)) {
      return false;
    }

    // Vérifier la présence d'un symbole
    if (!containsSymbol(userPassword)) {
      return false;
    }

    return true;
  }

  /// Retourne le mot de passe tel quel, sans modification
  /// Cette méthode ne modifie pas le mot de passe pour respecter exactement ce que l'utilisateur a saisi
  static String generateValidPassword(String userPassword) {
    // Ne pas modifier le mot de passe, le retourner tel quel
    return userPassword;
  }
}

