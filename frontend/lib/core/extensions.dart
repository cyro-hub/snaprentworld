// Extension method to capitalize first letter
extension StringExtension on String {
  String capitalize() =>
      isEmpty ? '' : '${this[0].toUpperCase()}${substring(1)}';

  String decapitalize() =>
      isEmpty ? '' : '${this[0].toLowerCase()}${substring(1)}';

  String shorten({int maxLength = 100}) =>
      (this.length <= maxLength) ? this : '${this.substring(0, maxLength)}...';

  String toSqm() {
    final numValue = num.tryParse(this) ?? 0;
    return '$numValue m²';
  }
}
