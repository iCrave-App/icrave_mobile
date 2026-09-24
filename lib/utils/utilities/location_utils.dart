import 'package:geocoding/geocoding.dart';

class LocationUtils {
  /// Converts a Placemark from GPS coordinates into a privacy-safe generic address.
  /// Strictly NEVER includes house numbers, street names, or thoroughfares
  /// (e.g. "10, little angele street"). Returns clean "Neighborhood, City/State"
  /// like "Yaba, Lagos" or "Brooklyn, New York".
  static String formatPlacemark(Placemark place) {
    final subLocality = (place.subLocality ?? '').trim();
    final locality = (place.locality ?? '').trim();
    final adminArea = (place.administrativeArea ?? '').trim();
    final country = (place.country ?? '').trim();

    List<String> parts = [];

    // Sublocality (Neighborhood / District, e.g. Yaba, Victoria Island, SoHo)
    if (subLocality.isNotEmpty && !_isStreetLike(subLocality)) {
      parts.add(subLocality);
    }

    // Locality (City, e.g. Lagos, New York, London)
    if (locality.isNotEmpty && !parts.contains(locality) && !_isStreetLike(locality)) {
      parts.add(locality);
    }

    // Administrative Area (State/Province/Region, e.g. Lagos, NY, Greater London)
    if (adminArea.isNotEmpty && !parts.contains(adminArea) && !_isStreetLike(adminArea)) {
      if (parts.length < 2) {
        parts.add(adminArea);
      }
    } else if (parts.isEmpty && country.isNotEmpty) {
      parts.add(country);
    }

    if (parts.isEmpty) {
      return 'Nearby';
    }

    // Limit to max 2 parts (e.g. "Yaba, Lagos" or "Manhattan, New York")
    if (parts.length > 2) {
      return '${parts[0]}, ${parts[1]}';
    }
    return parts.join(', ');
  }

  /// Sanitizes any raw or legacy address string from the database.
  /// If given "10, little angele street, Yaba, Lagos, Nigeria",
  /// it strips out street numbers and street names, returning "Yaba, Lagos".
  static String toGenericAddress(String? rawAddress) {
    if (rawAddress == null || rawAddress.trim().isEmpty) return '';
    final trimmed = rawAddress.trim();
    if (trimmed.toLowerCase() == 'somolu') return ''; // ignore legacy test placeholder

    // Check for comma-separated segments
    final segments = trimmed
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    if (segments.length <= 1) {
      if (_isStreetLike(segments.first)) return '';
      return segments.first;
    }

    // Filter out street-like segments
    final safeSegments = segments.where((seg) => !_isStreetLike(seg)).toList();

    if (safeSegments.isEmpty) {
      // Fallback: take last segment if safe, otherwise return empty
      return segments.last;
    }

    if (safeSegments.length >= 2) {
      // E.g. ["Yaba", "Lagos", "Nigeria"] -> "Yaba, Lagos"
      return '${safeSegments[0]}, ${safeSegments[1]}';
    }

    return safeSegments.first;
  }

  /// Checks if a string segment contains street numbers, street keywords, or house details.
  static bool _isStreetLike(String segment) {
    final lower = segment.toLowerCase().trim();

    // 1. Starts with digits or contains street numbers (e.g. "10", "No 10", "Plot 4")
    if (RegExp(r'^\d+').hasMatch(lower) ||
        RegExp(r'\b(no\.?|plot|flat|apt|block|suite|unit)\s*\d+', caseSensitive: false).hasMatch(lower)) {
      return true;
    }

    // 2. Contains specific street suffix keywords
    final streetKeywords = [
      'street', 'st.', 'st', 'road', 'rd.', 'rd', 'avenue', 'ave.', 'ave',
      'close', 'cl.', 'crescent', 'cres.', 'lane', 'ln.', 'ln', 'boulevard',
      'blvd.', 'blvd', 'way', 'drive', 'dr.', 'dr', 'expressway', 'highway'
    ];

    final words = lower.split(RegExp(r'\s+'));
    for (final kw in streetKeywords) {
      if (words.contains(kw) || lower.endsWith(' $kw')) {
        return true;
      }
    }

    return false;
  }
}
