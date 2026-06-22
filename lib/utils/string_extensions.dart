/// Extensions pour la classe String
extension StringExtension on String {
  /// Convertit la première lettre d'une chaîne en majuscule
  String capitalize() {
    if (isEmpty) return this;
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
