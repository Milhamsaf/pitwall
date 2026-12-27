class CircuitInfo {
  final String id;
  final String name;
  final String location;
  final String countryCode; // ISO-2 lowercase (mis. 'id', 'au', 'gb', 'it')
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
    required this.countryCode,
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
    countryCode: '',
    series: ['f1', 'motogp'],
    lengthKm: '5.120 km',
    turns: 15,
    laps: 55,
    lapRecord: '1:28.450',
    recordHolder: 'Track Record',
    characterTag: 'Sirkuit Kejuaraan Seimbang',
    description:
        'Tata letak sirkuit seimbang yang memadukan zona pengereman berat, rangkaian tikungan berkecepatan menengah, serta lintasan lurus utama untuk aksi salip-menyalip.',
  );

  /// Daftar lengkap 24 sirkuit Formula 1 dan seluruh 22 sirkuit MotoGP
  /// (termasuk sirkuit bersama seperti COTA, Silverstone, Barcelona, Red Bull Ring, Lusail).
  static const Map<String, CircuitInfo> byId = {
    // ==================== FORMULA 1 & SHARED CIRCUITS ====================
    'albert_park': CircuitInfo(
      id: 'albert_park',
      name: 'Albert Park Circuit',
      location: 'Melbourne, Australia',
      countryCode: 'au',
      series: ['f1'],
      lengthKm: '5.278 km',
      turns: 14,
      laps: 58,
      lapRecord: '1:19.813',
      recordHolder: 'C. Leclerc (2024)',
      characterTag: 'Jalan Raya Cepat Tepi Danau',
      description:
          'Sirkuit semi-permanen mengelilingi Danau Albert Park dengan chicane cepat dan empat zona DRS. Dinding pembatas dekat menuntut presisi tinggi di setiap keluar tikungan.',
      wikiTitle: 'Albert_Park_Circuit',
    ),
    'bahrain': CircuitInfo(
      id: 'bahrain',
      name: 'Bahrain International Circuit',
      location: 'Sakhir, Bahrain',
      countryCode: 'bh',
      series: ['f1'],
      lengthKm: '5.412 km',
      turns: 15,
      laps: 57,
      lapRecord: '1:31.447',
      recordHolder: 'P. de la Rosa (2005)',
      characterTag: 'Balapan Senja Gurun & Traksi',
      description:
          'Aspal gurun yang abrasif dan suhu senja yang cepat menurun menguji traksi belakang serta manajemen ban di tiga zona pengereman keras.',
      wikiTitle: 'Bahrain_International_Circuit',
    ),
    'jeddah': CircuitInfo(
      id: 'jeddah',
      name: 'Jeddah Corniche Circuit',
      location: 'Jeddah, Saudi Arabia',
      countryCode: 'sa',
      series: ['f1'],
      lengthKm: '6.174 km',
      turns: 27,
      laps: 50,
      lapRecord: '1:30.734',
      recordHolder: 'L. Hamilton (2021)',
      characterTag: 'Jalan Raya Malam Super Cepat',
      description:
          'Sirkuit jalan raya tercepat di kalender F1 dengan rangkaian tikungan cepat tanpa ruang kesalahan di tepi Laut Merah berkecepatan rata-rata di atas 250 km/jam.',
      wikiTitle: 'Jeddah_Corniche_Circuit',
    ),
    'suzuka': CircuitInfo(
      id: 'suzuka',
      name: 'Suzuka International Racing Course',
      location: 'Suzuka, Japan',
      countryCode: 'jp',
      series: ['f1'],
      lengthKm: '5.807 km',
      turns: 18,
      laps: 53,
      lapRecord: '1:30.983',
      recordHolder: 'L. Hamilton (2019)',
      characterTag: 'Lintasan Angka Delapan Ikonik',
      description:
          'Satu-satunya sirkuit berbentuk angka delapan di F1, terkenal dengan ritme S-Curves, Spoon Curve, dan tikungan ultra-cepat 130R yang menguji downforce.',
      wikiTitle: 'Suzuka_International_Racing_Course',
    ),
    'shanghai': CircuitInfo(
      id: 'shanghai',
      name: 'Shanghai International Circuit',
      location: 'Shanghai, China',
      countryCode: 'cn',
      series: ['f1'],
      lengthKm: '5.451 km',
      turns: 16,
      laps: 56,
      lapRecord: '1:32.238',
      recordHolder: 'M. Schumacher (2004)',
      characterTag: 'Tikungan Spiral & Trek Lurus 1,2 km',
      description:
          'Identik dengan tikungan spiral T1–T2 yang menyempit dan menguras ban depan kiri, diikuti lintasan lurus belakang 1,2 km menuju pengereman keras T14.',
      wikiTitle: 'Shanghai_International_Circuit',
    ),
    'miami': CircuitInfo(
      id: 'miami',
      name: 'Miami International Autodrome',
      location: 'Miami Gardens, USA',
      countryCode: 'us',
      series: ['f1'],
      lengthKm: '5.412 km',
      turns: 19,
      laps: 57,
      lapRecord: '1:29.708',
      recordHolder: 'M. Verstappen (2023)',
      characterTag: 'Stadion Cepat & Chicane Sempit',
      description:
          'Mengelilingi Hard Rock Stadium dengan kombinasi tikungan mengalir cepat, lintasan DRS panjang, serta chicane menanjak T14–T15 yang sangat sempit.',
      wikiTitle: 'Miami_International_Autodrome',
    ),
    'imola': CircuitInfo(
      id: 'imola',
      name: 'Autodromo Enzo e Dino Ferrari',
      location: 'Imola, Italy',
      countryCode: 'it',
      series: ['f1'],
      lengthKm: '4.909 km',
      turns: 19,
      laps: 63,
      lapRecord: '1:15.484',
      recordHolder: 'L. Hamilton (2020)',
      characterTag: 'Klasik Berlawanan Arah Jarum Jam',
      description:
          'Lintasan klasik Italia yang sempit dan teknis; keberanian memotong kerb di Acque Minerali dan Variante Alta menjadi pembeda catatan waktu.',
      wikiTitle: 'Imola_Circuit',
    ),
    'monaco': CircuitInfo(
      id: 'monaco',
      name: 'Circuit de Monaco',
      location: 'Monte Carlo, Monaco',
      countryCode: 'mc',
      series: ['f1'],
      lengthKm: '3.337 km',
      turns: 19,
      laps: 78,
      lapRecord: '1:12.909',
      recordHolder: 'L. Hamilton (2021)',
      characterTag: 'Ujian Presisi Jalan Raya',
      description:
          'Ujian konsentrasi paling ketat tanpa ruang kesalahan. Pagar pembatas rapat, Fairmont Hairpin, dan sesi kualifikasi Sabtu sangat menentukan hasil balapan.',
      wikiTitle: 'Circuit_de_Monaco',
    ),
    'montreal': CircuitInfo(
      id: 'montreal',
      name: 'Circuit Gilles-Villeneuve',
      location: 'Montréal, Canada',
      countryCode: 'ca',
      series: ['f1'],
      lengthKm: '4.361 km',
      turns: 14,
      laps: 70,
      lapRecord: '1:13.078',
      recordHolder: 'V. Bottas (2019)',
      characterTag: 'Stop-Start & Wall of Champions',
      description:
          'Zona pengereman ekstrem, lompatan kerb agresif, dan akselerasi traksi cepat menjadi ciri khas trek pulau ini yang diakhiri tikungan Wall of Champions.',
      wikiTitle: 'Circuit_Gilles_Villeneuve',
    ),
    'barcelona': CircuitInfo(
      id: 'barcelona',
      name: 'Circuit de Barcelona-Catalunya',
      location: 'Montmeló, Spain',
      countryCode: 'es',
      series: ['f1', 'motogp'],
      lengthKm: '4.657 km',
      turns: 14,
      laps: 66,
      lapRecord: '1:16.330',
      recordHolder: 'M. Verstappen (2023)',
      characterTag: 'Tolok Ukur Aerodinamika & Grip',
      description:
          'Tikungan kanan panjang berkecepatan tinggi seperti T3 dan T9 menguji keseimbangan aerodinamika sekaligus ketahanan ban depan kiri di F1 maupun MotoGP.',
      wikiTitle: 'Circuit_de_Barcelona-Catalunya',
    ),
    'red_bull_ring': CircuitInfo(
      id: 'red_bull_ring',
      name: 'Red Bull Ring',
      location: 'Spielberg, Austria',
      countryCode: 'at',
      series: ['f1', 'motogp'],
      lengthKm: '4.318 km',
      turns: 10,
      laps: 71,
      lapRecord: '1:05.619',
      recordHolder: 'C. Sainz (2020)',
      characterTag: 'Trek Pegunungan Power & Rem',
      description:
          'Berada di perbukitan Styria dengan 10 tikungan cepat, menuntut tenaga mesin besar di tanjakan, pengereman stabil, dan nyali penuh pada dua tikungan akhir.',
      wikiTitle: 'Red_Bull_Ring',
    ),
    'silverstone': CircuitInfo(
      id: 'silverstone',
      name: 'Silverstone Circuit',
      location: 'Northamptonshire, UK',
      countryCode: 'gb',
      series: ['f1', 'motogp'],
      lengthKm: '5.891 km',
      turns: 18,
      laps: 52,
      lapRecord: '1:27.097',
      recordHolder: 'M. Verstappen (2020)',
      characterTag: 'Aliran Kecepatan Tinggi Klasik',
      description:
          'Rumah balap Inggris yang menuntut gaya lateral tinggi di rangkaian Maggotts, Becketts, dan Copse, sekaligus sangat sensitif terhadap embusan angin.',
      wikiTitle: 'Silverstone_Circuit',
    ),
    'spa': CircuitInfo(
      id: 'spa',
      name: 'Circuit de Spa-Francorchamps',
      location: 'Stavelot, Belgium',
      countryCode: 'be',
      series: ['f1'],
      lengthKm: '7.004 km',
      turns: 19,
      laps: 44,
      lapRecord: '1:44.701',
      recordHolder: 'S. Pérez (2024)',
      characterTag: 'Elevasi Ekstrem & Cuaca Ardennes',
      description:
          'Sirkuit terpanjang di kalender F1 yang terkenal dengan tanjakan ikonik Eau Rouge–Raidillon, perubahan elevasi dramatis, dan hujan mendadak.',
      wikiTitle: 'Circuit_de_Spa-Francorchamps',
    ),
    'hungaroring': CircuitInfo(
      id: 'hungaroring',
      name: 'Hungaroring',
      location: 'Mogyoród, Hungary',
      countryCode: 'hu',
      series: ['f1'],
      lengthKm: '4.381 km',
      turns: 14,
      laps: 70,
      lapRecord: '1:16.627',
      recordHolder: 'L. Hamilton (2020)',
      characterTag: 'Lintasan Berliku Downforce Maksimal',
      description:
          'Kerap dijuluki "Monaco tanpa dinding" karena tikungan beruntun tanpa jeda di tengah panas musim panas, membuat setelan downforce tinggi sangat krusial.',
      wikiTitle: 'Hungaroring',
    ),
    'zandvoort': CircuitInfo(
      id: 'zandvoort',
      name: 'Circuit Zandvoort',
      location: 'Zandvoort, Netherlands',
      countryCode: 'nl',
      series: ['f1'],
      lengthKm: '4.259 km',
      turns: 14,
      laps: 72,
      lapRecord: '1:11.097',
      recordHolder: 'L. Hamilton (2021)',
      characterTag: 'Rollercoaster Tepi Pantai & Banking',
      description:
          'Terletak di bukit pasir Belanda dengan tikungan miring 18 derajat di Hugenholtz dan Arie Luyendyk yang menuntut ritme tajam dan keberanian.',
      wikiTitle: 'Circuit_Zandvoort',
    ),
    'monza': CircuitInfo(
      id: 'monza',
      name: 'Autodromo Nazionale Monza',
      location: 'Monza, Italy',
      countryCode: 'it',
      series: ['f1'],
      lengthKm: '5.793 km',
      turns: 11,
      laps: 53,
      lapRecord: '1:21.046',
      recordHolder: 'R. Barrichello (2004)',
      characterTag: 'Kuil Kecepatan & Slipstream',
      description:
          'Temple of Speed dengan paket sayap downforce paling tipis, kecepatan puncak di atas 350 km/jam, pengereman chicane keras, serta duel slipstream.',
      wikiTitle: 'Monza_Circuit',
    ),
    'baku': CircuitInfo(
      id: 'baku',
      name: 'Baku City Circuit',
      location: 'Baku, Azerbaijan',
      countryCode: 'az',
      series: ['f1'],
      lengthKm: '6.003 km',
      turns: 20,
      laps: 51,
      lapRecord: '1:43.009',
      recordHolder: 'C. Leclerc (2019)',
      characterTag: 'Kastel Sempit & Lurus 2,2 km',
      description:
          'Memadukan sektor Kota Tua yang sangat sempit di sisi kastel abad pertengahan dengan lintasan lurus 2,2 km berkecepatan penuh di tepi Laut Kaspia.',
      wikiTitle: 'Baku_City_Circuit',
    ),
    'singapore': CircuitInfo(
      id: 'singapore',
      name: 'Marina Bay Street Circuit',
      location: 'Marina Bay, Singapore',
      countryCode: 'sg',
      series: ['f1'],
      lengthKm: '4.940 km',
      turns: 19,
      laps: 62,
      lapRecord: '1:34.486',
      recordHolder: 'D. Ricciardo (2024)',
      characterTag: 'Ketahanan Balapan Malam Tropis',
      description:
          'Balapan malam paling menguras fisik di aspal kota bergelombang; kelembapan tropis dan tingginya peluang Safety Car membuat strategi pit krusial.',
      wikiTitle: 'Marina_Bay_Street_Circuit',
    ),
    'cota': CircuitInfo(
      id: 'cota',
      name: 'Circuit of the Americas',
      location: 'Austin, USA',
      countryCode: 'us',
      series: ['f1', 'motogp'],
      lengthKm: '5.513 km',
      turns: 20,
      laps: 56,
      lapRecord: '1:36.169',
      recordHolder: 'C. Leclerc (2019)',
      characterTag: 'Tanjakan Curam T1 & Sektor Esses',
      description:
          'Dikenal lewat tanjakan tajam menuju Tikungan 1 yang lebar, rangkaian esses berkecepatan tinggi, serta permukaan bergelombang yang menantang kestabilan rem.',
      wikiTitle: 'Circuit_of_the_Americas',
    ),
    'mexico': CircuitInfo(
      id: 'mexico',
      name: 'Autódromo Hermanos Rodríguez',
      location: 'Mexico City, Mexico',
      countryCode: 'mx',
      series: ['f1'],
      lengthKm: '4.304 km',
      turns: 17,
      laps: 71,
      lapRecord: '1:17.774',
      recordHolder: 'V. Bottas (2021)',
      characterTag: 'Udara Tipis Dataran Tinggi',
      description:
          'Berada 2.200 m di atas permukaan laut, udara tipis menguji pendinginan rem dan turbo sebelum mobil memasuki sektor lambat stadion Foro Sol.',
      wikiTitle: 'Autódromo_Hermanos_Rodríguez',
    ),
    'interlagos': CircuitInfo(
      id: 'interlagos',
      name: 'Autódromo José Carlos Pace',
      location: 'São Paulo, Brazil',
      countryCode: 'br',
      series: ['f1'],
      lengthKm: '4.309 km',
      turns: 15,
      laps: 71,
      lapRecord: '1:10.540',
      recordHolder: 'V. Bottas (2018)',
      characterTag: 'Klasik Berlawanan Arah Jarum Jam',
      description:
          'Pendek, padat aksi, dan penuh drama. Senna S, tanjakan panjang menuju garis finis, serta hujan tropis mendadak kerap melahirkan balapan legendaris.',
      wikiTitle: 'Interlagos_Circuit',
    ),
    'las_vegas': CircuitInfo(
      id: 'las_vegas',
      name: 'Las Vegas Strip Circuit',
      location: 'Las Vegas, USA',
      countryCode: 'us',
      series: ['f1'],
      lengthKm: '6.201 km',
      turns: 17,
      laps: 50,
      lapRecord: '1:34.876',
      recordHolder: 'L. Norris (2024)',
      characterTag: 'Slipstream Malam Gurun Dingin',
      description:
          'Lintasan lurus 1,9 km menyusuri Las Vegas Boulevard di suhu malam dingin menciptakan grip rendah dan banyak peluang salip lewat DRS.',
      wikiTitle: 'Las_Vegas_Strip_Circuit',
    ),
    'lusail': CircuitInfo(
      id: 'lusail',
      name: 'Lusail International Circuit',
      location: 'Lusail, Qatar',
      countryCode: 'qa',
      series: ['f1', 'motogp'],
      lengthKm: '5.419 km',
      turns: 16,
      laps: 57,
      lapRecord: '1:22.384',
      recordHolder: 'L. Norris (2024)',
      characterTag: 'Tikungan Mengalir Bawah Sorot Lampu',
      description:
          'Memadukan trek lurus utama 1 km dengan rangkaian tikungan kanan menengah hingga cepat di bawah sorotan lampu gurun yang spektakuler.',
      wikiTitle: 'Lusail_International_Circuit',
    ),
    'yas_marina': CircuitInfo(
      id: 'yas_marina',
      name: 'Yas Marina Circuit',
      location: 'Abu Dhabi, UAE',
      countryCode: 'ae',
      series: ['f1'],
      lengthKm: '5.281 km',
      turns: 16,
      laps: 58,
      lapRecord: '1:25.637',
      recordHolder: 'K. Magnussen (2024)',
      characterTag: 'Penutup Musim Senja ke Malam',
      description:
          'Dimulai saat matahari terbenam hingga malam hari, memadukan dua trek lurus DRS panjang dengan tikungan miring cepat T9 dan sektor hotel yang teknis.',
      wikiTitle: 'Yas_Marina_Circuit',
    ),

    // ==================== MOTOGP DEDICATED CIRCUITS ====================
    'buriram': CircuitInfo(
      id: 'buriram',
      name: "Chang Int'l Circuit",
      location: 'Buriram, Thailand',
      countryCode: 'th',
      series: ['motogp'],
      lengthKm: '4.554 km',
      turns: 12,
      laps: 26,
      lapRecord: '1:28.700',
      recordHolder: 'F. Bagnaia (2024)',
      characterTag: 'Pengereman Keras & Duel Tikungan Akhir',
      description:
          'Trek lurus panjang yang dihubungkan hairpin pengereman keras dan sektor tengah mengalir cepat, terkenal dengan drama salip-menyalip di tikungan terakhir.',
      wikiTitle: 'Chang_International_Circuit',
    ),
    'termas': CircuitInfo(
      id: 'termas',
      name: 'Autódromo Termas de Río Hondo',
      location: 'Santiago del Estero, Argentina',
      countryCode: 'ar',
      series: ['motogp'],
      lengthKm: '4.806 km',
      turns: 14,
      laps: 25,
      lapRecord: '1:37.683',
      recordHolder: 'M. Márquez (2014)',
      characterTag: 'Lintasan Lebar Cepat & Abrasif',
      description:
          'Lebar dan mengalir cepat dengan trek lurus belakang 1 km menuju hairpin T5, menuntut pengereman terlambat serta keawetan ban belakang.',
      wikiTitle: 'Autódromo_Termas_de_Río_Hondo',
    ),
    'jerez': CircuitInfo(
      id: 'jerez',
      name: 'Circuito de Jerez-Ángel Nieto',
      location: 'Jerez de la Frontera, Spain',
      countryCode: 'es',
      series: ['motogp'],
      lengthKm: '4.423 km',
      turns: 13,
      laps: 25,
      lapRecord: '1:36.025',
      recordHolder: 'F. Bagnaia (2024)',
      characterTag: 'Arena Klasik MotoGP Andalusia',
      description:
          'Kompak dan penuh gengsi dengan rangkaian tikungan kanan cepat menuju hairpin Jorge Lorenzo yang sering menjadi penentu kemenangan lap terakhir.',
      wikiTitle: 'Circuito_de_Jerez',
    ),
    'le_mans': CircuitInfo(
      id: 'le_mans',
      name: 'Circuit Bugatti (Le Mans)',
      location: 'Le Mans, France',
      countryCode: 'fr',
      series: ['motogp'],
      lengthKm: '4.185 km',
      turns: 14,
      laps: 27,
      lapRecord: '1:29.919',
      recordHolder: 'J. Martín (2024)',
      characterTag: 'Stop-and-Go & Stabilitas Depan',
      description:
          'Sirkuit klasik Prancis yang didominasi chicane gigi rendah dan pengereman keras ke Dunlop Chicane, sangat menguji kestabilan bagian depan motor.',
      wikiTitle: 'Bugatti_Circuit',
    ),
    'aragon': CircuitInfo(
      id: 'aragon',
      name: 'MotorLand Aragón',
      location: 'Alcañiz, Spain',
      countryCode: 'es',
      series: ['motogp'],
      lengthKm: '5.077 km',
      turns: 17,
      laps: 23,
      lapRecord: '1:45.801',
      recordHolder: 'M. Márquez (2024)',
      characterTag: 'Teknis Berlawanan Arah & Turunan Curam',
      description:
          'Lintasan anti-clockwise yang memadukan sektor teknis naik-turun, tikungan kiri panjang, dan lintasan lurus belakang hampir 1 km.',
      wikiTitle: 'MotorLand_Aragón',
    ),
    'mugello': CircuitInfo(
      id: 'mugello',
      name: 'Autodromo Internazionale del Mugello',
      location: 'Scarperia, Italy',
      countryCode: 'it',
      series: ['motogp'],
      lengthKm: '5.245 km',
      turns: 15,
      laps: 23,
      lapRecord: '1:44.504',
      recordHolder: 'F. Bagnaia (2024)',
      characterTag: 'Kecepatan Toscana & Chicane Cepat',
      description:
          'Permata MotoGP dengan trek lurus menanjak 1,14 km tembus 360 km/jam, tikungan kanan Arrabbiata yang curam, serta chicane perubahan arah cepat.',
      wikiTitle: 'Mugello_Circuit',
    ),
    'assen': CircuitInfo(
      id: 'assen',
      name: 'TT Circuit Assen',
      location: 'Assen, Netherlands',
      countryCode: 'nl',
      series: ['motogp'],
      lengthKm: '4.542 km',
      turns: 18,
      laps: 26,
      lapRecord: '1:30.540',
      recordHolder: 'F. Bagnaia (2024)',
      characterTag: 'Katedral Kecepatan MotoGP',
      description:
          'Tikungan ber-camber mengalir cepat dan chicane akhir Geert Timmer menjadikan Assen ujian paling murni untuk kecepatan menikung motor.',
      wikiTitle: 'TT_Circuit_Assen',
    ),
    'sachsenring': CircuitInfo(
      id: 'sachsenring',
      name: 'Sachsenring',
      location: 'Hohenstein-Ernstthal, Germany',
      countryCode: 'de',
      series: ['motogp'],
      lengthKm: '3.671 km',
      turns: 13,
      laps: 30,
      lapRecord: '1:19.423',
      recordHolder: 'J. Martín (2024)',
      characterTag: 'Dominasi Tikungan Kiri & Waterfall',
      description:
          'Pendek, rapat, dan asimetris dengan 10 tikungan kiri serta turunan buta Waterfall ke kanan yang sangat rawan jika sisi kanan ban kurang hangat.',
      wikiTitle: 'Sachsenring',
    ),
    'brno': CircuitInfo(
      id: 'brno',
      name: 'Automotodrom Brno',
      location: 'Brno, Czech Republic',
      countryCode: 'cz',
      series: ['motogp'],
      lengthKm: '5.403 km',
      turns: 14,
      laps: 21,
      lapRecord: '1:54.596',
      recordHolder: 'M. Márquez (2016)',
      characterTag: 'Lintasan Lebar & Elevasi Mengalir',
      description:
          'Sirkuit klasik Ceko di tengah lembah hijau dengan aspal lebar, tikungan menyapu panjang, dan tanjakan bertenaga menuju sektor finis.',
      wikiTitle: 'Brno_Circuit',
    ),
    'balaton_park': CircuitInfo(
      id: 'balaton_park',
      name: 'Balaton Park Circuit',
      location: 'Balatonfőkajár, Hungary',
      countryCode: 'hu',
      series: ['motogp'],
      lengthKm: '4.115 km',
      turns: 16,
      laps: 26,
      lapRecord: '1:37.200',
      recordHolder: 'Lap Benchmark',
      characterTag: 'Modern Teknis Tepi Danau Balaton',
      description:
          'Sirkuit modern Hungaria dengan karakter berlawanan arah jarum jam, kombinasi chicane teknis, dan zona pengereman kuat yang menuntut kelincahan.',
      wikiTitle: 'Balaton_Park_Circuit',
    ),
    'misano': CircuitInfo(
      id: 'misano',
      name: 'Misano World Circuit Marco Simoncelli',
      location: 'Misano Adriatico, San Marino',
      countryCode: 'sm',
      series: ['motogp'],
      lengthKm: '4.226 km',
      turns: 16,
      laps: 27,
      lapRecord: '1:30.031',
      recordHolder: 'F. Bagnaia (2024)',
      characterTag: 'Stop-and-Flow & Curvone Cepat',
      description:
          'Lintasan datar ber-grip tinggi di pesisir Adriatik yang memadukan hairpin pengereman keras dengan tikungan kanan super cepat Curvone.',
      wikiTitle: 'Misano_World_Circuit_Marco_Simoncelli',
    ),
    'motegi': CircuitInfo(
      id: 'motegi',
      name: 'Mobility Resort Motegi',
      location: 'Motegi, Japan',
      countryCode: 'jp',
      series: ['motogp'],
      lengthKm: '4.801 km',
      turns: 14,
      laps: 24,
      lapRecord: '1:43.018',
      recordHolder: 'P. Acosta (2024)',
      characterTag: 'Ujian Pengereman Ekstrem',
      description:
          'Karakter stop-and-go khas Jepang dengan pengereman berulang dari 300 ke 80 km/jam, termasuk turunan curam menuju Tikungan 90 Derajat.',
      wikiTitle: 'Mobility_Resort_Motegi',
    ),
    'mandalika': CircuitInfo(
      id: 'mandalika',
      name: 'Pertamina Mandalika Circuit',
      location: 'Lombok, Indonesia',
      countryCode: 'id',
      series: ['motogp'],
      lengthKm: '4.301 km',
      turns: 17,
      laps: 27,
      lapRecord: '1:29.088',
      recordHolder: 'J. Martín (2024)',
      characterTag: 'Tikungan Mengalir Pesisir Tropis',
      description:
          'Berada di pesisir selatan Lombok, menuntut kecepatan menikung tinggi, transisi arah lincah, serta manajemen suhu ban di cuaca tropis.',
      wikiTitle: 'Pertamina_Mandalika_International_Street_Circuit',
    ),
    'phillip_island': CircuitInfo(
      id: 'phillip_island',
      name: 'Phillip Island Grand Prix Circuit',
      location: 'Victoria, Australia',
      countryCode: 'au',
      series: ['motogp'],
      lengthKm: '4.448 km',
      turns: 12,
      laps: 27,
      lapRecord: '1:27.246',
      recordHolder: 'J. Martín (2023)',
      characterTag: 'Klasik Cepat Tepi Samudra',
      description:
          'Menghadap langsung Selat Bass dengan rangkaian tikungan kiri cepat seperti Stoner Corner dan Doohan Corner yang menguji kontrol gas.',
      wikiTitle: 'Phillip_Island_Grand_Prix_Circuit',
    ),
    'sepang': CircuitInfo(
      id: 'sepang',
      name: 'Petronas Sepang International Circuit',
      location: 'Selangor, Malaysia',
      countryCode: 'my',
      series: ['motogp'],
      lengthKm: '5.543 km',
      turns: 15,
      laps: 20,
      lapRecord: '1:56.337',
      recordHolder: 'F. Bagnaia (2024)',
      characterTag: 'Dua Trek Lurus & Jalur Lebar Tropis',
      description:
          'Tikungan hairpin lebar dan dua lintasan lurus paralel membuka banyak variasi racing line di tengah panas dan kelembapan tinggi Malaysia.',
      wikiTitle: 'Sepang_International_Circuit',
    ),
    'portimao': CircuitInfo(
      id: 'portimao',
      name: 'Autódromo Internacional do Algarve',
      location: 'Portimão, Portugal',
      countryCode: 'pt',
      series: ['motogp'],
      lengthKm: '4.592 km',
      turns: 15,
      laps: 25,
      lapRecord: '1:37.226',
      recordHolder: 'M. Márquez (2023)',
      characterTag: 'Rollercoaster Elevasi Algarve',
      description:
          'Dikenal sebagai rollercoaster berkecepatan tinggi dengan puncak buta dan turunan curam yang menguji kontrol wheelie serta presisi pengereman.',
      wikiTitle: 'Algarve_International_Circuit',
    ),
    'valencia': CircuitInfo(
      id: 'valencia',
      name: 'Circuit Ricardo Tormo',
      location: 'Cheste, Valencia, Spain',
      countryCode: 'es',
      series: ['motogp'],
      lengthKm: '4.005 km',
      turns: 14,
      laps: 27,
      lapRecord: '1:28.931',
      recordHolder: 'M. Viñales (2023)',
      characterTag: 'Stadion Penutup Musim Anti-Clockwise',
      description:
          'Tata letak amfiteater kompak dengan dominasi tikungan kiri rapat yang kerap menjadi panggung duel penentuan gelar juara dunia.',
      wikiTitle: 'Circuit_Ricardo_Tormo',
    ),
  };

  static List<CircuitInfo> forSeries(String seriesKey) {
    final norm = seriesKey.toLowerCase();
    return byId.values.where((c) => c.series.contains(norm)).toList();
  }

  static CircuitInfo? findById(String? id) {
    if (id == null || id.trim().isEmpty) return null;
    return byId[id.trim().toLowerCase()];
  }

  /// Pencocokan fleksibel & case-insensitive berdasarkan id, nama sirkuit, kota, atau nama GP.
  static CircuitInfo resolve(String query, {String? circuitId}) {
    final direct = findById(circuitId);
    if (direct != null) return direct;

    final lower = query.toLowerCase();

    // Cek sirkuit MotoGP spesifik lebih dulu agar tidak tertukar dengan sirkuit F1 di negara yang sama.
    if (lower.contains('phillip island')) return byId['phillip_island']!;
    if (lower.contains('motegi')) return byId['motegi']!;
    if (lower.contains('balaton')) return byId['balaton_park']!;
    if (lower.contains('aragon') ||
        lower.contains('aragón') ||
        lower.contains('alcañiz')) {
      return byId['aragon']!;
    }
    if (lower.contains('brno') || lower.contains('czech')) {
      return byId['brno']!;
    }
    if (lower.contains('portim') ||
        lower.contains('algarve') ||
        lower.contains('portugal') ||
        lower.contains('portuguese')) {
      return byId['portimao']!;
    }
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
        lower.contains('french') ||
        lower.contains('france')) {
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
    if (lower.contains('sepang') || lower.contains('malaysia')) {
      return byId['sepang']!;
    }
    if (lower.contains('valencia') || lower.contains('ricardo tormo')) {
      return byId['valencia']!;
    }

    // Sirkuit F1 & bersama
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
        lower.contains('catalonia') ||
        lower.contains('montmel')) {
      return byId['barcelona']!;
    }
    if (lower.contains('red bull ring') ||
        lower.contains('spielberg') ||
        lower.contains('austria')) {
      return byId['red_bull_ring']!;
    }
    if (lower.contains('silverstone') ||
        lower.contains('british') ||
        lower.contains('united kingdom')) {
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

    return CircuitInfo(
      id: 'default',
      name: query.isNotEmpty ? query : defaultCircuit.name,
      location: defaultCircuit.location,
      countryCode: defaultCircuit.countryCode,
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
