/// Data biodata lengkap untuk seluruh grid F1 & MotoGP aktif,
/// ditambah helper pemformatan tanggal lahir & umur (juga dipakai untuk
/// data `dateOfBirth` langsung dari Jolpica API bagi rookie/reserve baru).
class DriverBiodata {
  final String dateOfBirth; // ISO 'YYYY-MM-DD'
  final String placeOfBirth;
  final String debutYear;
  final String countryCode; // ISO-2 lowercase untuk CountryFlag

  const DriverBiodata({
    required this.dateOfBirth,
    required this.placeOfBirth,
    required this.debutYear,
    required this.countryCode,
  });
}

class DriverBiodataCatalog {
  DriverBiodataCatalog._();

  static const Map<String, DriverBiodata> _byNormalizedName = {
    // ==================== FORMULA 1 (23 DRIVERS) ====================
    'verstappen': DriverBiodata(
      dateOfBirth: '1997-09-30',
      placeOfBirth: 'Hasselt, Belgia',
      debutYear: '2015',
      countryCode: 'nl',
    ),
    'norris': DriverBiodata(
      dateOfBirth: '1999-11-13',
      placeOfBirth: 'Bristol, Inggris',
      debutYear: '2019',
      countryCode: 'gb',
    ),
    'leclerc': DriverBiodata(
      dateOfBirth: '1997-10-16',
      placeOfBirth: 'Monte Carlo, Monako',
      debutYear: '2018',
      countryCode: 'mc',
    ),
    'piastri': DriverBiodata(
      dateOfBirth: '2001-04-06',
      placeOfBirth: 'Melbourne, Australia',
      debutYear: '2023',
      countryCode: 'au',
    ),
    'sainz': DriverBiodata(
      dateOfBirth: '1994-09-01',
      placeOfBirth: 'Madrid, Spanyol',
      debutYear: '2015',
      countryCode: 'es',
    ),
    'russell': DriverBiodata(
      dateOfBirth: '1998-02-15',
      placeOfBirth: 'King\'s Lynn, Inggris',
      debutYear: '2019',
      countryCode: 'gb',
    ),
    'hamilton': DriverBiodata(
      dateOfBirth: '1985-01-07',
      placeOfBirth: 'Stevenage, Inggris',
      debutYear: '2007',
      countryCode: 'gb',
    ),
    'antonelli': DriverBiodata(
      dateOfBirth: '2006-08-25',
      placeOfBirth: 'Bologna, Italia',
      debutYear: '2025',
      countryCode: 'it',
    ),
    'alonso': DriverBiodata(
      dateOfBirth: '1981-07-29',
      placeOfBirth: 'Oviedo, Spanyol',
      debutYear: '2001',
      countryCode: 'es',
    ),
    'stroll': DriverBiodata(
      dateOfBirth: '1998-10-29',
      placeOfBirth: 'Montréal, Kanada',
      debutYear: '2017',
      countryCode: 'ca',
    ),
    'gasly': DriverBiodata(
      dateOfBirth: '1996-02-07',
      placeOfBirth: 'Rouen, Prancis',
      debutYear: '2017',
      countryCode: 'fr',
    ),
    'doohan': DriverBiodata(
      dateOfBirth: '2003-01-20',
      placeOfBirth: 'Gold Coast, Australia',
      debutYear: '2024',
      countryCode: 'au',
    ),
    'colapinto': DriverBiodata(
      dateOfBirth: '2003-05-27',
      placeOfBirth: 'Pilar, Argentina',
      debutYear: '2024',
      countryCode: 'ar',
    ),
    'tsunoda': DriverBiodata(
      dateOfBirth: '2000-05-11',
      placeOfBirth: 'Sagamihara, Jepang',
      debutYear: '2021',
      countryCode: 'jp',
    ),
    'lawson': DriverBiodata(
      dateOfBirth: '2002-02-11',
      placeOfBirth: 'Hastings, Selandia Baru',
      debutYear: '2023',
      countryCode: 'nz',
    ),
    'hadjar': DriverBiodata(
      dateOfBirth: '2004-09-28',
      placeOfBirth: 'Paris, Prancis',
      debutYear: '2025',
      countryCode: 'fr',
    ),
    'albon': DriverBiodata(
      dateOfBirth: '1996-03-23',
      placeOfBirth: 'London, Inggris',
      debutYear: '2019',
      countryCode: 'th',
    ),
    'bearman': DriverBiodata(
      dateOfBirth: '2005-05-08',
      placeOfBirth: 'Chelmsford, Inggris',
      debutYear: '2024',
      countryCode: 'gb',
    ),
    'ocon': DriverBiodata(
      dateOfBirth: '1996-09-17',
      placeOfBirth: 'Évreux, Prancis',
      debutYear: '2016',
      countryCode: 'fr',
    ),
    'hulkenberg': DriverBiodata(
      dateOfBirth: '1987-08-19',
      placeOfBirth: 'Emmerich am Rhein, Jerman',
      debutYear: '2010',
      countryCode: 'de',
    ),
    'hülkenberg': DriverBiodata(
      dateOfBirth: '1987-08-19',
      placeOfBirth: 'Emmerich am Rhein, Jerman',
      debutYear: '2010',
      countryCode: 'de',
    ),
    'bortoleto': DriverBiodata(
      dateOfBirth: '2004-10-14',
      placeOfBirth: 'São Paulo, Brasil',
      debutYear: '2025',
      countryCode: 'br',
    ),
    'perez': DriverBiodata(
      dateOfBirth: '1990-01-26',
      placeOfBirth: 'Guadalajara, Meksiko',
      debutYear: '2011',
      countryCode: 'mx',
    ),
    'pérez': DriverBiodata(
      dateOfBirth: '1990-01-26',
      placeOfBirth: 'Guadalajara, Meksiko',
      debutYear: '2011',
      countryCode: 'mx',
    ),
    'bottas': DriverBiodata(
      dateOfBirth: '1989-08-28',
      placeOfBirth: 'Nastola, Finlandia',
      debutYear: '2013',
      countryCode: 'fi',
    ),

    // ==================== MOTOGP (22 RIDERS) ====================
    'marc marquez': DriverBiodata(
      dateOfBirth: '1993-02-17',
      placeOfBirth: 'Cervera, Spanyol',
      debutYear: '2013',
      countryCode: 'es',
    ),
    'marc márquez': DriverBiodata(
      dateOfBirth: '1993-02-17',
      placeOfBirth: 'Cervera, Spanyol',
      debutYear: '2013',
      countryCode: 'es',
    ),
    'bagnaia': DriverBiodata(
      dateOfBirth: '1997-01-14',
      placeOfBirth: 'Turin, Italia',
      debutYear: '2019',
      countryCode: 'it',
    ),
    'martin': DriverBiodata(
      dateOfBirth: '1998-01-29',
      placeOfBirth: 'Madrid, Spanyol',
      debutYear: '2021',
      countryCode: 'es',
    ),
    'martín': DriverBiodata(
      dateOfBirth: '1998-01-29',
      placeOfBirth: 'Madrid, Spanyol',
      debutYear: '2021',
      countryCode: 'es',
    ),
    'acosta': DriverBiodata(
      dateOfBirth: '2004-05-25',
      placeOfBirth: 'Mazarrón, Spanyol',
      debutYear: '2024',
      countryCode: 'es',
    ),
    'alex marquez': DriverBiodata(
      dateOfBirth: '1996-04-23',
      placeOfBirth: 'Cervera, Spanyol',
      debutYear: '2020',
      countryCode: 'es',
    ),
    'álex márquez': DriverBiodata(
      dateOfBirth: '1996-04-23',
      placeOfBirth: 'Cervera, Spanyol',
      debutYear: '2020',
      countryCode: 'es',
    ),
    'morbidelli': DriverBiodata(
      dateOfBirth: '1994-12-04',
      placeOfBirth: 'Roma, Italia',
      debutYear: '2018',
      countryCode: 'it',
    ),
    'di giannantonio': DriverBiodata(
      dateOfBirth: '1998-10-10',
      placeOfBirth: 'Roma, Italia',
      debutYear: '2022',
      countryCode: 'it',
    ),
    'bezzecchi': DriverBiodata(
      dateOfBirth: '1998-11-12',
      placeOfBirth: 'Rimini, Italia',
      debutYear: '2022',
      countryCode: 'it',
    ),
    'bastianini': DriverBiodata(
      dateOfBirth: '1997-12-30',
      placeOfBirth: 'Rimini, Italia',
      debutYear: '2021',
      countryCode: 'it',
    ),
    'vinales': DriverBiodata(
      dateOfBirth: '1995-01-12',
      placeOfBirth: 'Figueres, Spanyol',
      debutYear: '2015',
      countryCode: 'es',
    ),
    'viñales': DriverBiodata(
      dateOfBirth: '1995-01-12',
      placeOfBirth: 'Figueres, Spanyol',
      debutYear: '2015',
      countryCode: 'es',
    ),
    'binder': DriverBiodata(
      dateOfBirth: '1995-08-11',
      placeOfBirth: 'Potchefstroom, Afrika Selatan',
      debutYear: '2020',
      countryCode: 'za',
    ),
    'quartararo': DriverBiodata(
      dateOfBirth: '1999-04-20',
      placeOfBirth: 'Nice, Prancis',
      debutYear: '2019',
      countryCode: 'fr',
    ),
    'rins': DriverBiodata(
      dateOfBirth: '1995-12-08',
      placeOfBirth: 'Barcelona, Spanyol',
      debutYear: '2017',
      countryCode: 'es',
    ),
    'miller': DriverBiodata(
      dateOfBirth: '1995-01-18',
      placeOfBirth: 'Townsville, Australia',
      debutYear: '2015',
      countryCode: 'au',
    ),
    'oliveira': DriverBiodata(
      dateOfBirth: '1995-01-04',
      placeOfBirth: 'Pragal, Portugal',
      debutYear: '2019',
      countryCode: 'pt',
    ),
    'mir': DriverBiodata(
      dateOfBirth: '1997-09-01',
      placeOfBirth: 'Palma de Mallorca, Spanyol',
      debutYear: '2019',
      countryCode: 'es',
    ),
    'marini': DriverBiodata(
      dateOfBirth: '1997-08-10',
      placeOfBirth: 'Urbino, Italia',
      debutYear: '2021',
      countryCode: 'it',
    ),
    'zarco': DriverBiodata(
      dateOfBirth: '1990-07-16',
      placeOfBirth: 'Cannes, Prancis',
      debutYear: '2017',
      countryCode: 'fr',
    ),
    'ogura': DriverBiodata(
      dateOfBirth: '2001-01-26',
      placeOfBirth: 'Kiyose, Jepang',
      debutYear: '2025',
      countryCode: 'jp',
    ),
    'aldeguer': DriverBiodata(
      dateOfBirth: '2005-04-05',
      placeOfBirth: 'La Ñora, Spanyol',
      debutYear: '2025',
      countryCode: 'es',
    ),
    'chantra': DriverBiodata(
      dateOfBirth: '1998-12-15',
      placeOfBirth: 'Chonburi, Thailand',
      debutYear: '2025',
      countryCode: 'th',
    ),
    'diogo moreira': DriverBiodata(
      dateOfBirth: '2004-04-23',
      placeOfBirth: 'São Paulo, Brasil',
      debutYear: '2026',
      countryCode: 'br',
    ),
    'moreira': DriverBiodata(
      dateOfBirth: '2004-04-23',
      placeOfBirth: 'São Paulo, Brasil',
      debutYear: '2026',
      countryCode: 'br',
    ),
    'razgatlioglu': DriverBiodata(
      dateOfBirth: '1996-10-16',
      placeOfBirth: 'Alanya, Turki',
      debutYear: '2026',
      countryCode: 'tr',
    ),
    'razgatlıoğlu': DriverBiodata(
      dateOfBirth: '1996-10-16',
      placeOfBirth: 'Alanya, Turki',
      debutYear: '2026',
      countryCode: 'tr',
    ),
    'toprak': DriverBiodata(
      dateOfBirth: '1996-10-16',
      placeOfBirth: 'Alanya, Turki',
      debutYear: '2026',
      countryCode: 'tr',
    ),
    'fernandez': DriverBiodata(
      dateOfBirth: '2000-10-23',
      placeOfBirth: 'Madrid, Spanyol',
      debutYear: '2022',
      countryCode: 'es',
    ),
    'fernández': DriverBiodata(
      dateOfBirth: '2000-10-23',
      placeOfBirth: 'Madrid, Spanyol',
      debutYear: '2022',
      countryCode: 'es',
    ),
  };

