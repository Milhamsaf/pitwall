class CircuitInfo {
  final String id;
  final String name;
  final String location;
  final List<String> series; // ['f1'], ['motogp'], or ['f1', 'motogp']
  final String lengthKm;
  final int turns;
  final int laps;
  final String lapRecord;
  final String recordHolder;
  final String characterTag;
  final String description;
  final String wikiTitle;

  const CircuitInfo({
    required this.id,
    required this.name,
    required this.location,
    required this.series,
    required this.lengthKm,
    required this.turns,
    required this.laps,
    required this.lapRecord,
    required this.recordHolder,
    required this.characterTag,
    required this.description,
    this.wikiTitle = '',
  });
}

class CircuitCatalog {
  CircuitCatalog._();

  static const CircuitInfo defaultCircuit = CircuitInfo(
    id: 'default',
    name: 'Grand Prix Circuit',
    location: 'International Venue',
    series: ['f1', 'motogp'],
    lengthKm: '5.120 km',
    turns: 15,
    laps: 55,
    lapRecord: '1:28.450',
    recordHolder: 'Track Record',
    characterTag: 'Balanced Championship Track',
    description:
        'A balanced championship layout combining heavy braking zones, flowing mid-speed sequences, and overtaking opportunities on the main straights.',
  );

  /// Daftar lengkap 24 sirkuit Formula 1 + 15 sirkuit MotoGP (termasuk sirkuit bersama).
  static const Map<String, CircuitInfo> byId = {
    // ==================== FORMULA 1 (24 CIRCUITS) ====================
    'albert_park': CircuitInfo(
      id: 'albert_park',
      name: 'Albert Park Circuit',
      location: 'Melbourne, Australia',
      series: ['f1'],
      lengthKm: '5.278 km',
      turns: 14,
      laps: 58,
      lapRecord: '1:19.813',
      recordHolder: 'C. Leclerc (2024)',
      characterTag: 'Fast Lakeside Street Track',
      description:
          'Semi-permanent parkland layout looping around Albert Park Lake with rapid chicanes and four DRS zones. Concrete walls punish even tiny exits.',
      wikiTitle: 'Albert_Park_Circuit',
    ),
    'bahrain': CircuitInfo(
      id: 'bahrain',
      name: 'Bahrain International Circuit',
      location: 'Sakhir, Bahrain',
      series: ['f1'],
      lengthKm: '5.412 km',
      turns: 15,
      laps: 57,
      lapRecord: '1:31.447',
      recordHolder: 'P. de la Rosa (2005)',
      characterTag: 'Desert Twilight Overtaker',
      description:
          'Abrasive desert tarmac and cooling twilight temperatures test rear traction and tire wear across three heavy braking zones.',
      wikiTitle: 'Bahrain_International_Circuit',
    ),
    'jeddah': CircuitInfo(
      id: 'jeddah',
      name: 'Jeddah Corniche Circuit',
      location: 'Jeddah, Saudi Arabia',
      series: ['f1'],
      lengthKm: '6.174 km',
      turns: 27,
      laps: 50,
      lapRecord: '1:30.734',
      recordHolder: 'L. Hamilton (2021)',
      characterTag: 'Ultra-Fast Night Street Ribbon',
      description:
          'The fastest street circuit in Formula 1 with blind, flat-out coastal sweepers averaging over 250 km/h between unforgiving barriers.',
      wikiTitle: 'Jeddah_Corniche_Circuit',
    ),
    'suzuka': CircuitInfo(
      id: 'suzuka',
      name: 'Suzuka International Racing Course',
      location: 'Suzuka, Japan',
      series: ['f1'],
      lengthKm: '5.807 km',
      turns: 18,
      laps: 53,
      lapRecord: '1:30.983',
      recordHolder: 'L. Hamilton (2019)',
      characterTag: 'Iconic Figure-Eight Flow',
      description:
          'The only figure-eight layout in Formula 1, prized by drivers for the rhythmic S-Curves, Spoon Curve, and fearless 130R.',
      wikiTitle: 'Suzuka_International_Racing_Course',
    ),
    'shanghai': CircuitInfo(
      id: 'shanghai',
      name: 'Shanghai International Circuit',
      location: 'Shanghai, China',
      series: ['f1'],
      lengthKm: '5.451 km',
      turns: 16,
      laps: 56,
      lapRecord: '1:32.238',
      recordHolder: 'M. Schumacher (2004)',
      characterTag: 'Spiral Snail & 1.2 km Straight',
      description:
          'Famous for its tightening Turn 1–2 snail complex that punishes front-left tires, followed by a massive 1.2 km back straight into Turn 14.',
      wikiTitle: 'Shanghai_International_Circuit',
    ),
    'miami': CircuitInfo(
      id: 'miami',
      name: 'Miami International Autodrome',
      location: 'Miami Gardens, USA',
      series: ['f1'],
      lengthKm: '5.412 km',
      turns: 19,
      laps: 57,
      lapRecord: '1:29.708',
      recordHolder: 'M. Verstappen (2023)',
      characterTag: 'Stadium High-Speed & Tight Chicane',
      description:
          'Built around Hard Rock Stadium, pairing fast flowing sweeps and long DRS straights with an ultra-tight uphill Turn 14–15 chicane.',
      wikiTitle: 'Miami_International_Autodrome',
    ),
    'imola': CircuitInfo(
      id: 'imola',
      name: 'Autodromo Enzo e Dino Ferrari',
      location: 'Imola, Italy',
      series: ['f1'],
      lengthKm: '4.909 km',
      turns: 19,
      laps: 63,
      lapRecord: '1:15.484',
      recordHolder: 'L. Hamilton (2020)',
      characterTag: 'Old-School Anti-Clockwise Technical',
      description:
          'Narrow, unforgiving Emilia-Romagna classic where aggressive kerb riding through Acque Minerali and Variante Alta separates the bravest drivers.',
      wikiTitle: 'Imola_Circuit',
    ),
    'monaco': CircuitInfo(
      id: 'monaco',
      name: 'Circuit de Monaco',
      location: 'Monte Carlo, Monaco',
      series: ['f1'],
      lengthKm: '3.337 km',
      turns: 19,
      laps: 78,
      lapRecord: '1:12.909',
      recordHolder: 'L. Hamilton (2021)',
      characterTag: 'Technical Street Circuit',
      description:
          'The ultimate precision test with zero margin for error. Tight barriers, Fairmont Hairpin, and Saturday qualifying dominance define the weekend.',
      wikiTitle: 'Circuit_de_Monaco',
    ),
    'montreal': CircuitInfo(
      id: 'montreal',
      name: 'Circuit Gilles-Villeneuve',
      location: 'Montréal, Canada',
      series: ['f1'],
      lengthKm: '4.361 km',
      turns: 14,
      laps: 70,
      lapRecord: '1:13.078',
      recordHolder: 'V. Bottas (2019)',
      characterTag: 'Stop-Start Island & Wall of Champions',
      description:
          'Heavy braking zones, aggressive kerb hops, and rapid traction exits define this Île Notre-Dame track capped by the infamous Wall of Champions.',
      wikiTitle: 'Circuit_Gilles_Villeneuve',
    ),
    'barcelona': CircuitInfo(
      id: 'barcelona',
      name: 'Circuit de Barcelona-Catalunya',
      location: 'Montmeló, Spain',
      series: ['f1'],
      lengthKm: '4.657 km',
      turns: 14,
      laps: 66,
      lapRecord: '1:16.330',
      recordHolder: 'M. Verstappen (2023)',
      characterTag: 'Ultimate Aero Benchmark',
      description:
          'Long, high-load right-handers like Turn 3 and Turn 9 expose every aerodynamic weakness, making Barcelona the classic engineering yardstick.',
      wikiTitle: 'Circuit_de_Barcelona-Catalunya',
    ),
    'red_bull_ring': CircuitInfo(
      id: 'red_bull_ring',
      name: 'Red Bull Ring',
      location: 'Spielberg, Austria',
      series: ['f1', 'motogp'],
      lengthKm: '4.318 km',
      turns: 10,
      laps: 71,
      lapRecord: '1:05.619',
      recordHolder: 'C. Sainz (2020)',
      characterTag: 'Short Alpine Power Track',
      description:
          'Set in the Styrian hills with just 10 corners, demanding fierce uphill traction and fearless commitment through the fast final sector.',
      wikiTitle: 'Red_Bull_Ring',
    ),
    'silverstone': CircuitInfo(
      id: 'silverstone',
      name: 'Silverstone Circuit',
      location: 'Northamptonshire, UK',
      series: ['f1'],
      lengthKm: '5.891 km',
      turns: 18,
      laps: 52,
      lapRecord: '1:27.097',
      recordHolder: 'M. Verstappen (2020)',
      characterTag: 'High-Speed Aero Flow',
      description:
          'Home of British motorsport, famed for relentless lateral G-forces through Maggotts, Becketts, and Copse where downforce shines.',
      wikiTitle: 'Silverstone_Circuit',
    ),
    'spa': CircuitInfo(
      id: 'spa',
      name: 'Circuit de Spa-Francorchamps',
      location: 'Stavelot, Belgium',
      series: ['f1'],
      lengthKm: '7.004 km',
      turns: 19,
      laps: 44,
      lapRecord: '1:44.701',
      recordHolder: 'S. Pérez (2024)',
      characterTag: 'Elevation & Ardennes Microclimate',
      description:
          'The longest circuit on the F1 calendar, plunging through Eau Rouge and Raidillon with dramatic elevation changes and unpredictable rain.',
      wikiTitle: 'Circuit_de_Spa-Francorchamps',
    ),
    'hungaroring': CircuitInfo(
      id: 'hungaroring',
      name: 'Hungaroring',
      location: 'Mogyoród, Hungary',
      series: ['f1'],
      lengthKm: '4.381 km',
      turns: 14,
      laps: 70,
      lapRecord: '1:16.627',
      recordHolder: 'L. Hamilton (2020)',
      characterTag: 'Twisty High-Downforce Bowl',
      description:
          'Often called "Monaco without the walls," featuring relentless back-to-back corners in summer heat where maximum downforce and qualifying reign.',
      wikiTitle: 'Hungaroring',
    ),
    'zandvoort': CircuitInfo(
      id: 'zandvoort',
      name: 'Circuit Zandvoort',
      location: 'Zandvoort, Netherlands',
      series: ['f1'],
      lengthKm: '4.259 km',
      turns: 14,
      laps: 72,
      lapRecord: '1:11.097',
      recordHolder: 'L. Hamilton (2021)',
      characterTag: 'Banked Coastal Rollercoaster',
      description:
          'Nestled in Dutch sand dunes with steep 18-degree banking at Hugenholtzbocht and Arie Luyendykbocht, rewarding rhythm and bravery.',
      wikiTitle: 'Circuit_Zandvoort',
    ),
    'monza': CircuitInfo(
      id: 'monza',
      name: 'Autodromo Nazionale Monza',
      location: 'Monza, Italy',
      series: ['f1'],
      lengthKm: '5.793 km',
      turns: 11,
      laps: 53,
      lapRecord: '1:21.046',
      recordHolder: 'R. Barrichello (2004)',
      characterTag: 'High-Speed Slipstream',
      description:
          'The Temple of Speed features ultra-low downforce wings, flat-out straights above 350 km/h, heavy chicane braking, and dramatic slipstreams.',
      wikiTitle: 'Monza_Circuit',
    ),
    'baku': CircuitInfo(
      id: 'baku',
      name: 'Baku City Circuit',
      location: 'Baku, Azerbaijan',
      series: ['f1'],
      lengthKm: '6.003 km',
      turns: 20,
      laps: 51,
      lapRecord: '1:43.009',
      recordHolder: 'C. Leclerc (2019)',
      characterTag: 'Castle Bottleneck & 2.2 km Straight',
      description:
          'Unites the ultra-narrow medieval Old City castle climb with a 2.2 km flat-out blast along the Caspian Sea promenade.',
      wikiTitle: 'Baku_City_Circuit',
    ),
    'singapore': CircuitInfo(
      id: 'singapore',
      name: 'Marina Bay Street Circuit',
      location: 'Marina Bay, Singapore',
      series: ['f1'],
      lengthKm: '4.940 km',
      turns: 19,
      laps: 62,
      lapRecord: '1:34.486',
      recordHolder: 'D. Ricciardo (2024)',
      characterTag: 'Humid Night Street Endurance',
      description:
          'Physically grueling floodlit night race over bumpy city asphalt where tropical humidity and frequent Safety Cars test stamina and strategy.',
      wikiTitle: 'Marina_Bay_Street_Circuit',
    ),
    'cota': CircuitInfo(
      id: 'cota',
      name: 'Circuit of the Americas',
      location: 'Austin, USA',
      series: ['f1'],
      lengthKm: '5.513 km',
      turns: 20,
      laps: 56,
      lapRecord: '1:36.169',
      recordHolder: 'C. Leclerc (2019)',
      characterTag: 'Steep Turn 1 Climb & Esses',
      description:
          'Defined by its steep uphill charge into Turn 1, sweeping high-speed esses, and bumpy heavy braking zones that invite bold overtakes.',
      wikiTitle: 'Circuit_of_the_Americas',
    ),
    'mexico': CircuitInfo(
      id: 'mexico',
      name: 'Autódromo Hermanos Rodríguez',
      location: 'Mexico City, Mexico',
      series: ['f1'],
      lengthKm: '4.304 km',
      turns: 17,
      laps: 71,
      lapRecord: '1:17.774',
      recordHolder: 'V. Bottas (2021)',
      characterTag: 'High-Altitude Thin-Air Speed',
      description:
          'Sitting 2,200 m above sea level, thin air pushes cooling and turbochargers to the limit before cars thread through the roaring Foro Sol stadium.',
      wikiTitle: 'Aut%C3%B3dromo_Hermanos_Rodr%C3%ADguez',
    ),
    'interlagos': CircuitInfo(
      id: 'interlagos',
      name: 'Autódromo José Carlos Pace',
      location: 'São Paulo, Brazil',
      series: ['f1'],
      lengthKm: '4.309 km',
      turns: 15,
      laps: 71,
      lapRecord: '1:10.540',
      recordHolder: 'V. Bottas (2018)',
      characterTag: 'Anti-Clockwise Classic',
      description:
          'Short, punchy, and steeped in drama. The Senna S, sweeping uphill finish, and sudden tropical showers routinely produce classic races.',
      wikiTitle: 'Interlagos_Circuit',
    ),
    'las_vegas': CircuitInfo(
      id: 'las_vegas',
      name: 'Las Vegas Strip Circuit',
      location: 'Las Vegas, USA',
      series: ['f1'],
      lengthKm: '6.201 km',
      turns: 17,
      laps: 50,
      lapRecord: '1:34.876',
      recordHolder: 'L. Norris (2024)',
      characterTag: 'Cold Desert Night Slipstream',
      description:
          'Blistering 1.9 km blast down Las Vegas Boulevard in chilly desert night air, creating low-grip braking zones and relentless DRS overtaking.',
      wikiTitle: 'Las_Vegas_Strip_Circuit',
    ),
    'lusail': CircuitInfo(
      id: 'lusail',
      name: 'Lusail International Circuit',
      location: 'Lusail, Qatar',
      series: ['f1', 'motogp'],
      lengthKm: '5.419 km',
      turns: 16,
      laps: 57,
      lapRecord: '1:22.384',
      recordHolder: 'L. Norris (2024)',
      characterTag: 'Floodlit High-Speed Sweeper',
      description:
          'Combines a 1 km main straight with relentless medium-to-high-speed right-handers under dramatic desert floodlights.',
      wikiTitle: 'Lusail_International_Circuit',
    ),
    'yas_marina': CircuitInfo(
      id: 'yas_marina',
      name: 'Yas Marina Circuit',
      location: 'Abu Dhabi, UAE',
      series: ['f1'],
      lengthKm: '5.281 km',
      turns: 16,
      laps: 58,
      lapRecord: '1:25.637',
      recordHolder: 'K. Magnussen (2024)',
      characterTag: 'Twilight Finale & Marina Flow',
      description:
          'Transitions from golden sunset to floodlit night, pairing twin long DRS back straights with a fast banked Turn 9 and technical hotel sector.',
      wikiTitle: 'Yas_Marina_Circuit',
    ),

    // ==================== MOTOGP (15 CIRCUITS; 2 SHARED ABOVE) ====================
    'buriram': CircuitInfo(
      id: 'buriram',
      name: "Chang Int'l Circuit",
      location: 'Buriram, Thailand',
      series: ['motogp'],
      lengthKm: '4.554 km',
      turns: 12,
      laps: 26,
      lapRecord: '1:28.700',
      recordHolder: 'F. Bagnaia (2024)',
      characterTag: 'Hard Braking & Last-Corner Duels',
      description:
          'Long full-throttle straights linked by heavy braking hairpins and flowing mid-sector bends, famous for dramatic final-corner MotoGP passes.',
      wikiTitle: 'Chang_International_Circuit',
    ),
    'termas': CircuitInfo(
      id: 'termas',
      name: 'Autódromo Termas de Río Hondo',
      location: 'Santiago del Estero, Argentina',
      series: ['motogp'],
      lengthKm: '4.806 km',
      turns: 14,
      laps: 25,
      lapRecord: '1:37.683',
      recordHolder: 'M. Márquez (2014)',
      characterTag: 'Fast Sweeping South American Flow',
      description:
          'Wide, fast, and abrasive with a 1 km back straight into a heavy Turn 5 hairpin, rewarding late braking and smooth rear-tire preservation.',
      wikiTitle: 'Aut%C3%B3dromo_Termas_de_R%C3%ADo_Hondo',
    ),
    'jerez': CircuitInfo(
      id: 'jerez',
      name: 'Circuito de Jerez-Ángel Nieto',
      location: 'Jerez de la Frontera, Spain',
      series: ['motogp'],
      lengthKm: '4.423 km',
      turns: 13,
      laps: 25,
      lapRecord: '1:36.025',
      recordHolder: 'F. Bagnaia (2024)',
      characterTag: 'Andalusian MotoGP Arena',
      description:
          'Tight, passionate, and unforgiving. Fast right-hand sweepers lead into the iconic Jorge Lorenzo hairpin where last-lap block passes decide wins.',
      wikiTitle: 'Circuito_de_Jerez',
    ),
    'le_mans': CircuitInfo(
      id: 'le_mans',
      name: 'Circuit Bugatti (Le Mans)',
      location: 'Le Mans, France',
      series: ['motogp'],
      lengthKm: '4.185 km',
      turns: 14,
      laps: 27,
      lapRecord: '1:29.919',
      recordHolder: 'J. Martín (2024)',
      characterTag: 'Stop-and-Go Braking Classic',
      description:
          'Compact French circuit dominated by first-gear chicanes and late braking into the Dunlop chicane, placing huge emphasis on front-end stability.',
      wikiTitle: 'Bugatti_Circuit',
    ),
    'mugello': CircuitInfo(
      id: 'mugello',
      name: 'Autodromo Internazionale del Mugello',
      location: 'Scarperia, Italy',
      series: ['motogp'],
      lengthKm: '5.245 km',
      turns: 15,
      laps: 23,
      lapRecord: '1:44.504',
      recordHolder: 'F. Bagnaia (2024)',
      characterTag: 'Tuscan Speed & Chicanes',
      description:
          'A jewel of MotoGP with a cresting 1.14 km straight past 360 km/h, sweeping Arrabbiata uphill rights, and rapid direction-change chicanes.',
      wikiTitle: 'Mugello_Circuit',
    ),
    'assen': CircuitInfo(
      id: 'assen',
      name: 'TT Circuit Assen',
      location: 'Assen, Netherlands',
      series: ['motogp'],
      lengthKm: '4.542 km',
      turns: 18,
      laps: 26,
      lapRecord: '1:30.540',
      recordHolder: 'F. Bagnaia (2024)',
      characterTag: 'Cathedral of Speed',
      description:
          'Fast banked corners, flowing cambers, and the iconic Geert Timmer final chicane make Assen the purest test of motorcycle corner speed.',
      wikiTitle: 'TT_Circuit_Assen',
    ),
    'sachsenring': CircuitInfo(
      id: 'sachsenring',
      name: 'Sachsenring',
      location: 'Hohenstein-Ernstthal, Germany',
      series: ['motogp'],
      lengthKm: '3.671 km',
      turns: 13,
      laps: 30,
      lapRecord: '1:19.423',
      recordHolder: 'J. Martín (2024)',
      characterTag: 'Anti-Clockwise Left-Hand Waterfall',
      description:
          'Tight, relentless, and asymmetric with 10 left-handers and the blind downhill Waterfall right-hander that punishes cold right-side rubber.',
      wikiTitle: 'Sachsenring',
    ),
    'misano': CircuitInfo(
      id: 'misano',
      name: 'Misano World Circuit Marco Simoncelli',
      location: 'Misano Adriatico, Italy',
      series: ['motogp'],
      lengthKm: '4.226 km',
      turns: 16,
      laps: 27,
      lapRecord: '1:30.031',
      recordHolder: 'F. Bagnaia (2024)',
      characterTag: 'Technical Stop-and-Flow',
      description:
          'Flat, high-grip Adriatic circuit blending hard braking hairpins with the ultra-fast Curvone right-hander where front confidence rules.',
      wikiTitle: 'Misano_World_Circuit_Marco_Simoncelli',
    ),
    'mandalika': CircuitInfo(
      id: 'mandalika',
      name: 'Pertamina Mandalika Circuit',
      location: 'Lombok, Indonesia',
      series: ['motogp'],
      lengthKm: '4.301 km',
      turns: 17,
      laps: 27,
      lapRecord: '1:29.088',
      recordHolder: 'J. Martín (2024)',
      characterTag: 'Coastal Flowing Sweeper',
      description:
          'Set along the southern coast of Lombok, rewarding high corner speed, rapid direction changes, and tire temperature management in tropical heat.',
      wikiTitle: 'Pertamina_Mandalika_International_Street_Circuit',
    ),
    'motegi': CircuitInfo(
      id: 'motegi',
      name: 'Mobility Resort Motegi',
      location: 'Motegi, Japan',
      series: ['motogp'],
      lengthKm: '4.801 km',
      turns: 14,
      laps: 24,
      lapRecord: '1:43.018',
      recordHolder: 'P. Acosta (2024)',
      characterTag: 'Ultimate Hard-Braking Test',
      description:
          'Point-and-squirt Japanese layout with repeated 300-to-80 km/h braking zones, including the steep downhill approach to the 90-Degree Corner.',
      wikiTitle: 'Mobility_Resort_Motegi',
    ),
    'phillip_island': CircuitInfo(
      id: 'phillip_island',
      name: 'Phillip Island Grand Prix Circuit',
      location: 'Victoria, Australia',
      series: ['motogp'],
      lengthKm: '4.448 km',
      turns: 12,
      laps: 27,
      lapRecord: '1:27.246',
      recordHolder: 'J. Martín (2023)',
      characterTag: 'Oceanic High-Speed Classic',
      description:
          'Perched above Bass Strait with sweeping left-handers like Stoner Corner and Doohan Corner, rewarding fearless throttle control.',
      wikiTitle: 'Phillip_Island_Grand_Prix_Circuit',
    ),
    'sepang': CircuitInfo(
      id: 'sepang',
      name: 'Petronas Sepang International Circuit',
      location: 'Selangor, Malaysia',
      series: ['motogp'],
      lengthKm: '5.543 km',
      turns: 15,
      laps: 20,
      lapRecord: '1:56.337',
      recordHolder: 'F. Bagnaia (2024)',
      characterTag: 'Wide Tropical Twin-Straight',
      description:
          'Wide sweeping hairpins and twin back-to-back straights allow multiple racing lines in intense Malaysian heat and humidity.',
      wikiTitle: 'Sepang_International_Circuit',
    ),
    'valencia': CircuitInfo(
      id: 'valencia',
      name: 'Circuit Ricardo Tormo',
      location: 'Cheste, Valencia, Spain',
      series: ['motogp'],
      lengthKm: '4.005 km',
      turns: 14,
      laps: 27,
      lapRecord: '1:28.931',
      recordHolder: 'M. Viñales (2023)',
      characterTag: 'Anti-Clockwise Stadium Finale',
      description:
          'Compact amphitheater layout where spectators see almost the entire track, packed with tight left-handers and tense title-deciding duels.',
      wikiTitle: 'Circuit_Ricardo_Tormo',
    ),
  };

