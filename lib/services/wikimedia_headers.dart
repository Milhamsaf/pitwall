/// Header User-Agent standar untuk semua request HTTP & Image.network ke
/// Wikipedia / Wikimedia agar tidak ditolak (403/429) di perangkat Android.
const Map<String, String> kWikimediaHeaders = {
  'User-Agent':
      'PitWallApp/1.1 (https://github.com/Milhamsaf/pitwall; pitwall.app@gmail.com)',
};

/// Mengembalikan `true` jika URL berasal dari domain Wikimedia / Wikipedia.
bool isWikimediaUrl(String url) {
  final lower = url.toLowerCase();
  return lower.contains('wikimedia.org') || lower.contains('wikipedia.org');
}

/// Mengembalikan `true` jika URL mengarah langsung ke file vektor `.svg`
/// (yang tidak dapat dirender oleh `Image.network` Flutter).
bool isBitmapImageUrl(String url) {
  final trimmed = url.trim();
  if (!trimmed.startsWith('http')) return false;
  final uri = Uri.tryParse(trimmed);
  final path = (uri?.path ?? trimmed).toLowerCase();
  return !path.endsWith('.svg');
}
