class DriverCharacterProfile {
  final String name;
  final String code;
  final String number;
  final String nationality;
  final String series; // 'f1' or 'motogp'
  final String nickname;
  final String summary;
  final List<String> strengths;
  final String drivingStyle;
  final List<String> styleTags;
  final String wikiTitle;

  const DriverCharacterProfile({
    required this.name,
    required this.code,
    required this.number,
    required this.nationality,
    required this.series,
    required this.nickname,
    required this.summary,
    required this.strengths,
    required this.drivingStyle,
    required this.styleTags,
    required this.wikiTitle,
  });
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
  final String summary;
  final List<String> strengths;
  final String drivingStyle;
  final List<String> styleTags;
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
    required this.summary,
    required this.strengths,
    required this.drivingStyle,
    required this.styleTags,
    required this.wikiTitle,
    required this.accentColorValue,
  });
}

class MotorsportProfiles {
  MotorsportProfiles._();

  // ==================== FULL GRID F1 & MOTOGP ====================

  static const List<DriverCharacterProfile> activeDrivers = [
    // ---------- FORMULA 1 (23 DRIVERS) ----------
    DriverCharacterProfile(
      name: 'Max Verstappen',
      code: 'VER',
      number: '1',
      nationality: 'Belanda',
      series: 'f1',
      nickname: 'Super Max',
      summary:
          'Juara dunia bertahan yang dikenal dengan kecepatan konstan dan mental kompetitif tanpa kompromi di segala kondisi lintasan.',
      strengths: [
        'Konsistensi race pace sangat tinggi sepanjang stint',
        'Penguasaan lintasan basah dan adaptasi grip instan',
        'Pertahanan wheel-to-wheel yang sangat disiplin',
      ],
      drivingStyle:
          'Menyukai bagian depan mobil yang sangat tajam (oversteery) untuk melakukan trail-braking dalam dan memutar mobil cepat di apex.',
      styleTags: ['Front-End Sharp', 'Late-Braker', 'Rain Master'],
      wikiTitle: 'Max_Verstappen',
    ),
    DriverCharacterProfile(
      name: 'Lando Norris',
      code: 'NOR',
      number: '4',
      nationality: 'Inggris',
      series: 'f1',
      nickname: 'Lando',
      summary:
          'Pembalap andalan McLaren dengan kombinasi kecepatan tikungan tinggi dan kematangan strategi di fase akhir balapan.',
      strengths: [
        'Kecepatan minimum tinggi di tikungan medium-cepat',
        'Manajemen suhu ban depan yang sangat rapi',
        'Serangan konsisten pada lap-lap penutup',
      ],
      drivingStyle:
          'Mengandalkan input kemudi halus dan transisi gas progresif agar momentum tetap terjaga dari apex hingga keluar tikungan.',
      styleTags: ['Corner Speed', 'Tyre Master', 'Late-Stint Pace'],
      wikiTitle: 'Lando_Norris',
    ),
    DriverCharacterProfile(
      name: 'Charles Leclerc',
      code: 'LEC',
      number: '16',
      nationality: 'Monako',
      series: 'f1',
      nickname: 'Il Predestinato',
      summary:
          'Ujung tombak Scuderia Ferrari yang terkenal eksplosif dalam satu putaran kualifikasi dan berani di sirkuit jalan raya.',
      strengths: [
        'Spesialis pole position dan one-lap pace ekstrem',
        'Presisi luar biasa di sirkuit jalan raya sempit',
        'Manuver overtake kreatif di zona pengereman berat',
      ],
      drivingStyle:
          'Agresif saat masuk tikungan dengan pengereman sangat lambat, memanfaatkan rotasi bagian belakang untuk membuka gas lebih awal.',
      styleTags: ['Qualifying Ace', 'Street Master', 'Late-Braker'],
      wikiTitle: 'Charles_Leclerc',
    ),
    DriverCharacterProfile(
      name: 'Oscar Piastri',
      code: 'PIA',
      number: '81',
      nationality: 'Australia',
      series: 'f1',
      nickname: 'Ice Cold Oscar',
      summary:
          'Pembalap muda Australia dengan ketenangan luar biasa di bawah tekanan dan eksekusi balapan yang bersih serta klinis.',
      strengths: [
        'Ketenangan tinggi saat duel perebutan podium',
        'Overtake tegas dan minim kesalahan sendiri',
        'Cepat beradaptasi pada karakter sirkuit baru',
      ],
      drivingStyle:
          'Menjaga keseimbangan pengereman stabil dengan jalur balap efisien yang memaksimalkan traksi keluar tikungan lambat.',
      styleTags: ['Ice-Cold Racecraft', 'Late-Braker', 'Clinical'],
      wikiTitle: 'Oscar_Piastri',
    ),
    DriverCharacterProfile(
      name: 'Lewis Hamilton',
      code: 'HAM',
      number: '44',
      nationality: 'Inggris',
      series: 'f1',
      nickname: 'Sir Lewis',
      summary:
          'Juara dunia tujuh kali dengan pengalaman dan naluri balapan kelas atas yang kerap membalikkan keadaan di hari Minggu.',
      strengths: [
        'Manajemen ban jangka panjang terbaik di grid',
        'Insting luar biasa membaca lintasan basah',
        'Eksekusi strategi undercut dan overcut presisi',
      ],
      drivingStyle:
          'Menggabungkan pengereman lambat dengan kontrol pedal gas lembut agar ban belakang tetap awet hingga akhir stint.',
      styleTags: ['Tyre Whisperer', 'Rain Master', 'Late-Braker'],
      wikiTitle: 'Lewis_Hamilton',
    ),
    DriverCharacterProfile(
      name: 'George Russell',
      code: 'RUS',
      number: '63',
      nationality: 'Inggris',
      series: 'f1',
      nickname: 'Mr. Saturday',
      summary:
          'Pembalap analitis yang tajam di sesi kualifikasi dan aktif membantu membaca peluang strategi langsung dari kokpit.',
      strengths: [
        'Ekstraksi grip maksimal pada sesi kualifikasi',
        'Pembacaan strategi ban dan cuaca yang cermat',
        'Konsistensi poin tinggi sepanjang musim',
      ],
      drivingStyle:
          'Terstruktur dan presisi, memaksimalkan garis V-shape di tikungan lambat untuk menjaga stabilitas akselerasi.',
      styleTags: ['Qualifying Ace', 'Analytical', 'Consistent'],
      wikiTitle: 'George_Russell_(racing_driver)',
    ),
    DriverCharacterProfile(
      name: 'Carlos Sainz',
      code: 'SAI',
      number: '55',
      nationality: 'Spanyol',
      series: 'f1',
      nickname: 'Smooth Operator',
      summary:
          'Pembalap cerdas yang dikenal sebagai ahli taktik balapan dan mampu mengoptimalkan paket mobil dalam kondisi sulit.',
      strengths: [
        'Kecerdasan taktis (termasuk manajemen DRS)',
        'Umpan balik teknis akurat untuk pengembangan mobil',
        'Stabilitas performa di berbagai karakter trek',
      ],
      drivingStyle:
          'Halus pada input kemudi dan progresif saat keluar tikungan, menjaga keausan ban tetap seimbang antara depan dan belakang.',
      styleTags: ['Race Strategist', 'Smooth Operator', 'Tactical'],
      wikiTitle: 'Carlos_Sainz_Jr.',
    ),
    DriverCharacterProfile(
      name: 'Kimi Antonelli',
      code: 'ANT',
      number: '12',
      nationality: 'Italia',
      series: 'f1',
      nickname: 'Kimi',
      summary:
          'Talenta muda fenomenal asal Italia yang naik cepat ke F1 berkat dominasi gemilang di kategori junior.',
      strengths: [
        'Kecepatan alami tinggi saat masuk tikungan cepat',
        'Refleks koreksi mobil yang sangat responsif',
        'Berani mengambil risiko pada momen krusial',
      ],
      drivingStyle:
          'Dinamis dan berani membawa entry speed tinggi dengan kendali kemudi natural saat bagian belakang mulai meluncur.',
      styleTags: ['High Entry Speed', 'Natural Talent', 'Fearless'],
      wikiTitle: 'Andrea_Kimi_Antonelli',
    ),
    DriverCharacterProfile(
      name: 'Fernando Alonso',
      code: 'ALO',
      number: '14',
      nationality: 'Spanyol',
      series: 'f1',
      nickname: 'El Nano',
      summary:
          'Juara dunia dua kali dengan kecerdasan balap komplet dan kemampuan mengeluarkan potensi maksimal dari mobil apa pun.',
      strengths: [
        'Start balapan eksplosif di lap pertama',
        'Kesadaran spasial dan pertahanan posisi kelas dunia',
        'Adaptasi gaya kemudi cepat terhadap karakter mobil',
      ],
      drivingStyle:
          'Sangat adaptif; mampu mengubah teknik masuk tikungan dari agresif hingga ultra-halus demi menghemat ban atau menekan lawan.',
      styleTags: ['Complete Tactician', 'Launch Master', 'Adaptive'],
      wikiTitle: 'Fernando_Alonso',
    ),
    DriverCharacterProfile(
      name: 'Lance Stroll',
      code: 'STR',
      number: '18',
      nationality: 'Kanada',
      series: 'f1',
      nickname: 'Lance',
      summary:
          'Pembalap berpengalaman yang kerap tampil menonjol saat start balapan maupun di kondisi lintasan licin.',
      strengths: [
        'Naluri kuat pada kondisi lintasan basah',
        'Akselerasi agresif di tikungan pertama selepas start',
        'Pengalaman panjang menghadapi balapan kacau',
      ],
      drivingStyle:
          'Mengandalkan jalur lebar untuk menjaga momentum dan mencari grip ekstra di luar garis balap saat hujan.',
      styleTags: ['Wet Weather', 'Lap-1 Starter', 'Opportunistic'],
      wikiTitle: 'Lance_Stroll',
    ),
    DriverCharacterProfile(
      name: 'Pierre Gasly',
      code: 'GAS',
      number: '10',
      nationality: 'Prancis',
      series: 'f1',
      nickname: 'PG10',
      summary:
          'Pemenang GP Monza yang tajam di kualifikasi dan piawai memanfaatkan peluang strategi pada persaingan papan tengah.',
      strengths: [
        'Kualifikasi solid untuk menembus Q3',
        'Tenang mengeksekusi balapan penuh insiden',
        'Konsistensi menjaga ritme pada stint panjang',
      ],
      drivingStyle:
          'Kombinasi pengereman rapi dan penempatan mobil tepat di tikungan cepat agar efisiensi aerodinamika tetap optimal.',
      styleTags: ['Midfield Closer', 'Sharp Qualifier', 'Composed'],
      wikiTitle: 'Pierre_Gasly',
    ),
    DriverCharacterProfile(
      name: 'Jack Doohan',
      code: 'DOO',
      number: '7',
      nationality: 'Australia',
      series: 'f1',
      nickname: 'Jack',
      summary:
          'Pembalap muda Australia berlatar keluarga balap yang membawa kecepatan satu putaran kuat dan etos kerja teknis tinggi.',
      strengths: [
        'Ritme cepat di sektor tikungan berkecepatan tinggi',
        'Persiapan teknis matang bersama tim simulator',
        'Determinasi tinggi saat bertarung di papan tengah',
      ],
      drivingStyle:
          'Menekankan stabilitas pengereman lurus sebelum memutar mobil secara tegas menuju apex.',
      styleTags: ['High-Speed Flow', 'Technical', 'Committed'],
      wikiTitle: 'Jack_Doohan',
    ),
    DriverCharacterProfile(
      name: 'Franco Colapinto',
      code: 'COL',
      number: '43',
      nationality: 'Argentina',
      series: 'f1',
      nickname: 'Franco',
      summary:
          'Pembalap agresif asal Argentina yang langsung mencuri perhatian berkat keberanian menyalip dan adaptasi cepat di F1.',
      strengths: [
        'Adaptasi cepat di sirkuit jalan raya yang menantang',
        'Keberanian tinggi pada duel jarak dekat',
        'Kecepatan kompetitif sejak sesi latihan awal',
      ],
      drivingStyle:
          'Pengereman percaya diri dan serangan awal menuju apex, memaksimalkan slipstream untuk menyalip di trek lurus.',
      styleTags: ['Bold Overtaker', 'Quick Adapter', 'Street Fighter'],
      wikiTitle: 'Franco_Colapinto',
    ),
    DriverCharacterProfile(
      name: 'Yuki Tsunoda',
      code: 'TSU',
      number: '22',
      nationality: 'Jepang',
      series: 'f1',
      nickname: 'Yuki',
      summary:
          'Pembalap cepat asal Jepang yang dikenal berani di zona pengereman dan konsisten melampaui ekspektasi mobil papan tengah.',
      strengths: [
        'Pengereman dalam di tikungan lambat-teknis',
        'Kecepatan kualifikasi konsisten di papan tengah',
        'Pertahanan keras saat menjaga posisi poin',
      ],
      drivingStyle:
          'Punchy dan langsung pada input setir, efektif menaklukkan chicane dan tikungan patah.',
      styleTags: ['Late-Braker', 'Technical Sectors', 'Tenacious'],
      wikiTitle: 'Yuki_Tsunoda',
    ),
    DriverCharacterProfile(
      name: 'Liam Lawson',
      code: 'LAW',
      number: '30',
      nationality: 'Selandia Baru',
      series: 'f1',
      nickname: 'Liam',
      summary:
          'Pembalap tangguh asal Selandia Baru dengan mental baja dan gaya bertarung tanpa gentar menghadapi nama besar.',
      strengths: [
        'Duel wheel-to-wheel tegas dan sulit ditembus',
        'Cepat menemukan ritme dalam waktu persiapan singkat',
        'Kuat menjaga fokus di balapan penuh tekanan',
      ],
      drivingStyle:
          'Mengutamakan pengereman konsisten dan traksi keluar tikungan untuk menutup celah serangan lawan.',
      styleTags: ['Hard Racer', 'Pressure-Proof', 'Wheel-to-Wheel'],
      wikiTitle: 'Liam_Lawson',
    ),
    DriverCharacterProfile(
      name: 'Isack Hadjar',
      code: 'HAD',
      number: '6',
      nationality: 'Prancis',
      series: 'f1',
      nickname: 'Isack',
      summary:
          'Lulusan papan atas Formula 2 yang terkenal eksplosif dalam duel balapan dan sangat kompetitif pada sektor teknis.',
      strengths: [
        'Kecepatan kualifikasi tajam di trek teknis',
        'Agresivitas terukur saat menyalip lawan',
        'Semangat kompetitif tinggi di setiap sesi',
      ],
      drivingStyle:
          'Menyerang kerb secara aktif dengan rotasi mobil cepat untuk membawa kecepatan keluar tikungan.',
      styleTags: ['Aggressive Entry', 'Kerb Rider', 'Explosive'],
      wikiTitle: 'Isack_Hadjar',
    ),
    DriverCharacterProfile(
      name: 'Alexander Albon',
      code: 'ALB',
      number: '23',
      nationality: 'Thailand',
      series: 'f1',
      nickname: 'Albono',
      summary:
          'Pemimpin teknis Williams yang piawai memperpanjang umur ban dan menahan mobil lebih cepat dengan pertahanan disiplin.',
      strengths: [
        'Manajemen ban sangat efisien pada strategi 1-stop',
        'Penempatan mobil cerdas saat mempertahankan posisi',
        'Umpan balik akurat untuk setup balapan',
      ],
      drivingStyle:
          'Halus dan terukur, menghemat ban belakang sambil mengoptimalkan deployment baterai di trek lurus.',
      styleTags: ['Tyre Whisperer', 'Defensive Ace', 'Smooth'],
      wikiTitle: 'Alex_Albon',
    ),
    DriverCharacterProfile(
      name: 'Oliver Bearman',
      code: 'BEA',
      number: '87',
      nationality: 'Inggris',
      series: 'f1',
      nickname: 'Ollie',
      summary:
          'Pembalap muda Inggris binaan akademi Ferrari yang menunjukkan kematangan luar biasa sejak debutnya di F1.',
      strengths: [
        'Ketenangan tinggi di sirkuit jalan raya berkecepatan tinggi',
        'Konsistensi ritme lap tanpa banyak kesalahan',
        'Cepat menyatu dengan prosedur teknis F1',
      ],
      drivingStyle:
          'Mengalir dengan percaya diri melalui tikungan cepat sembari menjaga keseimbangan pengereman tetap stabil.',
      styleTags: ['Composed Rookie', 'Street Pace', 'Smooth Flow'],
      wikiTitle: 'Oliver_Bearman',
    ),
    DriverCharacterProfile(
      name: 'Esteban Ocon',
      code: 'OCO',
      number: '31',
      nationality: 'Prancis',
      series: 'f1',
      nickname: 'Estie',
      summary:
          'Pemenang GP Hungaria yang ulet, tangguh dalam duel jarak dekat, dan rajin mengonversi peluang di balapan basah.',
      strengths: [
        'Pertahanan posisi sangat kokoh di papan tengah',
        'Tampil kuat pada balapan hujan dan kacau',
        'Stamina fisik dan konsistensi jarak jauh',
      ],
      drivingStyle:
          'Disiplin menjaga garis balap defensif dan memaksimalkan pengereman akhir untuk mempertahankan posisi.',
      styleTags: ['Relentless Defender', 'Wet Specialist', 'Consistent'],
      wikiTitle: 'Esteban_Ocon',
    ),
    DriverCharacterProfile(
      name: 'Nico Hülkenberg',
      code: 'HUL',
      number: '27',
      nationality: 'Jerman',
      series: 'f1',
      nickname: 'The Hulk',
      summary:
          'Veteran berpengalaman yang konsisten menghasilkan lap kualifikasi impresif dan membantu membangun fondasi tim.',
      strengths: [
        'Kecepatan kualifikasi sangat solid dan presisi',
        'Minim kesalahan pada sesi krusial',
        'Pengalaman teknis mendalam di berbagai regulasi',
      ],
      drivingStyle:
          'Halus, rapi, dan seimbang dengan manajemen slip ban yang disiplin pada tikungan panjang.',
      styleTags: ['Qualifying Ace', 'Veteran Craft', 'Precision'],
      wikiTitle: 'Nico_Hülkenberg',
    ),
    DriverCharacterProfile(
      name: 'Gabriel Bortoleto',
      code: 'BOR',
      number: '5',
      nationality: 'Brasil',
      series: 'f1',
      nickname: 'Gabi',
      summary:
          'Juara beruntun Formula 3 dan Formula 2 asal Brasil yang dikenal matang, konsisten, dan kuat pada manajemen ban.',
      strengths: [
        'Konsistensi poin luar biasa sepanjang musim',
        'Kematangan membaca strategi balapan jarak jauh',
        'Minim insiden dalam duel ketat',
      ],
      drivingStyle:
          'Menggabungkan pengereman terukur dengan akselerasi bersih untuk menjaga keawetan ban hingga lap akhir.',
      styleTags: ['Consistent', 'Tyre Manager', 'Smart Racer'],
      wikiTitle: 'Gabriel_Bortoleto',
    ),
    DriverCharacterProfile(
      name: 'Sergio Pérez',
      code: 'PER',
      number: '11',
      nationality: 'Meksiko',
      series: 'f1',
      nickname: 'Checo',
      summary:
          'Spesialis sirkuit jalan raya dan manajemen ban dengan koleksi kemenangan di Monako, Baku, serta Singapura.',
      strengths: [
        'Pengelolaan ban belakang sangat efisien di stint panjang',
        'Kuat di sirkuit jalan raya berkarakter stop-and-go',
        'Duel defensif cerdas membantu strategi tim',
      ],
      drivingStyle:
          'Mengandalkan sudut keluar tikungan lurus agar ban belakang tidak cepat panas saat berakselerasi.',
      styleTags: ['King of Streets', 'Tyre Whisperer', 'Late-Stint'],
      wikiTitle: 'Sergio_Pérez',
    ),
    DriverCharacterProfile(
      name: 'Valtteri Bottas',
      code: 'BOT',
      number: '77',
      nationality: 'Finlandia',
      series: 'f1',
      nickname: 'Valtteri',
      summary:
          'Pemenang 10 Grand Prix asal Finlandia dengan kecepatan kualifikasi tajam dan ketenangan khas Nordik.',
      strengths: [
        'Kualifikasi bersih dan konsisten di trek cepat',
        'Start balapan presisi dengan reaksi cepat',
        'Pengalaman juara konstruktor bersama Mercedes',
      ],
      drivingStyle:
          'Rapi dan presisi di tikungan berkecepatan tinggi, meminimalkan koreksi kemudi berlebih.',
      styleTags: ['Qualifying Pace', 'Clean Lines', 'Veteran'],
      wikiTitle: 'Valtteri_Bottas',
    ),

    // ---------- MOTOGP (22 RIDERS) ----------
    DriverCharacterProfile(
      name: 'Marc Márquez',
      code: 'MAR',
      number: '93',
      nationality: 'Spanyol',
      series: 'motogp',
      nickname: 'The Ant of Cervera',
      summary:
          'Juara dunia delapan kali yang legendaris berkat keberanian menembus batas motor dan kemampuan penyelamatan ban depan mustahil.',
      strengths: [
        'Kecepatan ekstrem di tikungan kiri dan trek anti-clockwise',
        'Refleks penyelamatan front-end kelas dunia',
        'Naluri menyalip tajam pada duel lap terakhir',
      ],
      drivingStyle:
          'Sangat agresif dengan sudut kemiringan siku menyentuh aspal, memanfaatkan slide belakang untuk membelokkan motor di apex.',
      styleTags: ['Elbow-Down', 'Left-Turn King', 'Limit-Defying'],
      wikiTitle: 'Marc_Márquez',
    ),
    DriverCharacterProfile(
      name: 'Francesco Bagnaia',
      code: 'BAG',
      number: '63',
      nationality: 'Italia',
      series: 'motogp',
      nickname: 'Pecco',
      summary:
          'Juara dunia MotoGP beruntun dengan teknik pengereman paling presisi dan pendekatan akhir pekan yang sangat sistematis.',
      strengths: [
        'Pengereman keras dan stabil hingga titik apex',
        'Pengembangan setup sistematis menuju hari Minggu',
        'Ketenangan memimpin balapan dari depan',
      ],
      drivingStyle:
          'Menghentikan motor sangat dalam dengan feel ban depan luar biasa sebelum mengangkat motor cepat untuk akselerasi lurus.',
      styleTags: ['Surgical Braker', 'Front-End Feel', 'Sunday Pace'],
      wikiTitle: 'Francesco_Bagnaia',
    ),
    DriverCharacterProfile(
      name: 'Jorge Martín',
      code: 'JMA',
      number: '1',
      nationality: 'Spanyol',
      series: 'motogp',
      nickname: 'Martinator',
      summary:
          'Juara dunia MotoGP yang eksplosif di sesi kualifikasi dan Sprint Race dengan start kilat serta lean angle ekstrem.',
      strengths: [
        'Start kopling eksplosif di setiap balapan',
        'Spesialis pole position dan Sprint Race',
        'Akselerasi keluar tikungan sangat agresif',
      ],
      drivingStyle:
          'Menggantung tubuh sangat rendah di sisi motor untuk menjaga kecepatan mid-corner tinggi lalu membuka gas seawal mungkin.',
      styleTags: ['Sprint King', 'Qualifying Ace', 'Explosive Launch'],
      wikiTitle: 'Jorge_Martín',
    ),
    DriverCharacterProfile(
      name: 'Pedro Acosta',
      code: 'ACO',
      number: '37',
      nationality: 'Spanyol',
      series: 'motogp',
      nickname: 'The Shark of Mazarrón',
      summary:
          'Bintang generasi baru MotoGP yang langsung tampil berani dengan kendali slide natural dan aksi menyalip penuh percaya diri.',
      strengths: [
        'Kontrol slide roda belakang yang sangat natural',
        'Block-pass bersih dan berani di pengereman berat',
        'Cepat menguasai karakter motor kelas premier',
      ],
      drivingStyle:
          'Mengalir agresif dengan pengereman dalam sambil membiarkan ban belakang membantu mengarahkan motor menuju keluar tikungan.',
      styleTags: ['Late-Braker', 'Rear-Slide Control', 'Prodigy'],
      wikiTitle: 'Pedro_Acosta_(motorcyclist)',
    ),
    DriverCharacterProfile(
      name: 'Álex Márquez',
      code: 'AMQ',
      number: '73',
      nationality: 'Spanyol',
      series: 'motogp',
      nickname: 'El Pistolero',
      summary:
          'Juara dunia Moto3 dan Moto2 dengan gaya balap rapi serta kecepatan sangat kompetitif di sirkuit cepat mengalir.',
      strengths: [
        'Kecepatan tinggi di tikungan panjang mengalir',
        'Konsistensi kuat pada balapan Sprint dan utama',
        'Tampil impresif pada kondisi lintasan basah',
      ],
      drivingStyle:
          'Mengandalkan garis halus dan kestabilan sasis untuk membawa corner speed tinggi tanpa membebani ban berlebihan.',
      styleTags: ['Corner Speed', 'Wet Performer', 'Smooth Lines'],
      wikiTitle: 'Álex_Márquez',
    ),
    DriverCharacterProfile(
      name: 'Franco Morbidelli',
      code: 'MOR',
      number: '21',
      nationality: 'Italia',
      series: 'motogp',
      nickname: 'Franky',
      summary:
          'Runner-up MotoGP 2020 jebolan VR46 Academy yang mengandalkan ketenangan, keluwesan garis balap, dan kontrol gas halus.',
      strengths: [
        'Pengendalian gas sangat halus menjaga keawetan ban',
        'Rapi mempertahankan ritme pada balapan panjang',
        'Cerdas membaca celah di pertarungan grup',
      ],
      drivingStyle:
          'Mengalir lembut dari pengereman ke apex dengan gaya klasik yang mengutamakan kestabilan motor.',
      styleTags: ['Smooth Throttle', 'Flowing Style', 'Composed'],
      wikiTitle: 'Franco_Morbidelli',
    ),
    DriverCharacterProfile(
      name: 'Fabio Di Giannantonio',
      code: 'DIG',
      number: '49',
      nationality: 'Italia',
      series: 'motogp',
      nickname: 'Diggia',
      summary:
          'Pemenang GP Qatar yang semakin konsisten di barisan depan berkat manajemen ban belakang yang kuat di paruh kedua balapan.',
      strengths: [
        'Pace sangat kuat pada separuh akhir balapan',
        'Kestabilan tinggi di tikungan berkecepatan menengah',
        'Pengereman halus dan presisi',
      ],
      drivingStyle:
          'Memilih garis sedikit lebih melingkar untuk mempertahankan kecepatan puncak di tengah tikungan dan menjaga ban tetap dingin.',
      styleTags: ['Late-Race Pace', 'Smooth Cornering', 'Steady'],
      wikiTitle: 'Fabio_Di_Giannantonio',
    ),
    DriverCharacterProfile(
      name: 'Marco Bezzecchi',
      code: 'BEZ',
      number: '72',
      nationality: 'Italia',
      series: 'motogp',
      nickname: 'Bez',
      summary:
          'Pembalap ekspresif asal Italia dengan keberanian tinggi di pengereman serta performa mencolok saat hujan.',
      strengths: [
        'Kepercayaan diri tinggi di lintasan basah',
        'Serangan pengereman tegas di sektor teknis',
        'Kuat menjaga ritme saat memimpin balapan',
      ],
      drivingStyle:
          'Agresif saat masuk tikungan dengan posisi tubuh dinamis untuk mempercepat perpindahan arah chicane.',
      styleTags: ['Wet Specialist', 'Hard Braker', 'Expressive'],
      wikiTitle: 'Marco_Bezzecchi',
    ),
    DriverCharacterProfile(
      name: 'Enea Bastianini',
      code: 'BAS',
      number: '23',
      nationality: 'Italia',
      series: 'motogp',
      nickname: 'La Bestia',
      summary:
          'Spesialis kebangkitan akhir balapan yang terkenal mampu menjaga ban belakang tetap segar saat rival mulai kehabisan grip.',
      strengths: [
        'Manajemen ban belakang terbaik di MotoGP',
        'Serangan mematikan pada 5 lap terakhir',
        'Akselerasi keluar tikungan sangat efisien',
      ],
      drivingStyle:
          'Sabar di awal balapan dengan input gas terkontrol sebelum melancarkan serangan pengereman dalam di lap penutup.',
      styleTags: ['Tyre Whisperer', 'Late-Race Beast', 'Smooth Exit'],
      wikiTitle: 'Enea_Bastianini',
    ),
    DriverCharacterProfile(
      name: 'Maverick Viñales',
      code: 'VIN',
      number: '12',
      nationality: 'Spanyol',
      series: 'motogp',
      nickname: 'Top Gun',
      summary:
          'Pembalap unik yang meraih kemenangan MotoGP bersama tiga pabrikan berbeda berkat kecepatan alami yang luar biasa.',
      strengths: [
        'Ritme lap sangat kencang saat mendapat grip ideal',
        'Adaptasi terbukti di berbagai karakter mesin',
        'Kecepatan tinggi pada tikungan cepat mengalir',
      ],
      drivingStyle:
          'Memanfaatkan corner speed tinggi dan stabilitas ban depan untuk melibas sektor cepat tanpa kehilangan momentum.',
      styleTags: ['Three-Brand Winner', 'Corner Speed', 'Pure Pace'],
      wikiTitle: 'Maverick_Viñales',
    ),
    DriverCharacterProfile(
      name: 'Brad Binder',
      code: 'BIN',
      number: '33',
      nationality: 'Afrika Selatan',
      series: 'motogp',
      nickname: 'Brad Attack',
      summary:
          'Petarung hari Minggu andalan KTM yang terkenal dengan start kilat, pengereman miring spektakuler, dan mental pantang menyerah.',
      strengths: [
        'Comeback impresif dari posisi start tengah',
        'Duel rapat fairing-to-fairing tanpa ragu',
        'Pengereman belakang agresif ala flat-track',
      ],
      drivingStyle:
          'Membiarkan roda belakang meluncur lebar saat mengerem untuk memutar motor tajam dan keluar tikungan dengan cepat.',
      styleTags: ['Sunday Fighter', 'Sideways Braker', 'Hard Duelist'],
      wikiTitle: 'Brad_Binder',
    ),
    DriverCharacterProfile(
      name: 'Fabio Quartararo',
      code: 'QUA',
      number: '20',
      nationality: 'Prancis',
      series: 'motogp',
      nickname: 'El Diablo',
      summary:
          'Juara dunia MotoGP 2021 asal Prancis yang memukau lewat kehalusan corner speed dan pengereman ban depan presisi.',
      strengths: [
        'Corner speed dan garis balap sangat presisi',
        'Feel ban depan luar biasa saat pengereman dalam',
        'Kualifikasi kuat memaksimalkan potensi motor',
      ],
      drivingStyle:
          'Mengalir mulus dengan sudut miring stabil untuk mempertahankan kecepatan tinggi di tengah tikungan.',
      styleTags: ['Corner Speed', 'Front-End Master', 'Smooth Flow'],
      wikiTitle: 'Fabio_Quartararo',
    ),
    DriverCharacterProfile(
      name: 'Álex Rins',
      code: 'RIN',
      number: '42',
      nationality: 'Spanyol',
      series: 'motogp',
      nickname: 'Rins 42',
      summary:
          'Pemenang Grand Prix di sirkuit-sirkuit teknikal seperti COTA dan Phillip Island dengan gaya berkendara sangat luwes.',
      strengths: [
        'Sangat kuat di sirkuit mengalir cepat seperti COTA',
        'Transisi arah cepat dan hemat tenaga ban',
        'Tenang saat bertarung di grup terdepan',
      ],
      drivingStyle:
          'Halus dan ergonomis, menjaga kecepatan lintasan melingkar tanpa membuat ban belakang bekerja terlalu keras.',
      styleTags: ['Flowing Lines', 'COTA Specialist', 'Smooth'],
      wikiTitle: 'Álex_Rins',
    ),
    DriverCharacterProfile(
      name: 'Jack Miller',
      code: 'MIL',
      number: '43',
      nationality: 'Australia',
      series: 'motogp',
      nickname: 'Thriller Miller',
      summary:
          'Pembalap agresif asal Australia yang terkenal sebagai salah satu starter tercepat dan spesialis kondisi lintasan berubah-ubah.',
      strengths: [
        'Start sangat cepat dan agresif di lap awal',
        'Sangat kompetitif di lintasan basah dan setengah kering',
        'Pengalaman luas mengembangkan berbagai motor MotoGP',
      ],
      drivingStyle:
          'Pengereman keras dan gaya agresif di awal lomba untuk langsung merebut ruang udara bersih di depan.',
      styleTags: ['Rain Specialist', 'Rocket Starts', 'Aggressive'],
      wikiTitle: 'Jack_Miller_(motorcyclist)',
    ),
    DriverCharacterProfile(
      name: 'Toprak Razgatlıoğlu',
      code: 'RAZ',
      number: '7',
      nationality: 'Turki',
      series: 'motogp',
      nickname: 'El Turco',
      summary:
          'Juara dunia Superbike tiga kali asal Turki yang melakukan debut sensasional di kelas utama MotoGP 2026 bersama Prima Pramac Yamaha.',
      strengths: [
        'Teknik pengereman ekstrem dan stoppie ikonik jelang apex',
        'Keberanian duel jarak dekat roda-ke-roda di tikungan lambat',
        'Adaptasi cepat terhadap ban Michelin dan aerodinamika MotoGP',
      ],
      drivingStyle:
          'Sangat agresif saat late braking dengan kontrol bagian depan luar biasa untuk memotong jalur lawan dari sisi dalam.',
      styleTags: ['Extreme Braker', '2026 Rookie', 'Stoppie Master'],
      wikiTitle: 'Toprak_Razgatlıoğlu',
    ),
    DriverCharacterProfile(
      name: 'Joan Mir',
      code: 'MIR',
      number: '36',
      nationality: 'Spanyol',
      series: 'motogp',
      nickname: 'Mir 36',
      summary:
          'Juara dunia MotoGP 2020 yang dikenal tangguh dalam pengereman dalam dan konsisten menjaga ritme balapan hari Minggu.',
      strengths: [
        'Pengereman sangat dalam untuk menyalip di apex',
        'Mental juara dan daya juang tinggi',
        'Konsistensi performa sepanjang musim',
      ],
      drivingStyle:
          'Tegas di zona pengereman akhir dan langsung menempatkan motor di sisi dalam untuk mengunci jalur lawan.',
      styleTags: ['Hard Braker', '2020 Champion', 'Sunday Racer'],
      wikiTitle: 'Joan_Mir',
    ),
    DriverCharacterProfile(
      name: 'Luca Marini',
      code: 'MRN',
      number: '10',
      nationality: 'Italia',
      series: 'motogp',
      nickname: 'Maro',
      summary:
          'Pembalap metodis asal Italia yang unggul dalam analisis data telemetri dan konsistensi pengembangan motor pabrikan.',
      strengths: [
        'Analisis teknis dan feedback pengembangan sangat detail',
        'Minim crash dan konsisten menyelesaikan balapan',
        'Pengereman lurus stabil memanfaatkan postur tubuh',
      ],
      drivingStyle:
          'Rapi dan sistematis, mengutamakan stabilitas pengereman serta garis balap konsisten di setiap putaran.',
      styleTags: ['Data-Driven', 'Ultra-Consistent', 'Smooth'],
      wikiTitle: 'Luca_Marini',
    ),
    DriverCharacterProfile(
      name: 'Johann Zarco',
      code: 'ZAR',
      number: '5',
      nationality: 'Prancis',
      series: 'motogp',
      nickname: 'JoJo',
      summary:
          'Juara dunia Moto2 dua kali dan pemenang GP Australia yang ulet menjaga ritme serta tajam di paruh akhir balapan.',
      strengths: [
        'Sangat kuat menjaga ban hingga lap terakhir',
        'Cepat di kondisi basah maupun suhu trek dingin',
        'Pengalaman teknis matang di berbagai pabrikan',
      ],
      drivingStyle:
          'Menggabungkan pengereman progresif dengan garis balap presisi untuk menjaga kestabilan motor saat ban menipis.',
      styleTags: ['Late-Race Pace', 'Wet Specialist', 'Experienced'],
      wikiTitle: 'Johann_Zarco',
    ),
    DriverCharacterProfile(
      name: 'Ai Ogura',
      code: 'OGU',
      number: '79',
      nationality: 'Jepang',
      series: 'motogp',
      nickname: 'Ai',
      summary:
          'Juara dunia Moto2 asal Jepang yang dikenal sangat tenang, disiplin, dan unggul dalam menjaga ritme balapan.',
      strengths: [
        'Ketenangan luar biasa dalam duel penentuan',
        'Manajemen ban rapi pada balapan jarak penuh',
        'Minim kesalahan di bawah tekanan',
      ],
      drivingStyle:
          'Presisi dan efisien, mengutamakan keluar tikungan bersih tanpa membuang traksi roda belakang.',
      styleTags: ['Composed', 'Moto2 Champion', 'Tyre Manager'],
      wikiTitle: 'Ai_Ogura',
    ),
    DriverCharacterProfile(
      name: 'Fermín Aldeguer',
      code: 'ALD',
      number: '54',
      nationality: 'Spanyol',
      series: 'motogp',
      nickname: 'Fermín',
      summary:
          'Talenta muda Spanyol berkecepatan eksplosif yang menonjol lewat keberanian melibas tikungan cepat.',
      strengths: [
        'Kecepatan murni tinggi pada sektor cepat mengalir',
        'Berani melakukan overtake dari jarak jauh',
        'Potensi kuat pada sesi kualifikasi',
      ],
      drivingStyle:
          'Agresif membawa kecepatan masuk tikungan dan cepat beradaptasi pada karakter aerodinamika MotoGP.',
      styleTags: ['Pure Speed', 'Bold Entry', 'Rising Star'],
      wikiTitle: 'Fermín_Aldeguer',
    ),
    DriverCharacterProfile(
      name: 'Diogo Moreira',
      code: 'MOR',
      number: '11',
      nationality: 'Brasil',
      series: 'motogp',
      nickname: 'Moreira 11',
      summary:
          'Juara dunia Moto2 yang promosi ke MotoGP 2026 bersama LCR Honda dan langsung menyabet gelar Rookie of the Year 2026.',
      strengths: [
        'Rookie terbaik MotoGP 2026 dengan konsistensi poin impresif',
        'Ketenangan luar biasa dalam mengelola ban sepanjang balapan',
        'Cepat beradaptasi di sirkuit teknis maupun berkecepatan tinggi',
      ],
      drivingStyle:
          'Halus, terukur, dan lincah saat transisi tikungan cepat dengan kontrol gas sangat presisi saat keluar apex.',
      styleTags: ['2026 Rookie of the Year', 'Smooth Pace', 'Rising Star'],
      wikiTitle: 'Diogo_Moreira_(motorcyclist)',
    ),
    DriverCharacterProfile(
      name: 'Raúl Fernández',
      code: 'FER',
      number: '25',
      nationality: 'Spanyol',
      series: 'motogp',
      nickname: 'Raúl',
      summary:
          'Pembalap Spanyol berbakat dengan kecepatan satu putaran tinggi dan gaya berkendara halus yang menonjol di sirkuit teknikal.',
      strengths: [
        'Kecepatan alami kuat di sesi kualifikasi',
        'Pengereman rapi pada chicane beruntun',
        'Transisi tubuh lincah di tikungan berkecepatan tinggi',
      ],
      drivingStyle:
          'Halus dan responsif, berusaha memaksimalkan kecepatan puncak di tengah tikungan dengan sudut miring terukur.',
      styleTags: ['Natural Pace', 'Agile Lines', 'Smooth'],
      wikiTitle: 'Raúl_Fernández_(motorcyclist)',
    ),
  ];

