/// Katalog akun sosial media resmi pembalap F1 & MotoGP (aktif 2026 & legenda utama).
class DriverSocialLinks {
  final String? instagram; // tanpa '@'
  final String? x; // Twitter / X handle tanpa '@'
  final String? tiktok; // tanpa '@'
  final String? website; // URL lengkap https://...

  const DriverSocialLinks({
    this.instagram,
    this.x,
    this.tiktok,
    this.website,
  });

  bool get hasAny =>
      (instagram != null && instagram!.isNotEmpty) ||
      (x != null && x!.isNotEmpty) ||
      (tiktok != null && tiktok!.isNotEmpty) ||
      (website != null && website!.isNotEmpty);
}

class DriverSocialCatalog {
  DriverSocialCatalog._();

  static const Map<String, DriverSocialLinks> _byNormalizedName = {
    // ==================== FORMULA 1 (2026 GRID) ====================
    'max verstappen': DriverSocialLinks(
      instagram: 'maxverstappen1',
      x: 'Max33Verstappen',
      website: 'https://www.verstappen.com',
    ),
    'lando norris': DriverSocialLinks(
      instagram: 'landonorris',
      x: 'LandoNorris',
      tiktok: 'landonorris',
      website: 'https://www.landonorris.com',
    ),
    'charles leclerc': DriverSocialLinks(
      instagram: 'charles_leclerc',
      x: 'Charles_Leclerc',
      tiktok: 'charlesleclerc',
      website: 'https://www.charlesleclerc.com',
    ),
    'oscar piastri': DriverSocialLinks(
      instagram: 'oscarpiastri',
      x: 'OscarPiastri',
      tiktok: 'oscarpiastri',
    ),
    'lewis hamilton': DriverSocialLinks(
      instagram: 'lewishamilton',
      x: 'LewisHamilton',
      tiktok: 'lewishamilton',
      website: 'https://www.lewishamilton.com',
    ),
    'george russell': DriverSocialLinks(
      instagram: 'georgerussell63',
      x: 'GeorgeRussell63',
      tiktok: 'georgerussell63',
    ),
    'andrea kimi antonelli': DriverSocialLinks(
      instagram: 'kimi.antonelli',
      x: 'kimi_antonelli',
    ),
    'kimi antonelli': DriverSocialLinks(
      instagram: 'kimi.antonelli',
      x: 'kimi_antonelli',
    ),
    'fernando alonso': DriverSocialLinks(
      instagram: 'fernandoalo_oficial',
      x: 'alo_oficial',
      tiktok: 'fernandoalonso',
    ),
    'carlos sainz': DriverSocialLinks(
      instagram: 'carlossainz55',
      x: 'Carlossainz55',
      website: 'https://www.carlossainz.es',
    ),
    'lance stroll': DriverSocialLinks(
      instagram: 'lance_stroll',
      x: 'lance_stroll',
    ),
    'pierre gasly': DriverSocialLinks(
      instagram: 'pierregasly',
      x: 'PierreGASLY',
      tiktok: 'pierregasly',
    ),
    'alex albon': DriverSocialLinks(
      instagram: 'alex_albon',
      x: 'alex_albon',
      tiktok: 'alex_albon',
    ),
    'alexander albon': DriverSocialLinks(
      instagram: 'alex_albon',
      x: 'alex_albon',
      tiktok: 'alex_albon',
    ),
    'yuki tsunoda': DriverSocialLinks(
      instagram: 'yukitsunoda0511',
      x: 'yukitsunoda07',
    ),
    'liam lawson': DriverSocialLinks(
      instagram: 'liamlawson30',
      x: 'LiamLawson30',
    ),
    'isack hadjar': DriverSocialLinks(
      instagram: 'isackhadjar',
      x: 'Isack_Hadjar',
    ),
    'oliver bearman': DriverSocialLinks(
      instagram: 'olliebearman',
      x: 'OllieBearman',
    ),
    'esteban ocon': DriverSocialLinks(
      instagram: 'estebanocon',
      x: 'OconEsteban',
    ),
    'nico hulkenberg': DriverSocialLinks(
      instagram: 'hulkhulkenberg',
      x: 'HulkHulkenberg',
    ),
    'gabriel bortoleto': DriverSocialLinks(
      instagram: 'gabrielbortoleto_',
      x: 'gabortoleto85',
    ),
    'franco colapinto': DriverSocialLinks(
      instagram: 'francolapinto',
      x: 'FranColapinto',
    ),
    'jack doohan': DriverSocialLinks(
      instagram: 'jackdoohan',
      x: 'jackdoohan33',
    ),
    'sergio perez': DriverSocialLinks(
      instagram: 'schecoperez',
      x: 'SChecoPerez',
    ),
    'valtteri bottas': DriverSocialLinks(
      instagram: 'valtteribottas',
      x: 'ValtteriBottas',
    ),

    // ==================== MOTOGP (2026 GRID) ====================
    'marc marquez': DriverSocialLinks(
      instagram: 'marcmarquez93',
      x: 'marcmarquez93',
      tiktok: 'marcmarquez93',
      website: 'https://www.marcmarquez93.com',
    ),
    'francesco bagnaia': DriverSocialLinks(
      instagram: 'pecco63',
      x: 'PeccoBagnaia',
    ),
    'jorge martin': DriverSocialLinks(
      instagram: '89jorgemartin',
      x: '88jorgemartin',
    ),
    'marco bezzecchi': DriverSocialLinks(
      instagram: 'marcobez72',
      x: 'Marco12_B',
    ),
    'pedro acosta': DriverSocialLinks(
      instagram: '37pedroacosta',
      x: '37_pedroacosta',
      tiktok: '37pedroacosta',
    ),
    'alex marquez': DriverSocialLinks(
      instagram: 'alexmarquez73',
      x: 'alexmarquez73',
    ),
    'fabio quartararo': DriverSocialLinks(
      instagram: 'fabioquartararo20',
      x: 'FabioQ20',
      tiktok: 'fabioquartararo20',
    ),
    'enea bastianini': DriverSocialLinks(
      instagram: 'bestia23',
      x: 'Bestia23',
    ),
    'maverick vinales': DriverSocialLinks(
      instagram: 'maverick12official',
      x: 'mvkoficial12',
    ),
    'brad binder': DriverSocialLinks(
      instagram: 'bradbinder_33',
      x: 'BradBinder_33',
    ),
    'fabio di giannantonio': DriverSocialLinks(
      instagram: 'fabiodiggia49',
      x: 'FabioDiggia49',
    ),
    'franco morbidelli': DriverSocialLinks(
      instagram: 'frankymorbido',
      x: 'FrankyMorbido12',
    ),
    'alex rins': DriverSocialLinks(
      instagram: 'alexrins',
      x: 'Rins42',
    ),
    'jack miller': DriverSocialLinks(
      instagram: 'jackmilleraus',
      x: 'jackmilleraus',
    ),
    'joan mir': DriverSocialLinks(
      instagram: 'joanmir36official',
      x: 'JoanMirOfficial',
    ),
    'luca marini': DriverSocialLinks(
      instagram: 'luca_marini_97',
      x: 'Luca_Marini_97',
    ),
    'johann zarco': DriverSocialLinks(
      instagram: 'johannzarco',
      x: 'JohannZarco1',
    ),
    'ai ogura': DriverSocialLinks(
      instagram: 'aiogura79',
      x: 'AiOgura79',
    ),
    'fermin aldeguer': DriverSocialLinks(
      instagram: 'ferminaldeguer_54',
      x: 'Aldeguer54',
    ),
    'raul fernandez': DriverSocialLinks(
      instagram: '25raulfernandez',
      x: '25RaulFernandez',
    ),
    'diogo moreira': DriverSocialLinks(
      instagram: 'diogomoreira_10',
      x: 'diogomoreira_10',
    ),
    'toprak razgatlioglu': DriverSocialLinks(
      instagram: 'toprak_tr54',
      x: 'toprak_tr54',
    ),
    'toprak razgatlıoglu': DriverSocialLinks(
      instagram: 'toprak_tr54',
      x: 'toprak_tr54',
    ),

    // ==================== ALL 16 LEGENDS (F1 & MOTOGP) ====================
    'valentino rossi': DriverSocialLinks(
      instagram: 'valeyellow46',
      x: 'ValeYellow46',
      website: 'https://www.vr46.com',
    ),
    'giacomo agostini': DriverSocialLinks(
      instagram: 'giacomoagostiniofficial',
      x: 'Ago15Official',
    ),
    'mick doohan': DriverSocialLinks(
      instagram: 'mickdoohan',
      x: 'mickdoohan',
    ),
    'jorge lorenzo': DriverSocialLinks(
      instagram: 'jorgelorenzo99',
      x: 'lorenzo99',
    ),
    'casey stoner': DriverSocialLinks(
      instagram: 'official_cs27',
      x: 'Official_CS27',
    ),
    'dani pedrosa': DriverSocialLinks(
      instagram: '26_danipedrosa',
      x: '26_DaniPedrosa',
    ),
    'kevin schwantz': DriverSocialLinks(
      instagram: 'kevinschwantz34',
      x: 'KevinSchwantz34',
    ),
    'nicky hayden': DriverSocialLinks(
      instagram: 'nicky_hayden',
      x: 'NickyHayden',
    ),
    'sebastian vettel': DriverSocialLinks(
      instagram: 'sebastianvettel',
      website: 'https://www.sebastianvettel.de',
    ),
    'michael schumacher': DriverSocialLinks(
      instagram: 'michaelschumacher',
      x: 'schumacher',
    ),
    'ayrton senna': DriverSocialLinks(
      instagram: 'oficialayrtonsenna',
      x: 'ayrtonsenna',
    ),
    'niki lauda': DriverSocialLinks(
      instagram: 'nikilaudaofficial',
      website: 'https://www.formula1.com',
    ),
    'alain prost': DriverSocialLinks(
      instagram: 'alainprost_official',
      x: 'Prost_official',
    ),
    'juan manuel fangio': DriverSocialLinks(
      instagram: 'museofangio',
      website: 'https://www.museofangio.com',
    ),
    'jim clark': DriverSocialLinks(
      instagram: 'jimclarktrust',
      website: 'https://www.jimclarktrust.com',
    ),
    'jackie stewart': DriverSocialLinks(
      instagram: 'sirjackiestewart',
      x: 'Racedementia',
    ),
  };

  static String _normalize(String raw) {
    return raw
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('à', 'a')
        .replaceAll('ä', 'a')
        .replaceAll('é', 'e')
        .replaceAll('è', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ı', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ö', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('ñ', 'n')
        .replaceAll('ğ', 'g')
        .replaceAll('ş', 's')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Cari sosial media resmi pembalap berdasarkan nama (case-insensitive & bebas aksen).
  static DriverSocialLinks? find(String name) {
    final norm = _normalize(name);
    if (norm.isEmpty) return null;
    final exact = _byNormalizedName[norm];
    if (exact != null) return exact;

    for (final entry in _byNormalizedName.entries) {
      if (norm.contains(entry.key) || entry.key.contains(norm)) {
        return entry.value;
      }
    }
    return null;
  }
}
