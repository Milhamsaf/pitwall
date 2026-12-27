class DriverCharacterProfile {
  final String name;
  final String code;
  final String number;
  final String nationality;
  final String series; // 'f1' or 'motogp'
  final String nickname;
  final List<String> styleTags;
  final String bio;
  final String wikiTitle;

  const DriverCharacterProfile({
    required this.name,
    required this.code,
    required this.number,
    required this.nationality,
    required this.series,
    required this.nickname,
    required this.styleTags,
    required this.bio,
    required this.wikiTitle,
  });

  String get drivingStyle => styleTags.join(' • ');
}

class MotorsportLegend {
  final String id;
  final String name;
  final String series; // 'f1' or 'motogp'
  final String era;
  final int titles;
  final int wins;
  final String iconicTeam;
  final String nickname;
  final List<String> styleTags;
  final String bio;
  final String wikiTitle;
  final int accentColorValue;

  const MotorsportLegend({
    required this.id,
    required this.name,
    required this.series,
    required this.era,
    required this.titles,
    required this.wins,
    required this.iconicTeam,
    required this.nickname,
    required this.styleTags,
    required this.bio,
    required this.wikiTitle,
    required this.accentColorValue,
  });

  String get drivingStyle => styleTags.join(' • ');
}

class MotorsportProfiles {
  MotorsportProfiles._();

  // ==================== ACTIVE F1 & MOTOGP PROFILES ====================

