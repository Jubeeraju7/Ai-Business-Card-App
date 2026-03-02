class CardParser {

  /// Extract Email
  static String? extractEmail(String text) {
    final emailRegex =
        RegExp(r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}');
    final match = emailRegex.firstMatch(text);
    return match?.group(0);
  }

  /// Extract Phone
  static String? extractPhone(String text) {
    final phoneRegex =
        RegExp(r'(\+?\d[\d\s\-]{8,}\d)');
    final match = phoneRegex.firstMatch(text);
    return match?.group(0);
  }

  /// Extract Website
  static String? extractWebsite(String text) {
    final websiteRegex =
        RegExp(r'(https?:\/\/)?(www\.)?[a-zA-Z0-9\-]+\.[a-zA-Z]{2,}');
    final match = websiteRegex.firstMatch(text);
    return match?.group(0);
  }

  /// Extract Name (usually first line)
  static String? extractName(String text) {
    final lines = text.split('\n');

    if (lines.isNotEmpty) {
      return lines.first.trim();
    }

    return null;
  }

  /// Extract Company (usually second line)
  static String? extractCompany(String text) {
    final lines = text.split('\n');

    if (lines.length > 1) {
      return lines[1].trim();
    }

    return null;
  }

}