import 'circuit_catalog.dart';

/// Model video tayangan ulang & onboard highlight untuk satu sirkuit.
class CircuitVideo {
  final String title;
  final String type; // 'Race Replay' | 'Onboard Lap'
  final String duration;
  final String youtubeId;
  final String searchQuery;
  final bool isEmbeddable;

  const CircuitVideo({
    required this.title,
    required this.type,
    required this.duration,
    this.youtubeId = '',
    required this.searchQuery,
    this.isEmbeddable = false,
  });

  bool get hasYoutubeId => youtubeId.trim().isNotEmpty;

  /// Hanya boleh diputar di iframe in-app jika `isEmbeddable == true` dan `youtubeId` terverifikasi.
  bool get canEmbedInApp => isEmbeddable && hasYoutubeId;

  bool get isOnboard => type.toLowerCase().contains('onboard');

  String get thumbnailUrl =>
      hasYoutubeId ? 'https://img.youtube.com/vi/$youtubeId/hqdefault.jpg' : '';

  String get watchUrl => hasYoutubeId
      ? 'https://www.youtube.com/watch?v=$youtubeId'
      : searchUrl;

  String get searchUrl =>
      'https://www.youtube.com/results?search_query=${Uri.encodeComponent(searchQuery)}';
}

/// Katalog video Official Race Highlights / Replay & Onboard Hot Lap
/// untuk seluruh sirkuit Formula 1 (24 sirkuit) dan MotoGP (22 sirkuit).
///
/// Seluruh video resmi F1 & MotoGP menggunakan query pencarian resmi yang akurat
/// tanpa `youtubeId` tebakan, dengan `isEmbeddable: false` agar tidak pernah
/// menampilkan video salah sirkuit maupun layar hitam pembatasan embed iframe.
class CircuitVideoCatalog {
  CircuitVideoCatalog._();