  static const List<DriverCharacterProfile> activeDrivers = [
    // Formula 1
    DriverCharacterProfile(
      name: 'Max Verstappen',
      code: 'VER',
      number: '1',
      nationality: 'Netherlands',
      series: 'f1',
      nickname: 'Super Max',
      styleTags: ['Front-End Precision', 'Late-Braker', 'Rain Master'],
      bio:
          'Thrives on a razor-sharp front axle and late trail-braking. Known for robotic race-pace consistency, wet-weather mastery, and uncompromising wheel-to-wheel defense.',
      wikiTitle: 'Max_Verstappen',
    ),
    DriverCharacterProfile(
      name: 'Charles Leclerc',
      code: 'LEC',
      number: '16',
      nationality: 'Monaco',
      series: 'f1',
      nickname: 'Il Predestinato',
      styleTags: ['Qualifying Specialist', 'Street Master', 'Late Apex'],
      bio:
          'Explosive over a single qualifying lap with fearless commitment on street circuits. Combines razor-sharp braking with creative late-apex overtaking.',
      wikiTitle: 'Charles_Leclerc',
    ),
    DriverCharacterProfile(
      name: 'Lando Norris',
      code: 'NOR',
      number: '4',
      nationality: 'United Kingdom',
      series: 'f1',
      nickname: 'Lando',
      styleTags: ['Smooth Corner Speed', 'Tyre Whisperer', 'Late-Stint Pace'],
      bio:
          'Carries exceptional minimum speed through medium- and high-speed sweeps while nursing tires deep into stints. Excels at relentless late-race pressure.',
      wikiTitle: 'Lando_Norris',
    ),
    DriverCharacterProfile(
      name: 'Oscar Piastri',
      code: 'PIA',
      number: '81',
      nationality: 'Australia',
      series: 'f1',
      nickname: 'Ice Cold Oscar',
      styleTags: ['Composed Finisher', 'Late-Braker', 'Clean Racecraft'],
      bio:
          'Unflappable under pressure with clinical racecraft and decisive, clean overtakes. Rapidly adapts to changing grip levels across every circuit type.',
      wikiTitle: 'Oscar_Piastri',
    ),
    DriverCharacterProfile(
      name: 'Lewis Hamilton',
      code: 'HAM',
      number: '44',
      nationality: 'United Kingdom',
      series: 'f1',
      nickname: 'Sir Lewis',
      styleTags: ['Tyre Whisperer', 'Rain Master', 'Late-Braker'],
      bio:
          'Seven-time World Champion famed for late braking, instinctive wet-track lines, and unmatched long-stint tire management during high-stakes Sundays.',
      wikiTitle: 'Lewis_Hamilton',
    ),
    DriverCharacterProfile(
      name: 'George Russell',
      code: 'RUS',
      number: '63',
      nationality: 'United Kingdom',
      series: 'f1',
      nickname: 'Mr. Saturday',
      styleTags: ['Qualifying Specialist', 'Analytical Precision', 'Strategic'],
      bio:
          'Methodical qualifier who extracts maximum grip from difficult chassis balances. Combines sharp strategic awareness with assertive defensive positioning.',
      wikiTitle: 'George_Russell_(racing_driver)',
    ),
    DriverCharacterProfile(
      name: 'Carlos Sainz',
      code: 'SAI',
      number: '55',
      nationality: 'Spain',
      series: 'f1',
      nickname: 'Smooth Operator',
      styleTags: ['Race Strategist', 'Smooth Throttle', 'Tactical Defender'],
      bio:
          'Reads race strategy from the cockpit like a race engineer. Blends smooth throttle application with intelligent tire-saving and brave defensive DRS tactics.',
      wikiTitle: 'Carlos_Sainz_Jr.',
    ),
    DriverCharacterProfile(
      name: 'Fernando Alonso',
      code: 'ALO',
      number: '14',
      nationality: 'Spain',
      series: 'f1',
      nickname: 'El Nano',
      styleTags: ['Complete Tactician', 'Launch Specialist', 'Adaptive'],
      bio:
          'Two-time World Champion renowned for thunderous race starts, extraordinary spatial awareness, and the ability to adapt his steering input to any car.',
      wikiTitle: 'Fernando_Alonso',
    ),
    DriverCharacterProfile(
      name: 'Kimi Antonelli',
      code: 'ANT',
      number: '12',
      nationality: 'Italy',
      series: 'f1',
      nickname: 'Kimi',
      styleTags: ['High-Commitment Entry', 'Natural Car Control', 'Fearless'],
      bio:
          'Prodigious young Italian talent carrying electric entry speed and natural car control into the top flight after dominating junior single-seaters.',
      wikiTitle: 'Andrea_Kimi_Antonelli',
    ),
    DriverCharacterProfile(
      name: 'Yuki Tsunoda',
      code: 'TSU',
      number: '22',
      nationality: 'Japan',
      series: 'f1',
      nickname: 'Yuki',
      styleTags: ['Aggressive Late-Braker', 'Technical Sectors', 'Punchy'],
      bio:
          'Compact, punchy, and fearless on the brakes. Excels in tight technical sectors and regularly punches above midfield machinery in qualifying.',
      wikiTitle: 'Yuki_Tsunoda',
    ),
    DriverCharacterProfile(
      name: 'Pierre Gasly',
      code: 'GAS',
      number: '10',
      nationality: 'France',
      series: 'f1',
      nickname: 'PG10',
      styleTags: ['Opportunistic Closer', 'Sharp Qualifier', 'Consistent'],
      bio:
          'Monza Grand Prix winner with crisp qualifying pace and sharp instinct for capitalizing on chaotic strategy calls and changeable conditions.',
      wikiTitle: 'Pierre_Gasly',
    ),
    DriverCharacterProfile(
      name: 'Alexander Albon',
      code: 'ALB',
      number: '23',
      nationality: 'Thailand',
      series: 'f1',
      nickname: 'Albono',
      styleTags: ['Tyre Whisperer', 'Defensive Specialist', 'Smooth'],
      bio:
          'Master of stretching single sets of tires deep into stints while holding off faster cars with disciplined battery deployment and apex placement.',
      wikiTitle: 'Alex_Albon',
    ),

    // MotoGP
    DriverCharacterProfile(
      name: 'Francesco Bagnaia',
      code: 'BAG',
      number: '63',
      nationality: 'Italy',
      series: 'motogp',
      nickname: 'Pecco',
      styleTags: ['Surgical Late-Braker', 'Front-End Feel', 'Sunday Pace'],
      bio:
          'Multiple MotoGP World Champion with textbook front-end feel under extreme braking. Methodically builds weekend pace to dominate Sunday race distance.',
      wikiTitle: 'Francesco_Bagnaia',
    ),
    DriverCharacterProfile(
      name: 'Marc Márquez',
      code: 'MAR',
      number: '93',
      nationality: 'Spain',
      series: 'motogp',
      nickname: 'The Ant of Cervera',
      styleTags: ['Elbow-Down Aggression', 'Left-Turn Master', 'Limit-Defying'],
      bio:
          'Eight-time World Champion famed for impossible front-end saves, unrivaled left-hand corner speed, and ferocious wheel-to-wheel determination.',
      wikiTitle: 'Marc_M%C3%A1rquez',
    ),
    DriverCharacterProfile(
      name: 'Jorge Martín',
      code: 'JMA',
      number: '1',
      nationality: 'Spain',
      series: 'motogp',
      nickname: 'Martinator',
      styleTags: ['Sprint Specialist', 'Qualifying Ace', 'Explosive Launch'],
      bio:
          'Devastatingly fast over one lap and lethal off the clutch. Combines extreme lean angles with blistering corner-exit drive to control races from the front.',
      wikiTitle: 'Jorge_Mart%C3%ADn',
    ),
    DriverCharacterProfile(
      name: 'Pedro Acosta',
      code: 'ACO',
      number: '37',
      nationality: 'Spain',
      series: 'motogp',
      nickname: 'The Shark of Mazarrón',
      styleTags: ['Fearless Block-Passer', 'Rear-Slide Control', 'Prodigy'],
      bio:
          'Generational MotoGP talent riding with natural rear-wheel slide control and bold, instinctive overtakes that belie his youth on the premier grid.',
      wikiTitle: 'Pedro_Acosta_(motorcyclist)',
    ),
    DriverCharacterProfile(
      name: 'Enea Bastianini',
      code: 'BAS',
      number: '23',
      nationality: 'Italy',
      series: 'motogp',
      nickname: 'La Bestia',
      styleTags: ['Tyre Whisperer', 'Late-Race Charger', 'Smooth Exit'],
      bio:
          'Preserves rear rubber better than almost anyone on the grid, unleashing devastating final-five-lap charges when rivals begin to fade.',
      wikiTitle: 'Enea_Bastianini',
    ),
    DriverCharacterProfile(
      name: 'Fabio Quartararo',
      code: 'QUA',
      number: '20',
      nationality: 'France',
      series: 'motogp',
      nickname: 'El Diablo',
      styleTags: ['Smooth Corner Speed', 'Front-End Braker', 'Flowing Lines'],
      bio:
          '2021 MotoGP World Champion celebrated for silky mid-corner flow, pinpoint front-tire braking, and relentless determination to extract every tenth.',
      wikiTitle: 'Fabio_Quartararo',
    ),
    DriverCharacterProfile(
      name: 'Brad Binder',
      code: 'BIN',
      number: '33',
      nationality: 'South Africa',
      series: 'motogp',
      nickname: 'Brad Attack',
      styleTags: ['Sideways Braker', 'Sunday Fighter', 'Hard Duelist'],
      bio:
          'Spectacular dirt-track-style braking and heroic Sunday comebacks from mid-grid, thriving in chaotic conditions and hard fairing-to-fairing duels.',
      wikiTitle: 'Brad_Binder',
    ),
    DriverCharacterProfile(
      name: 'Marco Bezzecchi',
      code: 'BEZ',
      number: '72',
      nationality: 'Italy',
      series: 'motogp',
      nickname: 'Bez',
      styleTags: ['High-Commitment Charger', 'Wet-Track Specialist', 'Bold'],
      bio:
          'VR46 Academy graduate with bold braking confidence and expressive riding style, shining brightly in wet-to-dry conditions and flowing circuits.',
      wikiTitle: 'Marco_Bezzecchi',
    ),
  ];