  static DriverBiodata? find(String name) {
    final lower = name.trim().toLowerCase();
    if (lower.isEmpty) return null;

    // Cek kecocokan spesifik nama lengkap dulu (mis. Marc vs Alex Marquez)
    for (final entry in _byNormalizedName.entries) {
      if (lower.contains(entry.key)) {
        return entry.value;
      }
    }
    return null;
  }

  /// Memformat tanggal ISO `'YYYY-MM-DD'` menjadi `'7 Jan 1985 (41 th)'`.
  static String formatDobWithAge(String? isoDob) {
    if (isoDob == null || isoDob.trim().isEmpty) return '—';
    final parsed = DateTime.tryParse(isoDob.trim());
    if (parsed == null) return isoDob;

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final now = DateTime.now();
    var age = now.year - parsed.year;
    if (now.month < parsed.month ||
        (now.month == parsed.month && now.day < parsed.day)) {
      age--;
    }
    return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year} ($age th)';
  }

  /// Memetakan demonym kewarganegaraan Jolpica (mis. `"British"`, `"Dutch"`, `"Brazilian"`)
  /// ke kode ISO-2 untuk `CountryFlag`.
  static String? iso2FromNationality(String? nationality) {
    if (nationality == null || nationality.trim().isEmpty) return null;
    final lower = nationality.trim().toLowerCase();
    const map = {
      'british': 'gb',
      'inggris': 'gb',
      'dutch': 'nl',
      'belanda': 'nl',
      'monegasque': 'mc',
      'monako': 'mc',
      'australian': 'au',
      'australia': 'au',
      'spanish': 'es',
      'spanyol': 'es',
      'italian': 'it',
      'italia': 'it',
      'french': 'fr',
      'prancis': 'fr',
      'german': 'de',
      'jerman': 'de',
      'japanese': 'jp',
      'jepang': 'jp',
      'thai': 'th',
      'thailand': 'th',
      'canadian': 'ca',
      'kanada': 'ca',
      'mexican': 'mx',
      'meksiko': 'mx',
      'brazilian': 'br',
      'brasil': 'br',
      'argentine': 'ar',
      'argentina': 'ar',
      'new zealander': 'nz',
      'selandia baru': 'nz',
      'finnish': 'fi',
      'finlandia': 'fi',
      'american': 'us',
      'south african': 'za',
      'afrika selatan': 'za',
      'portuguese': 'pt',
      'portugal': 'pt',
      'turkish': 'tr',
      'turki': 'tr',
      'turkey': 'tr',
      'indonesian': 'id',
      'indonesia': 'id',
      'swiss': 'ch',
      'danish': 'dk',
      'chinese': 'cn',
      'austrian': 'at',
      'belgian': 'be',
    };
    for (final e in map.entries) {
      if (lower.contains(e.key)) return e.value;
    }
    return null;
  }
}