  static const Map<String, List<CircuitVideo>> _curated = {
    // ==================== FORMULA 1 ====================
    'albert_park_f1': [
      CircuitVideo(
        title: 'Australian Grand Prix — Official Race Highlights',
        type: 'Race Replay',
        duration: '08:12',
        searchQuery: 'Formula 1 Australian Grand Prix Albert Park Race Highlights official',
      ),
      CircuitVideo(
        title: 'Albert Park Onboard Pole Lap & Track Guide',
        type: 'Onboard Lap',
        duration: '01:36',
        searchQuery: 'Formula 1 Albert Park Melbourne Pole Lap Onboard official',
      ),
    ],
    'bahrain_f1': [
      CircuitVideo(
        title: 'Bahrain Grand Prix — Official Race Highlights',
        type: 'Race Replay',
        duration: '08:05',
        searchQuery: 'Formula 1 Bahrain Grand Prix Sakhir Race Highlights official',
      ),
      CircuitVideo(
        title: 'Sakhir Night Onboard Pole Lap & Braking Zones',
        type: 'Onboard Lap',
        duration: '01:42',
        searchQuery: 'Formula 1 Bahrain Sakhir Pole Lap Onboard official',
      ),
    ],
    'jeddah_f1': [
      CircuitVideo(
        title: 'Saudi Arabian Grand Prix — Official Race Highlights',
        type: 'Race Replay',
        duration: '08:18',
        searchQuery: 'Formula 1 Saudi Arabian Grand Prix Jeddah Race Highlights official',
      ),
      CircuitVideo(
        title: 'Jeddah Corniche 252 km/h Onboard Pole Lap',
        type: 'Onboard Lap',
        duration: '01:38',
        searchQuery: 'Formula 1 Jeddah Corniche Pole Lap Onboard official',
      ),
    ],
    'suzuka_f1': [
      CircuitVideo(
        title: 'Japanese Grand Prix — Official Race Highlights',
        type: 'Race Replay',
        duration: '08:14',
        searchQuery: 'Formula 1 Japanese Grand Prix Suzuka Race Highlights official',
      ),
      CircuitVideo(
        title: 'Suzuka Figure-8 Onboard Pole Lap (S-Curves & 130R)',
        type: 'Onboard Lap',
        duration: '01:40',
        searchQuery: 'Formula 1 Suzuka Pole Lap Onboard official',
      ),
    ],
    'shanghai_f1': [
      CircuitVideo(
        title: 'Chinese Grand Prix — Official Race Highlights',
        type: 'Race Replay',
        duration: '08:09',
        searchQuery: 'Formula 1 Chinese Grand Prix Shanghai Race Highlights official',
      ),
      CircuitVideo(
        title: 'Shanghai International Circuit Onboard Pole Lap',
        type: 'Onboard Lap',
        duration: '01:45',
        searchQuery: 'Formula 1 Shanghai Pole Lap Onboard official',
      ),
    ],
    'miami_f1': [
      CircuitVideo(
        title: 'Miami Grand Prix — Official Race Highlights',
        type: 'Race Replay',
        duration: '08:22',
        searchQuery: 'Formula 1 Miami Grand Prix Race Highlights official',
      ),
      CircuitVideo(
        title: 'Miami International Autodrome Onboard Pole Lap',
        type: 'Onboard Lap',
        duration: '01:39',
        searchQuery: 'Formula 1 Miami Pole Lap Onboard official',
      ),
    ],
    'imola_f1': [
      CircuitVideo(
        title: 'Emilia Romagna Grand Prix — Official Race Highlights',
        type: 'Race Replay',
        duration: '08:11',
        searchQuery: 'Formula 1 Emilia Romagna Imola Race Highlights official',
      ),
      CircuitVideo(
        title: 'Imola Onboard Pole Lap — Tamburello to Acque Minerali',
        type: 'Onboard Lap',
        duration: '01:28',
        searchQuery: 'Formula 1 Imola Pole Lap Onboard official',
      ),
    ],
    'monaco_f1': [
      CircuitVideo(
        title: 'Monaco Grand Prix — Official Race Highlights',
        type: 'Race Replay',
        duration: '08:25',
        searchQuery: 'Formula 1 Monaco Grand Prix Race Highlights official',
      ),
      CircuitVideo(
        title: 'Monte Carlo Streets Onboard Pole Lap (Tunnel & Swimming Pool)',
        type: 'Onboard Lap',
        duration: '01:22',
        searchQuery: 'Formula 1 Monaco Pole Lap Onboard official',
      ),
    ],
    'montreal_f1': [
      CircuitVideo(
        title: 'Canadian Grand Prix — Official Race Highlights',
        type: 'Race Replay',
        duration: '08:31',
        searchQuery: 'Formula 1 Canadian Grand Prix Montreal Race Highlights official',
      ),
      CircuitVideo(
        title: 'Circuit Gilles-Villeneuve Onboard & Wall of Champions',
        type: 'Onboard Lap',
        duration: '01:24',
        searchQuery: 'Formula 1 Montreal Canada Pole Lap Onboard official',
      ),
    ],
    'barcelona_f1': [
      CircuitVideo(
        title: 'Spanish Grand Prix — Official Race Highlights',
        type: 'Race Replay',
        duration: '08:06',
        searchQuery: 'Formula 1 Spanish Grand Prix Barcelona Race Highlights official',
      ),
      CircuitVideo(
        title: 'Barcelona-Catalunya Onboard Pole Lap & Aero Sectors',
        type: 'Onboard Lap',
        duration: '01:26',
        searchQuery: 'Formula 1 Barcelona Catalunya Pole Lap Onboard official',
      ),
    ],
    'red_bull_ring_f1': [
      CircuitVideo(
        title: 'Austrian Grand Prix — Official Race Highlights',
        type: 'Race Replay',
        duration: '08:19',
        searchQuery: 'Formula 1 Austrian Grand Prix Red Bull Ring Race Highlights official',
      ),
      CircuitVideo(
        title: 'Red Bull Ring 65-Second Onboard Pole Lap',
        type: 'Onboard Lap',
        duration: '01:18',
        searchQuery: 'Formula 1 Red Bull Ring Austria Pole Lap Onboard official',
      ),
    ],
    'silverstone_f1': [
      CircuitVideo(
        title: 'British Grand Prix — Official Race Highlights',
        type: 'Race Replay',
        duration: '08:28',
        searchQuery: 'Formula 1 British Grand Prix Silverstone Race Highlights official',
      ),
      CircuitVideo(
        title: 'Silverstone Onboard Pole Lap (Copse & Maggotts-Becketts)',
        type: 'Onboard Lap',
        duration: '01:37',
        searchQuery: 'Formula 1 Silverstone Pole Lap Onboard official',
      ),
    ],
    'spa_f1': [
      CircuitVideo(
        title: 'Belgian Grand Prix — Official Race Highlights',
        type: 'Race Replay',
        duration: '08:15',
        searchQuery: 'Formula 1 Belgian Grand Prix Spa Francorchamps Race Highlights official',
      ),
      CircuitVideo(
        title: 'Spa-Francorchamps Onboard Pole Lap (Eau Rouge & Raidillon)',
        type: 'Onboard Lap',
        duration: '01:55',
        searchQuery: 'Formula 1 Spa Francorchamps Pole Lap Onboard official',
      ),
    ],
    'monza_f1': [
      CircuitVideo(
        title: 'Italian Grand Prix — Official Race Highlights',
        type: 'Race Replay',
        duration: '08:24',
        searchQuery: 'Formula 1 Italian Grand Prix Monza Race Highlights official',
      ),
      CircuitVideo(
        title: 'Monza Temple of Speed 350 km/h Onboard Pole Lap',
        type: 'Onboard Lap',
        duration: '01:31',
        searchQuery: 'Formula 1 Monza Pole Lap Onboard official',
      ),
    ],
    'singapore_f1': [
      CircuitVideo(
        title: 'Singapore Grand Prix — Official Night Race Highlights',
        type: 'Race Replay',
        duration: '08:20',
        searchQuery: 'Formula 1 Singapore Grand Prix Marina Bay Race Highlights official',
      ),
      CircuitVideo(
        title: 'Marina Bay Night Street Circuit Onboard Pole Lap',
        type: 'Onboard Lap',
        duration: '01:41',
        searchQuery: 'Formula 1 Singapore Marina Bay Pole Lap Onboard official',
      ),
    ],
    'interlagos_f1': [
      CircuitVideo(
        title: 'São Paulo Grand Prix — Official Race Highlights',
        type: 'Race Replay',
        duration: '08:35',
        searchQuery: 'Formula 1 Sao Paulo Grand Prix Interlagos Race Highlights official',
      ),
      CircuitVideo(
        title: 'Interlagos Onboard Pole Lap & Senna S Track Guide',
        type: 'Onboard Lap',
        duration: '01:22',
        searchQuery: 'Formula 1 Interlagos Brazil Pole Lap Onboard official',
      ),
    ],

    // ==================== MOTOGP ====================
    'mugello_motogp': [
      CircuitVideo(
        title: 'Italian GP Mugello — Official MotoGP Race Highlights',
        type: 'Race Replay',
        duration: '06:42',
        searchQuery: 'MotoGP Italian GP Mugello Race Highlights official',
      ),
      CircuitVideo(
        title: 'Mugello 360 km/h Onboard Lap (San Donato & Arrabbiata)',
        type: 'Onboard Lap',
        duration: '01:54',
        searchQuery: 'MotoGP Mugello Onboard Lap official',
      ),
    ],
    'assen_motogp': [
      CircuitVideo(
        title: 'Dutch TT Assen — Official MotoGP Race Highlights',
        type: 'Race Replay',
        duration: '06:38',
        searchQuery: 'MotoGP Dutch TT Assen Race Highlights official',
      ),
      CircuitVideo(
        title: 'TT Circuit Assen Onboard Lap & Geert Timmer Chicane',
        type: 'Onboard Lap',
        duration: '01:42',
        searchQuery: 'MotoGP Assen Onboard Lap official',
      ),
    ],
    'mandalika_motogp': [
      CircuitVideo(
        title: 'Indonesian GP Mandalika — Official MotoGP Race Highlights',
        type: 'Race Replay',
        duration: '06:50',
        searchQuery: 'MotoGP Indonesian GP Mandalika Race Highlights official',
      ),
      CircuitVideo(
        title: 'Pertamina Mandalika Circuit Onboard Hot Lap',
        type: 'Onboard Lap',
        duration: '01:41',
        searchQuery: 'MotoGP Mandalika Onboard Lap official',
      ),
    ],
    'sepang_motogp': [
      CircuitVideo(
        title: 'Malaysian GP Sepang — Official MotoGP Race Highlights',
        type: 'Race Replay',
        duration: '06:45',
        searchQuery: 'MotoGP Malaysian GP Sepang Race Highlights official',
      ),
      CircuitVideo(
        title: 'Sepang International Circuit Onboard Lap & Twin Straights',
        type: 'Onboard Lap',
        duration: '02:06',
        searchQuery: 'MotoGP Sepang Onboard Lap official',
      ),
    ],
    'phillip_island_motogp': [
      CircuitVideo(
        title: 'Australian GP Phillip Island — Official MotoGP Highlights',
        type: 'Race Replay',
        duration: '06:55',
        searchQuery: 'MotoGP Australian GP Phillip Island Race Highlights official',
      ),
      CircuitVideo(
        title: 'Phillip Island Onboard Lap (Doohan & Stoner Corner)',
        type: 'Onboard Lap',
        duration: '01:38',
        searchQuery: 'MotoGP Phillip Island Onboard Lap official',
      ),
    ],
  };