  static DriverCharacterProfile? findDriver(String name, {String? code}) {
    final normName = _normalize(name);
    final normCode = code?.trim().toUpperCase();

    for (final p in activeDrivers) {
      if (normCode != null && normCode.isNotEmpty && p.code == normCode) {
        return p;
      }
      final pNorm = _normalize(p.name);
      if (pNorm == normName ||
          normName.contains(pNorm) ||
          pNorm.contains(normName)) {
        return p;
      }
      final lastName = pNorm.split(' ').last;
      if (lastName.length >= 4 && normName.contains(lastName)) {
        return p;
      }
    }
    return null;
  }

  static String _normalize(String input) {
    return input
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('ñ', 'n')
        .trim();
  }

  // ==================== HALL OF FAME LEGENDS ====================

  static const List<MotorsportLegend> f1Legends = [
    MotorsportLegend(
      id: 'f1_senna',
      name: 'Ayrton Senna',
      series: 'f1',
      era: '1984–1994',
      titles: 3,
      wins: 41,
      iconicTeam: 'McLaren Honda',
      nickname: 'Magic Senna',
      styleTags: ['Qualifying Genius', 'Rain Master', 'Throttle-Stabbing'],
      bio:
          'Widely revered as the ultimate pure racer. Senna redefined qualifying perfection with his signature throttle-stabbing technique and delivered immortal wet-weather drives at Donington and Monaco. His fierce rivalry with Alain Prost remains the gold standard of Formula 1 drama.',
      wikiTitle: 'Ayrton_Senna',
      accentColorValue: 0xFFE10600,
    ),
    MotorsportLegend(
      id: 'f1_schumacher',
      name: 'Michael Schumacher',
      series: 'f1',
      era: '1991–2012',
      titles: 7,
      wins: 91,
      iconicTeam: 'Scuderia Ferrari',
      nickname: 'Der Regenmeister',
      styleTags: ['Relentless Pace', 'Rain Master', 'Team Builder'],
      bio:
          'Transformed Formula 1 fitness, engineering dedication, and team leadership. Schumacher strung together qualifying-style laps for entire race distances to anchor Ferrari’s golden era with five consecutive titles from 2000 to 2004.',
      wikiTitle: 'Michael_Schumacher',
      accentColorValue: 0xFFE10600,
    ),
    MotorsportLegend(
      id: 'f1_lauda',
      name: 'Niki Lauda',
      series: 'f1',
      era: '1971–1985',
      titles: 3,
      wins: 25,
      iconicTeam: 'Ferrari & McLaren',
      nickname: 'The Computer',
      styleTags: ['Mechanical Precision', 'Technical Feedback', 'Unbreakable Grit'],
      bio:
          'Famous for razor-sharp engineering feedback and unimaginable courage—returning to the cockpit just 42 days after his fiery 1976 Nürburgring crash to fight for the title. Won championships for both Ferrari and McLaren.',
      wikiTitle: 'Niki_Lauda',
      accentColorValue: 0xFFE10600,
    ),
    MotorsportLegend(
      id: 'f1_prost',
      name: 'Alain Prost',
      series: 'f1',
      era: '1980–1993',
      titles: 4,
      wins: 51,
      iconicTeam: 'McLaren & Williams',
      nickname: 'The Professor',
      styleTags: ['Silky Smooth', 'Strategic Mastermind', 'Tyre Saver'],
      bio:
          'Looked effortless while going blisteringly fast. Prost conserved brakes, tires, and fuel with surgical intelligence to outsmart rivals across four World Championships and 51 Grand Prix victories.',
      wikiTitle: 'Alain_Prost',
      accentColorValue: 0xFFFF8000,
    ),
    MotorsportLegend(
      id: 'f1_fangio',
      name: 'Juan Manuel Fangio',
      series: 'f1',
      era: '1950–1958',
      titles: 5,
      wins: 24,
      iconicTeam: 'Maserati, Mercedes & Ferrari',
      nickname: 'El Maestro',
      styleTags: ['Four-Wheel Drift', '46% Win Rate', 'Multi-Team Champion'],
      bio:
          'Won five championships with four different constructors in Formula 1’s most perilous decade. Fangio’s 46% Grand Prix win rate and legendary 1957 Nürburgring comeback still stand as benchmarks of mastery.',
      wikiTitle: 'Juan_Manuel_Fangio',
      accentColorValue: 0xFF27F4D2,
    ),
    MotorsportLegend(
      id: 'f1_vettel',
      name: 'Sebastian Vettel',
      series: 'f1',
      era: '2007–2022',
      titles: 4,
      wins: 53,
      iconicTeam: 'Red Bull Racing',
      nickname: 'Seb',
      styleTags: ['Early-Throttle Master', 'Pole Machine', 'Relentless Front-Runner'],
      bio:
          'Became F1’s youngest World Champion in 2010 and captured four straight titles with Red Bull. His mastery of blown-diffuser aerodynamics produced an unforgettable nine-race winning streak in 2013.',
      wikiTitle: 'Sebastian_Vettel',
      accentColorValue: 0xFF3671C6,
    ),
    MotorsportLegend(
      id: 'f1_clark',
      name: 'Jim Clark',
      series: 'f1',
      era: '1960–1968',
      titles: 2,
      wins: 25,
      iconicTeam: 'Team Lotus',
      nickname: 'The Flying Scot',
      styleTags: ['Feather-Light Touch', 'Pure Natural Speed', 'Indy 500 Winner'],
      bio:
          'Possessed an uncanny, gentle touch that carried fragile 1960s Lotus chassis to dominant victories in both Formula 1 and the Indianapolis 500. Rivals considered him virtually untouchable when his car reached the finish.',
      wikiTitle: 'Jim_Clark',
      accentColorValue: 0xFF229971,
    ),
    MotorsportLegend(
      id: 'f1_stewart',
      name: 'Jackie Stewart',
      series: 'f1',
      era: '1965–1973',
      titles: 3,
      wins: 27,
      iconicTeam: 'Tyrrell Racing',
      nickname: 'Sir Jackie',
      styleTags: ['Velvet-Smooth', 'Nordschleife Master', 'Safety Pioneer'],
      bio:
          'Three-time World Champion whose fluid driving style conquered the fearsome Nordschleife in dense fog. Off track, his relentless crusade for circuit barriers and medical teams saved generations of racing drivers.',
      wikiTitle: 'Jackie_Stewart',
      accentColorValue: 0xFF1D63FF,
    ),
  ];

