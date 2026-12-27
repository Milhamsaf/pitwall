class TeamInfo {
  final String id;
  final String name;
  final List<String> aliases;
  final String series; // 'f1' or 'motogp'
  final String code;
  final int colorValue;
  final String wikiTitle;

  const TeamInfo({
    required this.id,
    required this.name,
    required this.aliases,
    required this.series,
    required this.code,
    required this.colorValue,
    required this.wikiTitle,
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
      wikiTitle: 'McLaren',
    ),
    TeamInfo(
      id: 'f1_ferrari',
      name: 'Scuderia Ferrari HP',
      aliases: ['ferrari', 'scuderia ferrari'],
      series: 'f1',
      code: 'FER',
      colorValue: 0xFFE10600,
      wikiTitle: 'Scuderia_Ferrari',
    ),
    TeamInfo(
      id: 'f1_red_bull',
      name: 'Oracle Red Bull Racing',
      aliases: ['red bull racing', 'red bull', 'oracle red bull'],
      series: 'f1',
      code: 'RBR',
      colorValue: 0xFF3671C6,
      wikiTitle: 'Red_Bull_Racing',
    ),
    TeamInfo(
      id: 'f1_mercedes',
      name: 'Mercedes-AMG PETRONAS',
      aliases: ['mercedes'],
      series: 'f1',
      code: 'MER',
      colorValue: 0xFF27F4D2,
      wikiTitle: 'Mercedes-Benz_in_Formula_One',
    ),
    TeamInfo(
      id: 'f1_aston_martin',
      name: 'Aston Martin Aramco',
      aliases: ['aston martin'],
      series: 'f1',
      code: 'AST',
      colorValue: 0xFF229971,
      wikiTitle: 'Aston_Martin_in_Formula_One',
    ),
    TeamInfo(
      id: 'f1_alpine',
      name: 'BWT Alpine F1 Team',
      aliases: ['alpine'],
      series: 'f1',
      code: 'ALP',
      colorValue: 0xFFFF87BC,
      wikiTitle: 'Alpine_F1_Team',
    ),
    TeamInfo(
      id: 'f1_williams',
      name: 'Williams Racing',
      aliases: ['williams'],
      series: 'f1',
      code: 'WIL',
      colorValue: 0xFF64C4FF,
      wikiTitle: 'Williams_Grand_Prix_Engineering',
    ),
    TeamInfo(
      id: 'f1_racing_bulls',
      name: 'Visa Cash App Racing Bulls',
      aliases: ['racing bulls', 'rb f1', 'vcarb', 'alphatauri', 'rb'],
      series: 'f1',
      code: 'VRB',
      colorValue: 0xFF6692FF,
      wikiTitle: 'Racing_Bulls',
    ),
    TeamInfo(
      id: 'f1_haas',
      name: 'MoneyGram Haas F1 Team',
      aliases: ['haas'],
      series: 'f1',
      code: 'HAA',
      colorValue: 0xFFB6BABD,
      wikiTitle: 'Haas_F1_Team',
    ),
    TeamInfo(
      id: 'f1_audi_sauber',
      name: 'Audi / Kick Sauber',
      aliases: ['audi', 'sauber', 'kick sauber', 'stake'],
      series: 'f1',
      code: 'AUD',
      colorValue: 0xFF52E252,
      wikiTitle: 'Sauber_Motorsport',
    ),
    TeamInfo(
      id: 'f1_cadillac',
      name: 'Cadillac Formula 1 Team',
      aliases: ['cadillac', 'andretti'],
      series: 'f1',
      code: 'CAD',
      colorValue: 0xFFF59E0B,
      wikiTitle: 'Cadillac',
    ),

    // ==================== MOTOGP (11 TEAMS) ====================
    TeamInfo(
      id: 'motogp_ducati',
      name: 'Ducati Lenovo Team',
      aliases: ['ducati lenovo', 'ducati corse', 'ducati'],
      series: 'motogp',
      code: 'DUC',
      colorValue: 0xFFE10600,
      wikiTitle: 'Ducati_Corse',
    ),
    TeamInfo(
      id: 'motogp_gresini',
      name: 'Gresini Racing MotoGP',
      aliases: ['gresini'],
      series: 'motogp',
      code: 'GRE',
      colorValue: 0xFF64C4FF,
      wikiTitle: 'Gresini_Racing',
    ),
    TeamInfo(
      id: 'motogp_vr46',
      name: 'Pertamina Enduro VR46',
      aliases: ['vr46', 'pertamina enduro'],
      series: 'motogp',
      code: 'VR4',
      colorValue: 0xFFEAB308,
      wikiTitle: 'VR46_Racing_Team',
    ),
    TeamInfo(
      id: 'motogp_aprilia',
      name: 'Aprilia Racing',
      aliases: ['aprilia'],
      series: 'motogp',
      code: 'APR',
      colorValue: 0xFF9CA3AF,
      wikiTitle: 'Aprilia_Racing',
    ),
    TeamInfo(
      id: 'motogp_trackhouse',
      name: 'Trackhouse MotoGP Team',
      aliases: ['trackhouse'],
      series: 'motogp',
      code: 'TRK',
      colorValue: 0xFF1D63FF,
      wikiTitle: 'Trackhouse_Racing',
    ),
    TeamInfo(
      id: 'motogp_ktm_factory',
      name: 'Red Bull KTM Factory Racing',
      aliases: ['ktm factory', 'red bull ktm', 'ktm'],
      series: 'motogp',
      code: 'KTM',
      colorValue: 0xFFFF6B00,
      wikiTitle: 'Red_Bull_KTM_Factory_Racing',
    ),
    TeamInfo(
      id: 'motogp_tech3',
      name: 'Red Bull KTM Tech3',
      aliases: ['tech3', 'tech 3'],
      series: 'motogp',
      code: 'TC3',
      colorValue: 0xFFFF8C42,
      wikiTitle: 'Tech3',
    ),
    TeamInfo(
      id: 'motogp_yamaha',
      name: 'Monster Energy Yamaha MotoGP',
      aliases: ['monster energy yamaha', 'yamaha'],
      series: 'motogp',
      code: 'YAM',
      colorValue: 0xFF1D63FF,
      wikiTitle: 'Yamaha_Motor_Racing',
    ),
    TeamInfo(
      id: 'motogp_pramac',
      name: 'Prima Pramac Yamaha',
      aliases: ['pramac'],
      series: 'motogp',
      code: 'PRM',
      colorValue: 0xFF7C3AED,
      wikiTitle: 'Pramac_Racing',
    ),
    TeamInfo(
      id: 'motogp_honda_hrc',
      name: 'Honda HRC Castrol',
      aliases: ['honda hrc', 'repsol honda', 'hrc', 'honda'],
      series: 'motogp',
      code: 'HRC',
      colorValue: 0xFFE10600,
      wikiTitle: 'Honda_Racing_Corporation',
    ),
    TeamInfo(
      id: 'motogp_lcr',
      name: 'LCR Honda',
      aliases: ['lcr'],
      series: 'motogp',
      code: 'LCR',
      colorValue: 0xFF10B981,
      wikiTitle: 'Team_LCR',
    ),
  ];

  /// Pencocokan fleksibel & case-insensitive berdasarkan nama tim atau alias.
  static TeamInfo? findTeam(String query) {
    final lower = query.trim().toLowerCase();
    if (lower.isEmpty) return null;

    // Prioritaskan kecocokan spesifik terlebih dahulu (mis. Tech3 sebelum KTM,
    // Racing Bulls sebelum Red Bull, Pramac sebelum Yamaha, LCR sebelum Honda).
    const specificOrder = [
      'f1_racing_bulls',
      'motogp_tech3',
      'motogp_pramac',
      'motogp_lcr',
      'motogp_gresini',
      'motogp_vr46',
      'motogp_trackhouse',
      'motogp_ktm_factory',
    ];

    for (final id in specificOrder) {
      final team = allTeams.firstWhere((t) => t.id == id);
      if (_matches(lower, team)) return team;
    }

    for (final team in allTeams) {
      if (_matches(lower, team)) return team;
    }
    return null;
  }

  static bool _matches(String lowerQuery, TeamInfo team) {
    if (lowerQuery == team.name.toLowerCase()) return true;
    for (final alias in team.aliases) {
      if (alias.length <= 2) {
        if (lowerQuery == alias ||
            RegExp('\\b${RegExp.escape(alias)}\\b').hasMatch(lowerQuery)) {
          return true;
        }
      } else if (lowerQuery.contains(alias)) {
        return true;
      }
    }
    return false;
  }
}