  static DriverCharacterProfile? findDriver(String name, {String? code}) {
    final normName = _normalize(name);
    final normCode = code?.trim().toUpperCase();

    // 1. Cocokkan nama lengkap terlebih dahulu (agar Marc vs Alex Marquez tidak tertukar)
    for (final p in activeDrivers) {
      final pNorm = _normalize(p.name);
      if (pNorm == normName ||
          (normName.length >= 6 &&
              (normName.contains(pNorm) || pNorm.contains(normName)))) {
        return p;
      }
    }

    // 2. Cocokkan kode 3 huruf
    if (normCode != null && normCode.isNotEmpty) {
      for (final p in activeDrivers) {
        if (p.code == normCode) return p;
      }
    }

    // 3. Cocokkan nama belakang (aman bila tidak ambigu)
    for (final p in activeDrivers) {
      final lastName = _normalize(p.name).split(' ').last;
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
        .replaceAll('ı', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('ñ', 'n')
        .replaceAll('ğ', 'g')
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
      summary:
          'Ikon abadi Formula 1 yang mendefinisikan ulang standar kecepatan kualifikasi dan penguasaan lintasan basah sepanjang sejarah.',
      strengths: [
        'Rekor legendaris 65 pole position di eranya',
        'Penampilan ikonik di hujan deras (Donington 1993 & Monako)',
        'Rivalitas klasik melawan Alain Prost yang mengangkat pamor F1',
      ],
      drivingStyle:
          'Menggunakan teknik throttle-stabbing cepat di tengah tikungan untuk menjaga putaran turbo tetap responsif dan traksi maksimal.',
      styleTags: ['Qualifying Genius', 'Rain Master', 'Throttle-Stabbing'],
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
      summary:
          'Pembangun dinasti emas Scuderia Ferrari dengan lima gelar beruntun (2000–2004) yang mengubah standar kebugaran dan etos kerja F1 modern.',
      strengths: [
        'Tujuh gelar juara dunia dan 91 kemenangan Grand Prix',
        'Mampu mencetak lap secepat kualifikasi beruntun di tengah balapan',
        'Kepemimpinan teknis yang menyatukan insinyur dan strategi tim',
      ],
      drivingStyle:
          'Sangat tajam pada pengereman kiri dan agresif saat masuk tikungan, memaksimalkan keseimbangan mobil di lintasan kering maupun basah.',
      styleTags: ['Relentless Pace', 'Rain Master', 'Dynasty Builder'],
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
      summary:
          'Juara dunia tiga kali yang dikenang lewat ketajaman analisis mekanis dan keberanian luar biasa kembali membalap 42 hari pascakecelakaan Nürburgring 1976.',
      strengths: [
        'Juara dunia bersama dua tim legendaris: Ferrari dan McLaren',
        'Kemampuan diagnosa masalah sasis dan mesin luar biasa akurat',
        'Disiplin kalkulatif mengutamakan poin kejuaraan',
      ],
      drivingStyle:
          'Sangat presisi, terukur, dan minim risiko yang tidak perlu—mengendalikan mobil tepat pada batas mekanisnya.',
      styleTags: ['Mechanical Mind', 'Calculated', 'Unbreakable Grit'],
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
      summary:
          'Ahli strategi empat kali juara dunia yang melaju sangat cepat dengan gaya begitu halus hingga tampak tanpa usaha.',
      strengths: [
        'Empat gelar juara dunia dan 51 kemenangan Grand Prix',
        'Penghematan rem, ban, dan bahan bakar terbaik di eranya',
        'Kecerdasan taktis memenangkan balapan jarak jauh',
      ],
      drivingStyle:
          'Ultra-halus tanpa gerakan setir berlebih, mengorbankan sedikit gaya agresif demi menjaga kecepatan konstan hingga garis finis.',
      styleTags: ['Silky Smooth', 'Race Strategist', 'Tyre Saver'],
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
      summary:
          'Maestro dekade pertama Formula 1 yang merebut lima gelar bersama empat konstruktor berbeda dengan rasio kemenangan 46%.',
      strengths: [
        'Rasio kemenangan Grand Prix tertinggi sepanjang masa (46%)',
        'Juara dunia bersama empat pabrikan berbeda',
        'Comeback legendaris GP Jerman 1957 di Nürburgring',
      ],
      drivingStyle:
          'Mengendalikan drift empat roda dengan keseimbangan pedal gas sempurna pada mobil bermesin depan tanpa bantuan aerodinamika.',
      styleTags: ['Four-Wheel Drift', '46% Win Rate', 'Multi-Team Icon'],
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
      summary:
          'Juara dunia termuda dalam sejarah F1 (2010) yang mengoleksi empat gelar beruntun bersama Red Bull Racing.',
      strengths: [
        'Empat gelar beruntun (2010–2013) dan 53 kemenangan GP',
        'Rekor sembilan kemenangan beruntun pada musim 2013',
        'Dominasi total saat memimpin dari posisi pole',
      ],
      drivingStyle:
          'Menguasai teknik buka gas sangat awal pada era blown-diffuser untuk menciptakan grip belakang ekstra di tengah tikungan.',
      styleTags: ['Early Throttle', 'Pole Machine', 'Front-Runner'],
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
      summary:
          'Bakat murni terbesar era 1960-an yang mendominasi Formula 1 dan menjuarai Indianapolis 500 bersama Team Lotus.',
      strengths: [
        'Kecepatan alami luar biasa di hampir semua jenis mobil balap',
        'Sangat lembut menjaga komponen mekanis mobil Lotus yang rapuh',
        'Memegang rekor Grand Chelem terbanyak selama puluhan tahun',
      ],
      drivingStyle:
          'Sentuhan kemudi selembut bulu dengan koreksi mikro yang membuat mobil tetap meluncur cepat tanpa menggerus ban.',
      styleTags: ['Feather-Light Touch', 'Pure Speed', 'Indy 500 Winner'],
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
      summary:
          'Juara dunia tiga kali yang menaklukkan Nordschleife dalam kabut tebal sekaligus pelopor revolusi keselamatan balap modern.',
      strengths: [
        'Tiga gelar juara dunia dengan gaya balap sangat konsisten',
        'Penguasaan lintasan ekstrem Nürburgring Nordschleife',
        'Memperjuangkan pagar pengaman dan tim medis di sirkuit F1',
      ],
      drivingStyle:
          'Sangat halus dan terukur; hanya menekan pedal gas saat yakin tidak perlu mengangkatnya kembali hingga keluar tikungan.',
      styleTags: ['Velvet Smooth', 'Safety Pioneer', 'Nordschleife'],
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
      summary:
          'Ikon global balap motor dunia dengan sembilan gelar juara across semua kelas dan karier legendaris selama seperempat abad.',
      strengths: [
        '115 kemenangan Grand Prix dan 9 gelar juara dunia',
        'Duel hari Minggu dan pengereman lambat yang legendaris',
        'Karisma global dan pembina generasi baru lewat VR46 Academy',
      ],
      drivingStyle:
          'Memadukan pengereman dalam khas "doctor dangle" dengan pembacaan psikologis lawan yang luar biasa di lap-lap akhir.',
      styleTags: ['Sunday Racecraft', 'Late-Braker', 'Global Icon'],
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
      summary:
          'Pembalap tersukses dalam sejarah Grand Prix motor dengan rekor abadi 15 gelar juara dunia dan 122 kemenangan.',
      strengths: [
        'Pemegang rekor sepanjang masa: 15 gelar dan 122 kemenangan',
        'Dominasi ganda di kelas 350cc dan 500cc secara bersamaan',
        'Stamina dan disiplin tinggi di sirkuit jalan raya era klasik',
      ],
      drivingStyle:
          'Klasik, rapi, dan sangat konsisten menjaga ritme tinggi tanpa memaksakan mesin secara berlebihan.',
      styleTags: ['15x Record Holder', 'Classical Precision', 'Endurance'],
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
      summary:
          'Penguasa kelas 500cc dengan lima gelar beruntun setelah bangkit dari cedera kaki parah lewat inovasi rem belakang jempol.',
      strengths: [
        'Lima gelar juara dunia 500cc berturut-turut (1994–1998)',
        'Pelopor teknologi thumb-brake yang masih dipakai hingga kini',
        'Mentalitas dominan menghancurkan ritme lawan sejak awal lomba',
      ],
      drivingStyle:
          'Mengendalikan tenaga buas mesin 2-tak 500cc dengan posisi tubuh tegak khas dan kontrol slide roda belakang super presisi.',
      styleTags: ['Thumb-Brake Pioneer', '500cc King', 'Iron Will'],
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
      summary:
          'Pembalap berbakat murni asal Australia yang menaklukkan Ducati Desmosedici 2007 dan merebut gelar kedua bersama Honda pada 2011.',
      strengths: [
        'Kecepatan instan sejak lap keluar pit tanpa perlu adaptasi lama',
        'Satu-satunya penakluk Ducati era awal dengan 23 kemenangan',
        'Dominasi enam kemenangan beruntun di Phillip Island',
      ],
      drivingStyle:
          'Menggunakan kontrol gas luar biasa sensitif untuk membelokkan motor lewat slide roda belakang dengan bantuan elektronik minimal.',
      styleTags: ['Rear-Slide Genius', 'Instant Pace', 'Ducati Tamer'],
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
      summary:
          'Juara dunia lima kali yang terkenal dengan gaya "Butter and Hammer"—sangat halus di tikungan namun konstan mematikan lawan.',
      strengths: [
        'Konsistensi waktu lap bagai metronom dalam selisih seperseratus detik',
        'Manuver menyalip ikonik dari sisi luar tikungan',
        'Tiga gelar MotoGP di era persaingan ketat Rossi, Stoner, & Márquez',
      ],
      drivingStyle:
          'Mempertahankan corner speed tertinggi di grid dengan garis melingkar ultra-halus dan posisi badan menyatu bersama motor.',
      styleTags: ['Hammer-Time', 'Corner Speed', 'Outside Passer'],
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
      summary:
          'Teknisi balap sejati dengan tiga gelar dunia kelas ringan dan 31 kemenangan MotoGP yang dihormati seluruh paddock.',
      strengths: [
        'Start balapan super cepat dan presisi',
        'Teknik menegakkan motor lebih awal untuk akselerasi maksimal',
        'Umpan balik teknis kelas atas sebagai pembalap penguji',
      ],
      drivingStyle:
          'Mengatasi keterbatasan postur tubuh lewat kehalusan kontrol gas dan teknik early pick-up keluar tikungan yang menjadi panutan.',
      styleTags: ['Early Pick-Up', 'Throttle Precision', 'Lightning Start'],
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
      summary:
          'Juara dunia 500cc 1993 yang dicintai penggemar berkat aksi pengereman ekstrem dan nomor #34 legendaris bersama Suzuki.',
      strengths: [
        'Salah satu late-braker paling berani dalam sejarah MotoGP',
        'Duel klasik penuh drama melawan Wayne Rainey',
        'Loyalitas penuh membawa Suzuki ke puncak dunia',
      ],
      drivingStyle:
          'Mengambil titik pengereman jauh lebih lambat dari rival demi menutup celah di apex dengan gaya akrobatik penuh nyali.',
      styleTags: ['Extreme Braker', 'Iconic #34', 'Fearless'],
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
      summary:
          'Juara dunia MotoGP 2006 asal Amerika Serikat yang membawa semangat flat-track, ketekunan luar biasa, dan sportivitas tinggi.',
      strengths: [
        'Konsistensi podium luar biasa menjuarai musim 2006',
        'Kemampuan mengendalikan slide belakang dari latar dirt-track',
        'Etos kerja dan kepribadian rendah hati yang dicintai paddock',
      ],
      drivingStyle:
          'Gaya agresif berakar flat-track dengan keberanian menggeser roda belakang dan daya juang tinggi di setiap lap.',
      styleTags: ['Flat-Track Flair', '2006 Champion', 'Relentless Grit'],
      wikiTitle: 'Nicky_Hayden',
      accentColorValue: 0xFFFF6B00,
    ),
  ];

  static List<MotorsportLegend> legendsForSeries(String series) {
    return series == 'f1' ? f1Legends : motoGpLegends;
  }
}
