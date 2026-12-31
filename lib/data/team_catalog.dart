class TeamInfo {
  final String id;
  final String name;
  final List<String> aliases;
  final String series; // 'f1' or 'motogp' (WAJIB)
  final String code;
  final int colorValue;
  final String? assetPath; // Logo lokal PNG di assets/logos/F1/ atau assets/logos/Motogp/
  final String logoUrl; // Fallback URL jika asset lokal tidak tersedia
  final bool preferDarkBg; // true untuk logo terang/putih agar kontras di wadah gelap
  final String countryCode; // ISO-2 lowercase
  final String countryName;
  final String base;
  final String teamPrincipal;
  final String machine;
  final String worldTitles;
  final String status; // 'Constructor' | 'Factory' | 'Satellite'
  final String overview;
  final List<String> riders2026;

  const TeamInfo({
    required this.id,
    required this.name,
    required this.aliases,
    required this.series,
    required this.code,
    required this.colorValue,
    this.assetPath,
    required this.logoUrl,
    this.preferDarkBg = false,
    required this.countryCode,
    required this.countryName,
    required this.base,
    required this.teamPrincipal,
    required this.machine,
    required this.worldTitles,
    required this.status,
    required this.overview,
    required this.riders2026,
  });
}

class TeamCatalog {
  TeamCatalog._();