  static const List<MotorsportLegend> motoGpLegends = [
    MotorsportLegend(
      id: 'motogp_rossi',
      name: 'Valentino Rossi',
      series: 'motogp',
      era: '1996–2021',
      titles: 9,
      wins: 115,
      iconicTeam: 'Yamaha & Honda',
      nickname: 'The Doctor',
      styleTags: ['Sunday Racecraft', 'Late-Braker', 'Global Icon'],
      bio:
          'The global face of motorcycle racing. Rossi won nine titles across 125cc, 250cc, 500cc, and MotoGP, captivating fans with audacious late-braking duels, iconic celebrations, and a quarter-century of brilliance.',
      wikiTitle: 'Valentino_Rossi',
      accentColorValue: 0xFFF59E0B,
    ),
    MotorsportLegend(
      id: 'motogp_agostini',
      name: 'Giacomo Agostini',
      series: 'motogp',
      era: '1964–1977',
      titles: 15,
      wins: 122,
      iconicTeam: 'MV Agusta',
      nickname: 'Ago',
      styleTags: ['All-Time Record Holder', 'Classical Precision', 'Endurance'],
      bio:
          'The most decorated rider in Grand Prix history with 15 World Championships and 122 victories. Agostini dominated both the 350cc and 500cc classes during motorsport’s golden era aboard MV Agusta and Yamaha.',
      wikiTitle: 'Giacomo_Agostini',
      accentColorValue: 0xFFE10600,
    ),
    MotorsportLegend(
      id: 'motogp_doohan',
      name: 'Mick Doohan',
      series: 'motogp',
      era: '1989–1999',
      titles: 5,
      wins: 54,
      iconicTeam: 'Repsol Honda',
      nickname: 'Quick Mick',
      styleTags: ['Thumb-Brake Pioneer', '500cc Dominance', 'Iron Will'],
      bio:
          'Overcame a near-career-ending leg injury at Assen by pioneering a thumb-operated rear brake, then crushed the field to win five consecutive 500cc World Championships on savage two-stroke machinery.',
      wikiTitle: 'Mick_Doohan',
      accentColorValue: 0xFFFF6B00,
    ),
    MotorsportLegend(
      id: 'motogp_stoner',
      name: 'Casey Stoner',
      series: 'motogp',
      era: '2001–2012',
      titles: 2,
      wins: 45,
      iconicTeam: 'Ducati & Repsol Honda',
      nickname: 'The Kurri Kurri Boy',
      styleTags: ['Rear-Wheel Slide Genius', 'Instant Pace', 'Ducati Tamer'],
      bio:
          'Tamed the ferocious 2007 Ducati Desmosedici like no other rider before him, steering with the rear tire and astonishing rivals with instant out-lap speed before adding a second crown with Honda in 2011.',
      wikiTitle: 'Casey_Stoner',
      accentColorValue: 0xFFE10600,
    ),
    MotorsportLegend(
      id: 'motogp_lorenzo',
      name: 'Jorge Lorenzo',
      series: 'motogp',
      era: '2002–2019',
      titles: 5,
      wins: 68,
      iconicTeam: 'Yamaha Factory Racing',
      nickname: 'Por Fuera',
      styleTags: ['Hammer-Time Rhythm', 'Smooth Corner Speed', 'Outside Passer'],
      bio:
          'Known as "Butter and Hammer," Lorenzo strung together lap times within hundredths of a second using ultra-smooth lines and sweeping outside overtakes to claim five World Championships.',
      wikiTitle: 'Jorge_Lorenzo',
      accentColorValue: 0xFF1D63FF,
    ),
    MotorsportLegend(
      id: 'motogp_pedrosa',
      name: 'Dani Pedrosa',
      series: 'motogp',
      era: '2001–2018',
      titles: 3,
      wins: 54,
      iconicTeam: 'Repsol Honda',
      nickname: 'The Little Samurai',
      styleTags: ['Early Pick-Up', 'Throttle Precision', 'Lightning Launches'],
      bio:
          'Despite his tiny stature, Pedrosa mastered MotoGP’s fiercest prototypes with razor-sharp throttle precision, lightning starts, and 31 premier-class wins—earning universal respect as a true riding technician.',
      wikiTitle: 'Dani_Pedrosa',
      accentColorValue: 0xFFFF6B00,
    ),
    MotorsportLegend(
      id: 'motogp_schwantz',
      name: 'Kevin Schwantz',
      series: 'motogp',
      era: '1986–1995',
      titles: 1,
      wins: 25,
      iconicTeam: 'Lucky Strike Suzuki',
      nickname: 'El Pajarito (#34)',
      styleTags: ['Extreme Late-Braker', 'Fan Favorite #34', 'Fearless'],
      bio:
          'A fan-favorite daredevil famous for out-braking rivals into impossible gaps aboard his iconic #34 Suzuki. His legendary 1993 500cc crown and fearless duels with Wayne Rainey defined an era.',
      wikiTitle: 'Kevin_Schwantz',
      accentColorValue: 0xFF3671C6,
    ),
    MotorsportLegend(
      id: 'motogp_hayden',
      name: 'Nicky Hayden',
      series: 'motogp',
      era: '2003–2016',
      titles: 1,
      wins: 3,
      iconicTeam: 'Repsol Honda & Ducati',
      nickname: 'The Kentucky Kid',
      styleTags: ['Flat-Track Flair', 'Relentless Grit', '2006 Champion'],
      bio:
          'Beloved American champion who brought dirt-track sliding flair and unwavering sportsmanship to the paddock. Sealed the dramatic 2006 MotoGP World Title in Valencia and remains forever cherished by fans.',
      wikiTitle: 'Nicky_Hayden',
      accentColorValue: 0xFFFF6B00,
    ),
  ];

  static List<MotorsportLegend> legendsForSeries(String series) {
    return series == 'f1' ? f1Legends : motoGpLegends;
  }
}