  /// URL pencarian seluruh klip resmi YouTube terbaru untuk sirkuit ini.
  static String allClipsSearchUrl(CircuitInfo circuit, {required bool isF1}) {
    final seriesTitle = isF1 ? 'Formula 1' : 'MotoGP';
    final query = '$seriesTitle ${circuit.name} highlights onboard official';
    return 'https://www.youtube.com/results?search_query=${Uri.encodeComponent(query)}';
  }

  /// Mengembalikan selalu tepat 2 video rekomendasi (Race Replay + Onboard Lap)
  /// yang 100% spesifik untuk sirkuit & seri aktif.
  static List<CircuitVideo> videosForCircuit(
    CircuitInfo circuit, {
    required bool isF1,
  }) {
    final seriesKey = isF1 ? 'f1' : 'motogp';
    final key = '${circuit.id}_$seriesKey';
    final curated = _curated[key];
    if (curated != null && curated.isNotEmpty) {
      return curated;
    }

    final seriesTitle = isF1 ? 'Formula 1' : 'MotoGP';
    final shortName = circuit.name
        .replaceAll('International Racing Course', '')
        .replaceAll('International Circuit', '')
        .replaceAll('Circuit de ', '')
        .replaceAll('Autodromo Internazionale del ', '')
        .replaceAll('Autodromo Nazionale ', '')
        .trim();
    final label = shortName.isNotEmpty ? shortName : circuit.name;

    return [
      CircuitVideo(
        title: '$label — Official $seriesTitle Race Highlights',
        type: 'Race Replay',
        duration: isF1 ? '08:15' : '06:45',
        searchQuery: '$seriesTitle ${circuit.name} Race Highlights official',
      ),
      CircuitVideo(
        title: isF1
            ? '$label — Onboard Pole Lap & Track Guide'
            : '$label — MotoGP Onboard Hot Lap & Track Guide',
        type: 'Onboard Lap',
        duration: isF1 ? '01:38' : '01:48',
        searchQuery: isF1
            ? 'Formula 1 ${circuit.name} Pole Lap Onboard official'
            : 'MotoGP ${circuit.name} Onboard Lap official',
      ),
    ];
  }
}