  static const List<TeamInfo> allTeams = [
    // ==================== FORMULA 1 (11 TEAMS) ====================
    TeamInfo(
      id: 'f1_mclaren',
      name: 'McLaren Formula 1 Team',
      aliases: ['mclaren'],
      series: 'f1',
      code: 'MCL',
      colorValue: 0xFFFF8000,
      assetPath: 'assets/logos/F1/mclaren mastercard f1 team.png',
      logoUrl:
          'https://commons.wikimedia.org/wiki/Special:FilePath/McLaren_Racing_logo.svg?width=240',
      countryCode: 'gb',
      countryName: 'Inggris',
      base: 'Woking, Inggris',
      teamPrincipal: 'Andrea Stella',
      machine: 'McLaren-Mercedes',
      worldTitles: '9× Constructors',
      status: 'Constructor',
      overview:
          'Salah satu tim paling bersejarah di Formula 1 yang kembali menjadi kekuatan dominan lewat pengembangan aerodinamika agresif dan konsistensi dua pembalap muda.',
      riders2026: ['Lando Norris', 'Oscar Piastri'],
    ),
    TeamInfo(
      id: 'f1_ferrari',
      name: 'Scuderia Ferrari HP',
      aliases: ['ferrari', 'scuderia ferrari'],
      series: 'f1',
      code: 'FER',
      colorValue: 0xFFE10600,
      assetPath: 'assets/logos/F1/scuderia-ferrari-hp-formula-1-seeklogo.png',
      logoUrl:
          'https://commons.wikimedia.org/wiki/Special:FilePath/Scuderia_Ferrari_Logo.svg?width=240',
      countryCode: 'it',
      countryName: 'Italia',
      base: 'Maranello, Italia',
      teamPrincipal: 'Frédéric Vasseur',
      machine: 'Ferrari Power Unit',
      worldTitles: '16× Constructors',
      status: 'Constructor',
      overview:
          'Tim paling ikonik dalam sejarah Formula 1 dengan rekor gelar konstruktor terbanyak, memadukan tradisi Maranello dengan duet bintang papan atas.',
      riders2026: ['Charles Leclerc', 'Lewis Hamilton'],
    ),
    TeamInfo(
      id: 'f1_red_bull',
      name: 'Oracle Red Bull Racing',
      aliases: ['red bull racing', 'oracle red bull', 'red bull'],
      series: 'f1',
      code: 'RBR',
      colorValue: 0xFF3671C6,
      assetPath: 'assets/logos/F1/oracle-red-bull-racing-seeklogo.png',
      logoUrl:
          'https://commons.wikimedia.org/wiki/Special:FilePath/Red_Bull_Racing_logo.svg?width=240',
      countryCode: 'at',
      countryName: 'Austria',
      base: 'Milton Keynes, Inggris',
      teamPrincipal: 'Christian Horner',
      machine: 'Red Bull Ford Powertrains',
      worldTitles: '6× Constructors',
      status: 'Constructor',
      overview:
          'Kekuatan modern Formula 1 yang terkenal dengan eksekusi pit stop tercepat, strategi balapan berani, dan efisiensi aerodinamika tinggi.',
      riders2026: ['Max Verstappen', 'Yuki Tsunoda'],
    ),
    TeamInfo(
      id: 'f1_mercedes',
      name: 'Mercedes-AMG PETRONAS',
      aliases: ['mercedes'],
      series: 'f1',
      code: 'MER',
      colorValue: 0xFF27F4D2,
      assetPath:
          'assets/logos/F1/mercedes-amg-petronas-f1-team-logo-png_seeklogo.png',
      logoUrl:
          'https://commons.wikimedia.org/wiki/Special:FilePath/Mercedes_AMG_Petronas_F1_Logo.svg?width=240',
      countryCode: 'de',
      countryName: 'Jerman',
      base: 'Brackley, Inggris',
      teamPrincipal: 'Toto Wolff',
      machine: 'Mercedes-AMG Power Unit',
      worldTitles: '8× Constructors',
      status: 'Constructor',
      overview:
          'Pemegang rekor delapan gelar konstruktor beruntun di era hybrid yang kini memadukan pengalaman George Russell dengan talenta muda Kimi Antonelli.',
      riders2026: ['George Russell', 'Kimi Antonelli'],
    ),
    TeamInfo(
      id: 'f1_aston_martin',
      name: 'Aston Martin Aramco',
      aliases: ['aston martin'],
      series: 'f1',
      code: 'AST',
      colorValue: 0xFF229971,
      assetPath: 'assets/logos/F1/aston-martin-f1-logo-png_seeklogo.png',
      logoUrl:
          'https://commons.wikimedia.org/wiki/Special:FilePath/Aston_Martin_Lagonda_brand_logo.png?width=240',
      countryCode: 'gb',
      countryName: 'Inggris',
      base: 'Silverstone, Inggris',
      teamPrincipal: 'Andy Cowell',
      machine: 'Aston Martin-Honda',
      worldTitles: '—',
      status: 'Constructor',
      overview:
          'Tim ambisius bermarkas di Silverstone dengan fasilitas pabrik modern dan kemitraan pabrikan mesin Honda untuk menantang papan atas regulasi 2026.',
      riders2026: ['Fernando Alonso', 'Lance Stroll'],
    ),
    TeamInfo(
      id: 'f1_alpine',
      name: 'BWT Alpine Formula One Team',
      aliases: ['alpine', 'bwt alpine', 'bwt alpine f1 team'],
      series: 'f1',
      code: 'ALP',
      colorValue: 0xFFFF87BC,
      assetPath: 'assets/logos/F1/bwt-alpine-f1-team-logo-png_seeklogo.png',
      logoUrl:
          'https://commons.wikimedia.org/wiki/Special:FilePath/Alpine_F1_Team_Logo.svg?width=240',
      countryCode: 'fr',
      countryName: 'Prancis',
      base: 'Enstone, Inggris',
      teamPrincipal: 'Oliver Oakes',
      machine: 'Alpine-Mercedes',
      worldTitles: '2× Constructors',
      status: 'Constructor',
      overview:
          'Tim asal Prancis dengan basis teknis di Enstone yang terus berbenah memaksimalkan efisiensi sasis dan performa kualifikasi di papan tengah.',
      riders2026: ['Pierre Gasly', 'Franco Colapinto'],
    ),
    TeamInfo(
      id: 'f1_williams',
      name: 'Williams Racing',
      aliases: ['williams'],
      series: 'f1',
      code: 'WIL',
      colorValue: 0xFF64C4FF,
      assetPath: 'assets/logos/F1/atlassian-williams-f1-logo-png_seeklogo.png',
      logoUrl:
          'https://commons.wikimedia.org/wiki/Special:FilePath/Williams_Grand_Prix_Engineering_logo_(2020).svg?width=240',
      countryCode: 'gb',
      countryName: 'Inggris',
      base: 'Grove, Inggris',
      teamPrincipal: 'James Vowles',
      machine: 'Williams-Mercedes',
      worldTitles: '9× Constructors',
      status: 'Constructor',
      overview:
          'Salah satu tim legendaris F1 dengan sembilan gelar konstruktor yang sedang bangkit lewat modernisasi infrastruktur dan duet pembalap berpengalaman.',
      riders2026: ['Alex Albon', 'Carlos Sainz'],
    ),
    TeamInfo(
      id: 'f1_racing_bulls',
      name: 'Visa Cash App Racing Bulls',
      aliases: ['racing bulls', 'rb f1', 'vcarb', 'alphatauri'],
      series: 'f1',
      code: 'VRB',
      colorValue: 0xFF6692FF,
      assetPath:
          'assets/logos/F1/visa-cash-app-rb-formula-one-team-logo-png_seeklogo.png',
      logoUrl:
          'https://commons.wikimedia.org/wiki/Special:FilePath/VCARB_F1_logo.svg?width=240',
      countryCode: 'it',
      countryName: 'Italia',
      base: 'Faenza, Italia',
      teamPrincipal: 'Laurent Mekies',
      machine: 'Red Bull Ford Powertrains',
      worldTitles: '—',
      status: 'Constructor',
      overview:
          'Tim berbasis di Faenza yang menjadi kawah candradimuka pembalap muda bertalenta sambil konsisten memperebutkan poin di papan tengah.',
      riders2026: ['Liam Lawson', 'Isack Hadjar'],
    ),
    TeamInfo(
      id: 'f1_haas',
      name: 'MoneyGram Haas F1 Team',
      aliases: ['haas'],
      series: 'f1',
      code: 'HAA',
      colorValue: 0xFFB6BABD,
      assetPath: 'assets/logos/F1/tgr-haas-f1-team-logo-png_seeklogo.png',
      logoUrl:
          'https://commons.wikimedia.org/wiki/Special:FilePath/Haas_F1_Team_logo.svg?width=240',
      countryCode: 'us',
      countryName: 'Amerika Serikat',
      base: 'Kannapolis, USA',
      teamPrincipal: 'Ayao Komatsu',
      machine: 'Haas-Ferrari',
      worldTitles: '—',
      status: 'Constructor',
      overview:
          'Tim asal Amerika Serikat dengan struktur operasi ramping dan kemitraan teknis kuat bersama Ferrari serta peningkatan signifikan pada race pace.',
      riders2026: ['Esteban Ocon', 'Oliver Bearman'],
    ),
    TeamInfo(
      id: 'f1_audi_sauber',
      name: 'Audi Revolut F1 Team',
      aliases: ['sauber', 'kick sauber', 'stake', 'audi'],
      series: 'f1',
      code: 'AUD',
      colorValue: 0xFF52E252,
      assetPath: 'assets/logos/F1/audi-revolut-f1-team-logo-png_seeklogo.png',
      logoUrl:
          'https://commons.wikimedia.org/wiki/Special:FilePath/Audi_logo_detail.svg?width=240',
      countryCode: 'de',
      countryName: 'Jerman',
      base: 'Hinwil, Swiss',
      teamPrincipal: 'Jonathan Wheatley',
      machine: 'Audi Power Unit',
      worldTitles: '—',
      status: 'Factory',
      overview:
          'Transformasi penuh Sauber menjadi tim pabrikan Audi untuk era regulasi 2026 dengan unit tenaga mandiri dan kombinasi pembalap senior-rookie.',
      riders2026: ['Nico Hülkenberg', 'Gabriel Bortoleto'],
    ),
    TeamInfo(
      id: 'f1_cadillac',
      name: 'Cadillac Formula 1 Team',
      aliases: ['cadillac', 'andretti'],
      series: 'f1',
      code: 'CAD',
      colorValue: 0xFFF59E0B,
      assetPath: 'assets/logos/F1/cadillac-formula-1-team-seeklogo.png',
      logoUrl:
          'https://commons.wikimedia.org/wiki/Special:FilePath/Cadillac_logo.svg?width=240',
      countryCode: 'us',
      countryName: 'Amerika Serikat',
      base: 'Fishers, USA',
      teamPrincipal: 'Graeme Lowdon',
      machine: 'Cadillac-Ferrari',
      worldTitles: '—',
      status: 'Constructor',
      overview:
          'Tim ke-11 pendatang baru Formula 1 yang didukung penuh General Motors dengan ambisi membawa warna baru dari Amerika Serikat ke grid dunia.',
      riders2026: ['Sergio Pérez', 'Valtteri Bottas'],
    ),

    // ==================== MOTOGP (11 TEAMS — OFFICIAL 2026) ====================
    TeamInfo(
      id: 'motogp_aprilia',
      name: 'Aprilia Racing',
      aliases: ['aprilia racing', 'aprilia'],
      series: 'motogp',
      code: 'APR',
      colorValue: 0xFF9CA3AF,
      assetPath: 'assets/logos/Motogp/APRILIA RACING.png',
      logoUrl:
          'https://commons.wikimedia.org/wiki/Special:FilePath/Aprilia-logo.svg?width=240',
      countryCode: 'it',
      countryName: 'Italia',
      base: 'Noale, Italia',
      teamPrincipal: 'Massimo Rivola',
      machine: 'Aprilia RS-GP26',
      worldTitles: '1× Teams (2026)',
      status: 'Factory',
      overview:
          'Juara dunia Tim dan Konstruktor MotoGP 2026 yang mencatat sejarah besar berkat stabilitas aerodinamika RS-GP26 dan duet agresif Bezzecchi–Martín.',
      riders2026: ['Marco Bezzecchi', 'Jorge Martín'],
    ),
    TeamInfo(
      id: 'motogp_trackhouse',
      name: 'Trackhouse MotoGP Team',
      aliases: ['trackhouse'],
      series: 'motogp',
      code: 'TRK',
      colorValue: 0xFF2563EB,
      assetPath: 'assets/logos/Motogp/SuperFile Trackhouse Motogp Team.png',
      logoUrl:
          'https://commons.wikimedia.org/wiki/Special:FilePath/Aprilia-logo.svg?width=240',
      countryCode: 'us',
      countryName: 'Amerika Serikat',
      base: 'Concord, USA',
      teamPrincipal: 'Davide Brivio',
      machine: 'Aprilia RS-GP26',
      worldTitles: '—',
      status: 'Satellite',
      overview:
          'Tim satelit Aprilia asal Amerika Serikat yang tampil luar biasa sepanjang 2026 hingga finis runner-up klasemen tim bersama Ai Ogura dan Raúl Fernández.',
      riders2026: ['Ai Ogura', 'Raúl Fernández'],
    ),
    TeamInfo(
      id: 'motogp_ducati',
      name: 'Ducati Lenovo Team',
      aliases: ['ducati lenovo', 'ducati factory', 'ducati'],
      series: 'motogp',
      code: 'DUC',
      colorValue: 0xFFCC0000,
      assetPath: 'assets/logos/Motogp/ducati-lenovo-logo-png_seeklogo.png',
      logoUrl:
          'https://commons.wikimedia.org/wiki/Special:FilePath/Ducati_red_logo.svg?width=240',
      countryCode: 'it',
      countryName: 'Italia',
      base: 'Borgo Panigale, Italia',
      teamPrincipal: 'Davide Tardozzi',
      machine: 'Ducati Desmosedici GP26',
      worldTitles: '5× Teams',
      status: 'Factory',
      overview:
          'Tim pabrikan legendaris asal Bologna yang mengantarkan Marc Márquez meraih gelar juara dunia MotoGP 2026 dengan paket Desmosedici GP26.',
      riders2026: ['Marc Márquez', 'Francesco Bagnaia'],
    ),
    TeamInfo(
      id: 'motogp_ktm_factory',
      name: 'Red Bull KTM Factory Racing',
      aliases: ['red bull ktm factory', 'ktm factory', 'ktm'],
      series: 'motogp',
      code: 'KTM',
      colorValue: 0xFFFF6600,
      assetPath: 'assets/logos/Motogp/Redbull KTM Factory Motogp Team.png',
      logoUrl:
          'https://commons.wikimedia.org/wiki/Special:FilePath/KTM-Logo.svg?width=240',
      countryCode: 'at',
      countryName: 'Austria',
      base: 'Munderfing, Austria',
      teamPrincipal: 'Aki Ajo',
      machine: 'KTM RC16',
      worldTitles: '—',
      status: 'Factory',
      overview:
          'Tim pabrikan Austria dengan karakter motor RC16 yang bertenaga di lintasan lurus dan tangguh saat pengereman keras bersama Pedro Acosta dan Brad Binder.',
      riders2026: ['Pedro Acosta', 'Brad Binder'],
    ),
    TeamInfo(
      id: 'motogp_vr46',
      name: 'Pertamina Enduro VR46',
      aliases: ['vr46', 'pertamina enduro'],
      series: 'motogp',
      code: 'VR46',
      colorValue: 0xFFCCFF00,
      assetPath: 'assets/logos/Motogp/Pertamina_Enduro_VR46_Racing_Team.png',
      logoUrl:
          'https://commons.wikimedia.org/wiki/Special:FilePath/Ducati_red_logo.svg?width=240',
      countryCode: 'it',
      countryName: 'Italia',
      base: 'Tavullia, Italia',
      teamPrincipal: 'Pablo Nieto',
      machine: 'Ducati Desmosedici GP26',
      worldTitles: '—',
      status: 'Satellite',
      overview:
          'Tim milik legenda Valentino Rossi dengan dukungan spesifikasi pabrikan Ducati yang rutin bersaing di barisan depan bersama Di Giannantonio dan Morbidelli.',
      riders2026: ['Fabio Di Giannantonio', 'Franco Morbidelli'],
    ),
    TeamInfo(
      id: 'motogp_gresini',
      name: 'Gresini Racing MotoGP',
      aliases: ['gresini'],
      series: 'motogp',
      code: 'GRE',
      colorValue: 0xFF56B4E9,
      assetPath: 'assets/logos/Motogp/Gresini racing.png',
      logoUrl:
          'https://commons.wikimedia.org/wiki/Special:FilePath/Ducati_red_logo.svg?width=240',
      countryCode: 'it',
      countryName: 'Italia',
      base: 'Faenza, Italia',
      teamPrincipal: 'Nadia Padovani',
      machine: 'Ducati Desmosedici GP25',
      worldTitles: '—',
      status: 'Satellite',
      overview:
          'Skuad independen asal Faenza yang selalu kompetitif di papan atas dan menjadi rumah bagi pengembangan kecepatan Álex Márquez serta Fermín Aldeguer.',
      riders2026: ['Álex Márquez', 'Fermín Aldeguer'],
    ),
    TeamInfo(
      id: 'motogp_tech3',
      name: 'Red Bull KTM Tech3',
      aliases: ['tech3', 'tech 3', 'ktm tech3'],
      series: 'motogp',
      code: 'KT3',
      colorValue: 0xFFFF8C42,
      assetPath: 'assets/logos/Motogp/Redbull Ktm Tech 3 Motogp Team.png',
      logoUrl:
          'https://commons.wikimedia.org/wiki/Special:FilePath/KTM-Logo.svg?width=240',
      countryCode: 'fr',
      countryName: 'Prancis',
      base: 'Bormes-les-Mimosas, Prancis',
      teamPrincipal: 'Hervé Poncharal',
      machine: 'KTM RC16',
      worldTitles: '—',
      status: 'Satellite',
      overview:
          'Tim satelit senior asal Prancis yang dipersenjatai KTM RC16 berspesifikasi pabrikan penuh untuk Enea Bastianini dan Maverick Viñales.',
      riders2026: ['Enea Bastianini', 'Maverick Viñales'],
    ),
    TeamInfo(
      id: 'motogp_honda_hrc',
      name: 'Honda HRC Castrol',
      aliases: ['honda hrc', 'repsol honda', 'hrc', 'honda'],
      series: 'motogp',
      code: 'HRC',
      colorValue: 0xFFE10600,
      assetPath: 'assets/logos/Motogp/Honda_HRC_Castrol_logo Motogp Team.png',
      logoUrl:
          'https://commons.wikimedia.org/wiki/Special:FilePath/Honda_Racing_Corporation_logo.svg?width=240',
      countryCode: 'jp',
      countryName: 'Jepang',
      base: 'Asaka, Jepang',
      teamPrincipal: 'Alberto Puig',
      machine: 'Honda RC213V',
      worldTitles: '21× Constructors',
      status: 'Factory',
      overview:
          'Pabrikan tersukses dalam sejarah Grand Prix yang terus mempercepat kebangkitan proyek RC213V bersama Luca Marini dan juara dunia 2020 Joan Mir.',
      riders2026: ['Luca Marini', 'Joan Mir'],
    ),
    TeamInfo(
      id: 'motogp_lcr',
      name: 'LCR Honda',
      aliases: ['lcr', 'lcr honda', 'idemitsu honda', 'castrol honda lcr'],
      series: 'motogp',
      code: 'LCR',
      colorValue: 0xFF10B981,
      assetPath: 'assets/logos/Motogp/lcr-honda-motogp-logo-png_seeklogo.png',
      logoUrl:
          'https://commons.wikimedia.org/wiki/Special:FilePath/Honda_Racing_Corporation_logo.svg?width=240',
      countryCode: 'mc',
      countryName: 'Monako',
      base: 'Monte Carlo, Monako',
      teamPrincipal: 'Lucio Cecchinello',
      machine: 'Honda RC213V',
      worldTitles: '—',
      status: 'Satellite',
      overview:
          'Tim independen berpengalaman milik Lucio Cecchinello yang melahirkan Rookie of the Year 2026 Diogo Moreira mendampingi Johann Zarco.',
      riders2026: ['Diogo Moreira', 'Johann Zarco'],
    ),
    TeamInfo(
      id: 'motogp_yamaha',
      name: 'Monster Energy Yamaha MotoGP',
      aliases: ['monster energy yamaha', 'yamaha'],
      series: 'motogp',
      code: 'YAM',
      colorValue: 0xFF1D63FF,
      assetPath: 'assets/logos/Motogp/Monster Energy Yamaha Motogp Team.png',
      logoUrl:
          'https://commons.wikimedia.org/wiki/Special:FilePath/Yamaha_Motor_Logo_(full).svg?width=240',
      countryCode: 'jp',
      countryName: 'Jepang',
      base: 'Gerno di Lesmo, Italia',
      teamPrincipal: 'Massimo Meregalli',
      machine: 'Yamaha YZR-M1',
      worldTitles: '14× Constructors',
      status: 'Factory',
      overview:
          'Tim pabrikan legendaris Yamaha yang fokus pada pengembangan kelincahan sasis dan mesin baru YZR-M1 bersama Fabio Quartararo dan Álex Rins.',
      riders2026: ['Fabio Quartararo', 'Álex Rins'],
    ),
    TeamInfo(
      id: 'motogp_pramac',
      name: 'Prima Pramac Yamaha',
      aliases: ['pramac'],
      series: 'motogp',
      code: 'PRM',
      colorValue: 0xFF7C3AED,
      assetPath: 'assets/logos/Motogp/Prima Pramac Motogp Team.png',
      logoUrl:
          'https://commons.wikimedia.org/wiki/Special:FilePath/Yamaha_Motor_Logo_(full).svg?width=240',
      countryCode: 'it',
      countryName: 'Italia',
      base: 'Casole d\'Elsa, Italia',
      teamPrincipal: 'Gino Borsoi',
      machine: 'Yamaha YZR-M1',
      worldTitles: '1× Teams',
      status: 'Satellite',
      overview:
          'Tim satelit utama Yamaha yang memadukan pengalaman Jack Miller dengan daya tarik besar debut MotoGP Toprak Razgatlıoğlu di musim 2026.',
      riders2026: ['Jack Miller', 'Toprak Razgatlıoğlu'],
    ),
  ];