  static List<CircuitInfo> forSeries(String seriesKey) {
    final norm = seriesKey.toLowerCase();
    return byId.values.where((c) => c.series.contains(norm)).toList();
  }

  /// Pencocokan fleksibel & case-insensitive berdasarkan nama sirkuit, kota, atau nama GP.
  static CircuitInfo resolve(String query) {
    final lower = query.toLowerCase();
    if (lower.contains('albert park') ||
        lower.contains('melbourne') ||
        lower.contains('australian')) {
      return byId['albert_park']!;
    }
    if (lower.contains('bahrain') || lower.contains('sakhir')) {
      return byId['bahrain']!;
    }
    if (lower.contains('jeddah') || lower.contains('saudi')) {
      return byId['jeddah']!;
    }
    if (lower.contains('suzuka') || lower.contains('japanese')) {
      return byId['suzuka']!;
    }
    if (lower.contains('shanghai') || lower.contains('chinese')) {
      return byId['shanghai']!;
    }
    if (lower.contains('miami')) return byId['miami']!;
    if (lower.contains('imola') || lower.contains('emilia')) {
      return byId['imola']!;
    }
    if (lower.contains('monaco') || lower.contains('monte carlo')) {
      return byId['monaco']!;
    }
    if (lower.contains('montreal') ||
        lower.contains('montréal') ||
        lower.contains('villeneuve') ||
        lower.contains('canadian')) {
      return byId['montreal']!;
    }
    if (lower.contains('barcelona') ||
        lower.contains('catalunya') ||
        lower.contains('montmel')) {
      return byId['barcelona']!;
    }
    if (lower.contains('red bull ring') ||
        lower.contains('spielberg') ||
        lower.contains('austria')) {
      return byId['red_bull_ring']!;
    }
    if (lower.contains('silverstone') || lower.contains('british')) {
      return byId['silverstone']!;
    }
    if (lower.contains('spa') || lower.contains('belgian')) {
      return byId['spa']!;
    }
    if (lower.contains('hungaroring') || lower.contains('hungarian')) {
      return byId['hungaroring']!;
    }
    if (lower.contains('zandvoort')) return byId['zandvoort']!;
    if (lower.contains('monza')) return byId['monza']!;
    if (lower.contains('baku') || lower.contains('azerbaijan')) {
      return byId['baku']!;
    }
    if (lower.contains('singapore') || lower.contains('marina bay')) {
      return byId['singapore']!;
    }
    if (lower.contains('americas') ||
        lower.contains('austin') ||
        lower.contains('cota')) {
      return byId['cota']!;
    }
    if (lower.contains('mexico') || lower.contains('hermanos')) {
      return byId['mexico']!;
    }
    if (lower.contains('interlagos') ||
        lower.contains('carlos pace') ||
        lower.contains('são paulo') ||
        lower.contains('sao paulo')) {
      return byId['interlagos']!;
    }
    if (lower.contains('las vegas') || lower.contains('vegas')) {
      return byId['las_vegas']!;
    }
    if (lower.contains('lusail') || lower.contains('qatar')) {
      return byId['lusail']!;
    }
    if (lower.contains('yas marina') || lower.contains('abu dhabi')) {
      return byId['yas_marina']!;
    }
    // MotoGP circuits
    if (lower.contains('buriram') ||
        lower.contains('chang') ||
        lower.contains('thailand')) {
      return byId['buriram']!;
    }
    if (lower.contains('termas') ||
        lower.contains('hondo') ||
        lower.contains('argentin')) {
      return byId['termas']!;
    }
    if (lower.contains('jerez') || lower.contains('spanish')) {
      return byId['jerez']!;
    }
    if (lower.contains('le mans') ||
        lower.contains('bugatti') ||
        lower.contains('french')) {
      return byId['le_mans']!;
    }
    if (lower.contains('mugello') || lower.contains('italian')) {
      return byId['mugello']!;
    }
    if (lower.contains('assen') || lower.contains('dutch')) {
      return byId['assen']!;
    }
    if (lower.contains('sachsenring') || lower.contains('german')) {
      return byId['sachsenring']!;
    }
    if (lower.contains('misano') || lower.contains('san marino')) {
      return byId['misano']!;
    }
    if (lower.contains('mandalika') ||
        lower.contains('lombok') ||
        lower.contains('indonesia')) {
      return byId['mandalika']!;
    }
    if (lower.contains('motegi')) return byId['motegi']!;
    if (lower.contains('phillip island')) return byId['phillip_island']!;
    if (lower.contains('sepang') || lower.contains('malaysia')) {
      return byId['sepang']!;
    }
    if (lower.contains('valencia') || lower.contains('ricardo tormo')) {
      return byId['valencia']!;
    }

    return CircuitInfo(
      id: 'default',
      name: query.isNotEmpty ? query : defaultCircuit.name,
      location: defaultCircuit.location,
      series: defaultCircuit.series,
      lengthKm: defaultCircuit.lengthKm,
      turns: defaultCircuit.turns,
      laps: defaultCircuit.laps,
      lapRecord: defaultCircuit.lapRecord,
      recordHolder: defaultCircuit.recordHolder,
      characterTag: defaultCircuit.characterTag,
      description: defaultCircuit.description,
    );
  }
}