  /// Pencocokan tim yang ketat berdasarkan seri (`isMotoGP`) terlebih dahulu
  /// sehingga `"Red Bull"` (F1) TIDAK PERNAH tertukar ke `Red Bull KTM Tech3` (MotoGP).
  static TeamInfo? findTeam(String query, {bool? isMotoGP}) {
    final lower = query.trim().toLowerCase();
    if (lower.isEmpty) return null;

    // 1. Filter pool berdasarkan seri jika parameter isMotoGP diberikan
    final Iterable<TeamInfo> pool;
    if (isMotoGP == true) {
      pool = allTeams.where((t) => t.series == 'motogp');
    } else if (isMotoGP == false) {
      pool = allTeams.where((t) => t.series == 'f1');
    } else {
      pool = allTeams;
    }

    final poolList = pool.toList();

    // 2. Cek kecocokan persis nama penuh dulu
    for (final team in poolList) {
      if (lower == team.name.toLowerCase()) return team;
    }

    // 3. Prioritaskan tim spesifik di dalam seri yang sama
    const specificIds = [
      'f1_racing_bulls',
      'f1_red_bull',
      'motogp_tech3',
      'motogp_ktm_factory',
      'motogp_pramac',
      'motogp_lcr',
      'motogp_gresini',
      'motogp_vr46',
      'motogp_trackhouse',
    ];
    for (final id in specificIds) {
      for (final team in poolList) {
        if (team.id == id && _matches(lower, team)) {
          return team;
        }
      }
    }

    // 4. Cek seluruh sisa pool pada seri yang sama
    for (final team in poolList) {
      if (_matches(lower, team)) return team;
    }
    return null;
  }

  static bool _matches(String lowerQuery, TeamInfo team) {
    final lowerName = team.name.toLowerCase();
    if (lowerQuery == lowerName || lowerQuery.contains(lowerName)) {
      return true;
    }
    for (final alias in team.aliases) {
      if (lowerQuery.contains(alias)) return true;
    }
    return false;
  }
}
