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
  final String nickname; // Julukan resmi/ikonik sirkuit
  final String description; // 2–3 paragraf sejarah, karakter, ban/rem/aero, cuaca
  final String philosophy; // Filosofi & identitas unik sirkuit
  final List<String> iconicCorners; // Daftar tikungan terkenal & zona overtake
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
    this.nickname = '',
    required this.description,
    this.philosophy = '',
    this.iconicCorners = const [],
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
    nickname: 'Championship Venue',
    description:
        'Tata letak sirkuit kejuaraan dunia yang memadukan zona pengereman berat, rangkaian tikungan berkecepatan menengah, serta lintasan lurus utama yang ideal untuk aksi salip-menyalip.\n\nManajemen suhu ban dan kestabilan pengereman menjadi faktor penentu sepanjang jarak balapan, sementara perubahan arah angin dapat memengaruhi keseimbangan aerodinamika di tikungan cepat.',
    philosophy:
        'Menuntut keseimbangan menyeluruh antara kecepatan puncak di lintasan lurus dan stabilitas sasis di sektor teknis.',
    iconicCorners: ['Turn 1 Braking Zone', 'Main Straight DRS', 'Final Chicane'],
  );

  /// Daftar lengkap 24 sirkuit Formula 1 dan seluruh 22 sirkuit MotoGP
  /// (termasuk 5 sirkuit bersama: COTA, Silverstone, Barcelona, Red Bull Ring, Lusail).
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
      nickname: 'Lakeside Speed Park',
      description:
          'Digunakan untuk Formula 1 sejak 1996, Albert Park adalah sirkuit jalan raya semi-permanen yang mengelilingi danau indah di jantung kota Melbourne. Reprofil lintasan modern menghilangkan chicane lambat dan mengubahnya menjadi trek berkecepatan tinggi dengan empat zona DRS yang aktif memicu duel slipstream.\n\nKarena memakai aspal jalan umum yang jarang dilalui mobil balap, evolusi grip trek meningkat drastis dari Jumat ke Minggu. Dinding pembatas yang rapat, permukaan agak bergelombang, serta angin pesisir Teluk Port Phillip membuat peluang Safety Car selalu tinggi dan strategi pit stop sangat menentukan.',
      philosophy:
          'Albert Park merayakan awal petualangan musim baru dengan atmosfer festival kota. Pembalap harus berani menyapu chicane cepat di atas kerb sambil menjaga presisi milimeter dari tembok pembatas.',
      iconicCorners: [
        'Jones & Brabham (T1–T2)',
        'Lakeside Chicane (T9–T10)',
        'Ascari & Stewart (T11–T12)',
      ],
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
      nickname: 'Desert Night Arena',
      description:
          'Dibangun di tengah gurun Sakhir pada 2004, Bahrain menjadi sirkuit Timur Tengah pertama yang menggelar Formula 1. Karakteristik utamanya adalah aspal berbahan granit kasar yang sangat abrasif, menjadikan manajemen keausan ban belakang sebagai kunci mutlak kemenangan.\n\nBalapan dimulai menjelang malam di bawah ribuan lampu sorot, sehingga suhu aspal turun tajam lebih dari 15°C dibanding sesi latihan siang. Angin gurun yang membawa debu halus kerap mengubah titik pengereman secara tiba-tiba, terutama pada zona pengereman keras menuju Tikungan 1, 4, dan 10.',
      philosophy:
          'Bahrain adalah laboratorium sejati bagi traksi dan efisiensi rem. Sirkuit ini membalas mobil yang mampu menyalurkan tenaga halus saat keluar tikungan lambat tanpa membakar ban belakang.',
      iconicCorners: [
        'Michael Schumacher Turn (T1)',
        'Downhill Off-Camber T10',
        'High-Speed T12',
      ],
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
      nickname: 'Fastest Street Circuit on Earth',
      description:
          'Membentang di tepi Laut Merah, Jeddah Corniche menyandang predikat sirkuit jalan raya tercepat di dunia dengan kecepatan rata-rata menembus 252 km/jam dan hampir 80% putaran dilalui dengan gas penuh. Jumlah 27 tikungannya merupakan yang terbanyak di kalender Formula 1.\n\nRangkaian tikungan buta berkecepatan tinggi yang diapit pagar beton tanpa area run-off menuntut nyali dan refleks luar biasa. Di suhu malam pesisir yang hangat dan lembap, tim memilih paket downforce rendah-menengah agar kompetitif di tiga zona DRS beruntun menjelang garis finis.',
      philosophy:
          'Jeddah adalah ujian adrenalin murni: setiap sentuhan kerb pada kecepatan 260 km/jam bisa berarti waktu lap fantastis atau tabrakan keras ke dinding. Fokus total tanpa kedip adalah harga mati.',
      iconicCorners: [
        'Turn 1–2 Chicane',
        'Blind Esses (T4–T10)',
        'Banked Hairpin T13',
        'Final Hairpin T27',
      ],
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
      nickname: 'Figure-8 Ultimate Test',
      description:
          'Dirancang oleh John Hugenholtz pada 1962 sebagai trek uji Honda, Suzuka adalah satu-satunya sirkuit berbentuk angka delapan di Formula 1 dengan jembatan penyeberangan ikonik. Tata letaknya yang mengalir cepat menjadi panggung berbagai penentuan gelar juara dunia legendaris.\n\nSektor pertama S-Curves menuntut harmoni aerodinamika dan perubahan arah presisi di mana satu kesalahan kecil merusak ritme empat tikungan berikutnya. Gaya lateral ekstrem menguras bahu pembalap dan ban depan kiri, sementara cuaca Jepang yang tak terduga kerap menghadirkan hujan deras penuh drama.',
      philosophy:
          'Bagi para pembalap F1, Suzuka adalah sirkuit terbaik di dunia—sebuah kuil ritme dan komitmen di mana mobil Formula 1 modern menunjukkan batas hukum fisika sesungguhnya.',
      iconicCorners: [
        'S-Curves (T3–T7)',
        'Degner 1 & 2',
        'Spoon Curve',
        '130R',
        'Casio Triangle Chicane',
      ],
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
      nickname: 'The Shang Spiral',
      description:
          'Dirancang terinspirasi karakter aksara Mandarin "Shang" (naik), Shanghai International Circuit dibuka pada 2004 dengan arsitektur grandstand megah dan lintasan lebar yang kaya variasi jalur balap. Ciri paling mencolok adalah lintasan lurus belakang sepanjang 1,17 km menuju pengereman ekstrem Tikungan 14.\n\nKombinasi tikungan spiral kanan T1–T3 yang menyempit terus-menerus membebani ban depan kiri secara brutal (graining), sementara suhu musim semi Shanghai yang sejuk sering menantang tim dalam menjaga jendela suhu kerja ban.',
      philosophy:
          'Shanghai menguji kesabaran sekaligus keberanian: pembalap harus menahan diri di tikungan spiral panjang agar tetap memiliki ban segar untuk melancarkan serangan pengereman di ujung trek lurus raksasa.',
      iconicCorners: [
        'Snail Spiral (T1–T3)',
        'High-Speed T7–T8',
        '1.17 km Back Straight',
        'Turn 14 Hairpin',
      ],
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
      nickname: 'Magic City Street Show',
      description:
          'Mengelilingi Hard Rock Stadium di Florida, Miami International Autodrome memadukan nuansa glamor Amerika dengan tata letak teknis yang mengejutkan. Trek ini memiliki dua kontras ekstrem: sektor mengalir cepat T4–T8 dan lintasan lurus DRS panjang, versus chicane menanjak T14–T15 yang sangat sempit.\n\nPanas terik serta kelembapan tinggi Florida membuat suhu aspal kerap melampaui 50°C, memicu degradasi termal ban dan menguji ketahanan fisik pembalap. Zona pengereman T11 dan T17 menjadi titik favorit untuk aksi salip-menyalip akhir.',
      philosophy:
          'Miami memadukan hiburan modern dan kompromi teknik: mobil harus cukup lincah menaklukkan chicane gigi satu namun tetap licin di udara demi melesat di trek lurus panjang.',
      iconicCorners: [
        'Turn 1 Hairpin',
        'Fast Sweepers (T4–T8)',
        'Tight Uphill Chicane (T14–T15)',
        'Turn 17 Braking Zone',
      ],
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
      nickname: 'Old-School Italian Jewel',
      description:
          'Berdiri di jantung wilayah Emilia-Romagna sejak 1953, Imola adalah sirkuit klasik berlawanan arah jarum jam yang sarat sejarah emosional Formula 1. Lintasan sempit dengan perangkap kerikil (gravel trap) tepat di tepi aspal menghukum kesalahan sekecil apa pun secara instan.\n\nKerb tinggi di Variante Tamburello dan Variante Alta menuntut suspensi mobil yang lentur namun responsif. Karena ruang menyalip terbatas pada trek lurus utama menuju Tamburello, posisi kualifikasi dan strategi undercut pit stop memegang peranan vital.',
      philosophy:
          'Imola mempertahankan jiwa balap jadul yang murni—tanpa ampun, sempit, berirama cepat, dan menuntut keberanian memotong kerb tinggi di antara pepohonan taman kota.',
      iconicCorners: [
        'Variante Tamburello',
        'Tosa Hairpin',
        'Piratella',
        'Acque Minerali',
        'Variante Alta',
      ],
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
      nickname: 'Jewel in the Crown',
      description:
          'Menjadi tuan rumah Grand Prix sejak 1929, jalanan sempit Monte Carlo adalah panggung paling bergengsi dan tak tergantikan dalam sejarah motorsport. Dengan panjang hanya 3,337 km dan 78 putaran, Monaco menuntut setelan downforce maksimal serta sudut belok kemudi khusus untuk menaklukkan Fairmont Hairpin.\n\nTidak ada area run-off di sepanjang pelabuhan; pembalap secara harfiah menyentuh pagar Armco pada kecepatan lebih dari 280 km/jam di terowongan dan Swimming Pool. Kualifikasi Sabtu di Monaco dianggap sebagai momen paling menegangkan dalam satu musim Formula 1.',
      philosophy:
          'Di Monaco, kecepatan bukan sekadar tenaga mesin, melainkan tarian presisi milimeter dan kekuatan mental selama dua jam penuh tanpa satu detik pun kehilangan konsentrasi.',
      iconicCorners: [
        'Sainte Dévote (T1)',
        'Casino Square',
        'Fairmont Hairpin',
        'The Tunnel',
        'Swimming Pool Chicane',
        'La Rascasse',
      ],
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
      nickname: 'Island of Late Brakers',
      description:
          'Terletak di pulau buatan Île Notre-Dame di Sungai Saint Lawrence, sirkuit yang dinamai dari legenda Kanada Gilles Villeneuve ini terkenal sebagai ujian terberat bagi sistem pengereman di Formula 1. Karakter stop-and-go memaksa rem bekerja pada suhu ekstrem di setiap putaran.\n\nMobil membutuhkan stabilitas pengereman tinggi dan traksi kuat keluar dari chicane lambat, sekaligus kemampuan melibas kerb tinggi tanpa kehilangan keseimbangan. Dinding beton dekat dan cuaca Montréal yang sering berubah cepat membuat balapan kerap dipenuhi aksi dramatis.',
      philosophy:
          'Montréal menghadiahi pembalap pemberani yang sanggup mengerem paling telat dan melompati kerb terakhir hanya beberapa sentimeter dari dinding legendaris "Wall of Champions".',
      iconicCorners: [
        'Senna S (T1–T2)',
        'L\'Épingle Hairpin (T10)',
        'Casino Straight',
        'Wall of Champions (T13–T14)',
      ],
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
      nickname: 'The Ultimate Aero Benchmark',
      description:
          'Dibangun menjelang Olimpiade 1992, Barcelona-Catalunya adalah tolok ukur teknis paling akurat di dunia motorsport. Ada pepatah terkenal di paddock: mobil atau motor yang cepat di Barcelona akan kompetitif hampir di seluruh sirkuit lain di kalender.\n\nTikungan kanan panjang berkecepatan tinggi seperti Turn 3 dan Campsa (T9) menyiksa ban depan kiri di F1 sekaligus menguji keawetan sisi kanan ban belakang di MotoGP. Lintasan lurus utama sepanjang 1 km menjadi medan pertempuran slipstream dan pengereman keras menuju Elf Corner (T1).',
      philosophy:
          'Barcelona adalah ujian kejujuran aerodinamika dan sasis. Tidak ada celah untuk menyembunyikan kelemahan paket teknis di tengah tikungan panjang yang terbuka oleh angin Mediterania.',
      iconicCorners: [
        'Elf Corner (T1)',
        'Long Right-Hander T3',
        'Campsa (T9)',
        'La Caixa (T10)',
        'Fast Final Sweeper (T13–T14)',
      ],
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
      nickname: 'Alpine Power Bowl',
      description:
          'Dikelilingi lanskap pegunungan Alpen Styria yang memukau, Red Bull Ring memiliki waktu putaran paling singkat di kalender F1 (di bawah 66 detik) dan hanya 10 tikungan. Namun kesederhanaannya menipu: perbedaan elevasi mencapai 65 meter menuntut tenaga mesin raksasa dan pengereman menanjak yang presisi.\n\nTiga zona DRS beruntun di F1 dan chicane T2 di MotoGP menghasilkan duel salip-menyalip hampir di setiap lap. Batas lintasan (track limits) di dua tikungan kanan terakhir yang cepat serta cuaca pegunungan yang mudah berubah selalu menambah tensi lomba.',
      philosophy:
          'Di Spielberg, tidak ada tempat untuk bersembunyi: waktu lap yang rapat memaksa pembalap tampil sempurna dari lampu padam hingga bendera kotak-kotak di tengah sorak ribuan fans Alpen.',
      iconicCorners: [
        'Niki Lauda Kurve (T1)',
        'Remus / Schlossgold (T3)',
        'Rauch (T4)',
        'Jochen Rindt & Red Bull Mobile (T9–T10)',
      ],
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
      nickname: 'Home of British Motorsport',
      description:
          'Bekas pangkalan udara Perang Dunia II yang menjadi tuan rumah balapan Kejuaraan Dunia Formula 1 pertama sepanjang sejarah pada 1950. Silverstone adalah mahakarya kecepatan tinggi di mana mobil F1 mengalami gaya lateral melebihi 5G secara beruntun.\n\nRangkaian Maggotts, Becketts, dan Chapel adalah salah satu kombinasi tikungan terindah di dunia, menguji efisiensi downforce dan keberanian pembalap. Karena lokasinya terbuka dan datar, angin kencang serta hujan khas Inggris sering mengubah keseimbangan mobil dan motor dari satu lap ke lap berikutnya.',
      philosophy:
          'Silverstone adalah perayaan kecepatan murni dan warisan motorsport. Menaklukkan Copse dan Maggotts-Becketts dengan gas penuh memberikan sensasi magis yang dicintai setiap pembalap.',
      iconicCorners: [
        'Abbey & Farm',
        'Copse Corner',
        'Maggotts–Becketts–Chapel',
        'Hangar Straight & Stowe',
        'Club Corner',
      ],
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
      nickname: 'The Ardennes Rollercoaster',
      description:
          'Terbentang sepanjang 7,004 km di tengah hutan Ardennes, Spa-Francorchamps adalah sirkuit terpanjang dan paling dramatis di Formula 1. Perubahan elevasi lebih dari 100 meter menciptakan tantangan setelan mobil yang dilematis: downforce tipis untuk Kemmel Straight, namun butuh grip kuat untuk sektor tengah yang berliku.\n\nIklim mikro Ardennes terkenal tak terduga—bisa saja hujan turun deras di sektor Pouhon sementara garis start masih kering kerontang. Tanjakan Eau Rouge menuju Raidillon lalu melesat ke Kemmel Straight menghadirkan salah satu pemandangan paling ikonik dalam dunia olahraga.',
      philosophy:
          'Spa adalah ujian tertinggi keberanian dan kelengkapan seorang pembalap. Hanya mereka yang menyatu sempurna dengan mobil dan kondisi alam yang mampu menaklukkan sang raksasa Ardennes.',
      iconicCorners: [
        'La Source Hairpin',
        'Eau Rouge & Raidillon',
        'Kemmel Straight',
        'Pouhon Double-Left',
        'Blanchimont',
        'Bus Stop Chicane',
      ],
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
      nickname: 'Monaco Without Walls',
      description:
          'Menjadi tuan rumah F1 sejak 1986, Hungaroring terletak di lembah alami dekat Budapest sehingga penonton dapat melihat hampir seluruh lintasan dari tribun. Rangkaian 14 tikungan lambat-menengah yang sambung-menyambung nyaris tanpa jeda membuatnya dijuluki "Monaco tanpa dinding".\n\nPanas terik musim panas Hungaria, tingginya kebutuhan downforce, dan sempitnya peluang menyalip di luar Tikungan 1 menjadikan manajemen suhu ban dan strategi pit stop (undercut/overcut) sebagai senjata utama untuk membalikkan keadaan.',
      philosophy:
          'Hungaroring adalah permainan catur berkecepatan tinggi di tengah panas ekstrem—menuntut ketahanan fisik luar biasa, konsistensi ritme, dan kecerdikan taktis tim di pit wall.',
      iconicCorners: [
        'Turn 1 Hairpin',
        'Blind Uphill T4 (Mansell)',
        'Technical Chicane (T6–T7)',
        'Final Long Sweeper (T14)',
      ],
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
      nickname: 'Dunes Rollercoaster',
      description:
          'Bersemayam di antara bukit pasir tepi Laut Utara Belanda sejak 1948, Zandvoort kembali ke Formula 1 dengan renovasi spektakuler berupa dua tikungan miring (banking) hingga 18 derajat—dua kali lebih curam dari Indianapolis Motor Speedway.\n\nLintasan yang sempit, naik-turun, dan dikelilingi pasir pantai yang kerap tertiup angin ke aspal membuat grip berubah cepat. Tarzanbocht (Tikungan 1) adalah panggung utama aksi menyalip dari sisi luar maupun dalam di hadapan lautan pendukung Oranje.',
      philosophy:
          'Zandvoort menggabungkan nostalgia trek klasik sempit dengan inovasi banking modern, memaksa pembalap mencari jalur kreatif di permukaan miring yang penuh g-force.',
      iconicCorners: [
        'Tarzanbocht (T1)',
        'Hugenholtzbocht (Banked T3)',
        'Scheivlak (T7)',
        'Arie Luyendykbocht (18° Banked T14)',
      ],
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
      nickname: 'Temple of Speed',
      description:
          'Dibangun pada 1922 di dalam Taman Kerajaan Monza, sirkuit ini adalah jantung spiritual Formula 1 dan rumah suci para Tifosi. Lebih dari 80% putaran dilalui dengan gas penuh menggunakan paket sayap paling tipis sepanjang musim demi menembus kecepatan puncak di atas 350 km/jam.\n\nKarena downforce sangat minim, mobil terasa ringan dan liar saat melakukan pengereman brutal dari 340 ke 70 km/jam menuju Variante del Rettifilo. Duel slipstream (tow) saat kualifikasi dan balapan kerap melahirkan finis dengan selisih sepersekian detik.',
      philosophy:
          'Monza adalah "Temple of Speed"—monumen abadi kecepatan murni di mana mesin meraung di batas tertinggi, rem membara, dan emosi ratusan ribu Tifosi menggema di bawah podium ikonik.',
      iconicCorners: [
        'Variante del Rettifilo (T1–T2)',
        'Curva Grande',
        'Lesmo 1 & 2',
        'Variante Ascari',
        'Curva Alboreto (Parabolica)',
      ],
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
      nickname: 'Land of Fire Street Duel',
      description:
          'Baku menyajikan kontras paling ekstrem di seluruh kalender F1: sektor Kota Tua abad pertengahan yang lebarnya hanya 7,6 meter di tikungan Kastel (T8), disusul lintasan lurus tepi Laut Kaspia sepanjang 2,2 km yang ditempuh gas penuh selama lebih dari 20 detik.\n\nTim harus menemukan kompromi aerodinamika rumit agar tidak lamban di trek lurus namun tetap stabil mengerem di tikungan 90 derajat yang licin. Angin kencang dan tingginya risiko insiden membuat Baku nyaris selalu menghasilkan balapan paling tak terduga sepanjang musim.',
      philosophy:
          'Di Baku, balapan tidak pernah selesai sebelum bendera finis berkibar. Satu kesalahan di sektor Kastel atau satu Safety Car di lap akhir sanggup mengubah seluruh podium.',
      iconicCorners: [
        'Turn 1–3 90° Braking Zones',
        'Castle Section (T8–T10)',
        '2.2 km Caspian Straight',
        'High-Speed T16–T20',
      ],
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
      nickname: 'Original F1 Night Race',
      description:
          'Mempelopori era balapan malam Formula 1 pada 2008, Marina Bay adalah ujian ketahanan fisik terberat sepanjang musim. Pembalap dapat kehilangan hingga 3 kg cairan tubuh dalam hampir dua jam balapan di tengah suhu kokpit 50°C dan kelembapan tropis di atas 75%.\n\nPermukaan aspal kota yang bergelombang, dinding beton tanpa celah, serta pengereman berulang di 19 tikungan menuntut pendinginan rem dan konsentrasi tinggi. Peluang Safety Car yang secara historis hampir selalu muncul menjadikan fleksibilitas strategi pit sangat krusial.',
      philosophy:
          'Marina Bay adalah maraton fisik dan mental di bawah gemerlap cakrawala kota. Pemenang di Singapura bukan hanya yang tercepat, melainkan yang paling tangguh menjaga ketajaman di lap ke-60.',
      iconicCorners: [
        'Sheares (T1–T3)',
        'Memorial Corner (T7)',
        'Anderson Bridge (T13)',
        'Final Waterfront Sweep',
      ],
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
      nickname: 'Texas Modern Masterpiece',
      description:
          'Dibuka pada 2012 di Austin, Texas, COTA memadukan inspirasi dari sirkuit-sirkuit terhebat dunia: rangkaian esses ala Silverstone/Suzuka, sektor stadion ala Hockenheim, dan tikungan panjang multi-apex ala Istanbul Park.\n\nIkon utamanya adalah tanjakan curam 41 meter menuju Tikungan 1 yang sangat lebar, memungkinkan banyak jalur saat start maupun menyalip. Permukaan aspal yang bergelombang akibat tanah liat Texas menuntut suspensi kokoh dan fisik prima, terutama bagi rider MotoGP yang melibas 20 tikungan berlawanan arah jarum jam.',
      philosophy:
          'COTA dirancang untuk tontonan balap modern: lebar, dramatis, penuh elevasi, dan memaksa pembalap menguasai setiap jenis tikungan dalam satu putaran komplet.',
      iconicCorners: [
        'Big Red Uphill (T1)',
        'High-Speed Esses (T3–T6)',
        '1.2 km Back Straight & T12',
        'Multi-Apex T16–T18',
      ],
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
      nickname: 'High-Altitude Fiesta',
      description:
          'Berada di ketinggian 2.285 meter di atas permukaan laut, Mexico City menghadirkan tantangan fisika unik yang tidak ada duanya di Formula 1. Kerapatan udara 25% lebih tipis membuat mobil melesat sangat cepat di trek lurus 1,2 km meski memakai sayap downforce setara Monaco.\n\nUdara tipis juga menyiksa sistem pendinginan mesin, rem, dan turbocharger yang harus berputar jauh lebih kencang demi menjaga tenaga. Memasuki sektor lambat stadion bisbol Foro Sol di hadapan puluhan ribu fans Meksiko menciptakan atmosfer paling meriah di dunia balap.',
      philosophy:
          'Mexico City adalah pertarungan melawan ketinggian: grip mekanis rendah membuat mobil meluncur lincah, sementara gemuruh stadion Foro Sol mengubah setiap lap menjadi pesta motorsport.',
      iconicCorners: [
        '1.2 km Main Straight & T1–T3',
        'Fast Esses (T7–T11)',
        'Foro Sol Stadium Section (T12–T15)',
        'Peraltada (T17)',
      ],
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
      nickname: 'The Theatre of Drama',
      description:
          'Dibangun pada 1940 di antara dua danau kota São Paulo, Interlagos adalah salah satu sirkuit paling dicintai sepanjang masa. Berlawanan arah jarum jam dengan panjang kompak 4,3 km, trek ini memadukan sektor tengah yang berliku teknis dengan tanjakan panjang gas penuh dari Junção hingga garis finis.\n\nCuaca tropis dataran tinggi São Paulo terkenal bisa berubah dari terik ke badai hujan dalam hitungan menit. Tak terhitung banyaknya duel gelar juara dunia, comeback heroik, dan kejutan luar biasa yang lahir di aspal legendaris ini.',
      philosophy:
          'Interlagos adalah teater drama sejati Formula 1: lintasan yang mengalir alami, selalu membuka peluang menyalip di Senna S dan Descida do Lago, serta penuh energi rakyat Brasil.',
      iconicCorners: [
        'Senna S (T1–T2)',
        'Curva do Sol',
        'Descida do Lago (T4)',
        'Ferradura & Laranjinha',
        'Subida dos Boxes',
      ],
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
      nickname: 'Neon Slipstream Boulevard',
      description:
          'Menyusuri langsung jantung Las Vegas Boulevard melewati hotel-hotel ikonik dan The Sphere, sirkuit malam ini menawarkan lintasan lurus 1,9 km yang memungkinkan mobil F1 melampaui 350 km/jam dengan paket downforce ultra-rendah.\n\nTantangan terbesarnya justru datang dari suhu malam gurun Nevada yang dingin (sering di bawah 12°C), membuat pemanasan ban dan pencegahan graining sangat sulit. Efek slipstream masif menjelang chicane T14 hampir selalu menjamin aksi salip-menyalip beruntun hingga garis finis.',
      philosophy:
          'Las Vegas memadukan spektakel neon dengan strategi slipstream murni: pembalap yang mampu menjaga suhu ban tetap hidup di malam dingin akan menguasai duel kecepatan tinggi di The Strip.',
      iconicCorners: [
        'Turn 1–4 Opening Complex',
        'Sphere Sweeper (T5–T9)',
        '1.9 km Las Vegas Strip',
        'Turn 14–16 Chicane',
      ],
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
      nickname: 'Floodlit Desert Flow',
      description:
          'Dibangun pada 2004 di pinggiran Doha, Lusail terkenal sebagai pelopor balapan malam MotoGP sejak 2008 sebelum bergabung ke kalender Formula 1. Sirkuit ini didominasi tikungan kanan menengah hingga cepat yang saling mengalir tanpa henti, disatukan oleh lintasan lurus utama sepanjang 1,068 km.\n\nGaya lateral konstan di sektor T12–T14 memberikan beban luar biasa pada ban depan kiri di F1, sementara angin gurun yang meniup pasir halus ke aspal menuntut ketelitian tinggi. Bagi MotoGP, balapan malam Lusail selalu menghadirkan duel ketat slipstream hingga tikungan terakhir.',
      philosophy:
          'Lusail adalah simfoni kecepatan mengalir di bawah sorotan lampu gurun—menghadiahi garis balap ultra-halus dan kestabilan aerodinamika di tikungan berkecepatan tinggi.',
      iconicCorners: [
        '1.06 km Main Straight & T1',
        'Fast Flowing T4–T5',
        'Triple Right-Hander (T12–T14)',
        'Final Corner T16',
      ],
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
      nickname: 'Twilight Season Finale',
      description:
          'Dirancang di Pulau Yas dengan latar hotel ikonik yang menyala warna-warni dan dermaga kapal pesiar, Yas Marina secara tradisional menjadi panggung penutup musim Formula 1. Transisi balapan dari senja matahari terbenam menuju malam penuh membuat suhu aspal turun signifikan di tengah lomba.\n\nReprofil lintasan modern mempercepat hairpin T5 dan mengubah sektor T9 menjadi tikungan kiri miring berkecepatan tinggi yang meningkatkan ritme dan peluang overtake setelah dua trek lurus DRS panjang.',
      philosophy:
          'Yas Marina adalah panggung klimaks musim Formula 1: memadukan kemegahan arsitektur modern dengan tuntutan traksi sektor hotel dan duel pengereman di bawah cahaya malam.',
      iconicCorners: [
        'Turn 5 Hairpin',
        'Two Back-to-Back DRS Straights',
        'Banked Marsa Corner (T9)',
        'W Hotel Underpass (T12–T14)',
      ],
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
      nickname: 'Thunder Castle Showdown',
      description:
          'Dirancang oleh Hermann Tilke di timur laut Thailand dan masuk kalender MotoGP sejak 2018, Chang International Circuit memiliki karakter unik yang terbagi dua: sektor awal penuh trek lurus panjang dan pengereman ekstrem, disusul sektor kedua yang mengalir cepat dan teknis.\n\nPanas terik serta kelembapan tinggi Thailand—atau hujan monsun tiba-tiba—menguji manajemen ban belakang dan pendinginan mesin. Tikungan terakhir (T12) berupa hairpin tajam tepat sebelum garis finis telah berkali-kali melahirkan aksi block-pass legendaris di lap penutup.',
      philosophy:
          'Buriram adalah arena adu nyali pengereman dan traksi. Tidak ada keunggulan yang aman sebelum melewati hairpin terakhir di hadapan tribun penuh penonton Asia Tenggara.',
      iconicCorners: [
        'Turn 1 Hard Braking',
        '1 km Back Straight & T3 Hairpin',
        'Fast Flowing T4–T8',
        'Final Hairpin T12',
      ],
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
      nickname: 'South American Speed Bowl',
      description:
          'Terletak di tepi danau di utara Argentina, Termas de Río Hondo adalah lintasan lebar berkecepatan tinggi yang memanjakan gaya berkendara agresif dan penuh slide. Karena jarang digunakan sepanjang tahun, kondisi aspal awalnya berdebu dan licin sebelum grip berkembang cepat saat balapan.\n\nLintasan lurus belakang sepanjang 1,076 km menuju pengereman keras Tikungan 5 menjadi zona overtake utama, sementara rangkaian tikungan panjang T6–T11 menuntut stabilitas ban belakang agar motor tidak kehilangan traksi di paruh akhir lomba.',
      philosophy:
          'Termas merayakan semangat balap Amerika Selatan yang ekspresif—lebar, cepat, dan menuntut kepekaan tinggi mengendalikan slide ban belakang di aspal dengan grip berubah-ubah.',
      iconicCorners: [
        'Turn 1 Sweeper',
        '1.07 km Back Straight & T5',
        'Long Left-Hander T6',
        'Final Braking T13',
      ],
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
      nickname: 'The Spanish Coliseum',
      description:
          'Beroperasi sejak 1985 dan menjadi rumah tetap Grand Prix Spanyol, Jerez adalah salah satu panggung paling sakral dalam sejarah MotoGP. Tata letaknya yang kompak di perbukitan Andalusia membuat atmosfer penonton di tikungan Nieto–Peluqui terasa seperti stadion sepak bola.\n\nDua tikungan kanan cepat berturut-turut di sektor akhir (Crivillé dan Ferrari) menuntut keberanian penuh dan feel ban depan prima sebelum pengereman legendaris menuju Curva Jorge Lorenzo (T13), tempat puluhan duel lap terakhir yang tercatat dalam sejarah MotoGP.',
      philosophy:
          'Jerez adalah jantung budaya MotoGP Spanyol: kompak, teknikal, tanpa ruang bernapas, dan selalu ditentukan oleh keberanian pengereman di tikungan terakhir.',
      iconicCorners: [
        'Expo 92 (T1)',
        'Dry Sack Hairpin (T6)',
        'Ángel Nieto & Peluqui (T9–T10)',
        'Crivillé & Ferrari (T11–T12)',
        'Curva Jorge Lorenzo (T13)',
      ],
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
      nickname: 'Stop-and-Go French Classic',
      description:
          'Berbagi garis start dan sektor Dunlop yang terkenal dengan sirkuit legendaris 24 Hours of Le Mans, Circuit Bugatti menyuguhkan balapan MotoGP paling padat penonton di kalender. Karakter stop-and-go dengan sembilan tikungan kanan dan banyak chicane gigi rendah menguji kestabilan rem depan dan akselerasi keluar tikungan.\n\nCuaca musim semi Prancis yang dingin dan kerap berubah hujan secara mendadak membuat pemilihan kompon ban depan sangat kritis, terutama di Dunlop Chicane dan tikungan Garage Vert.',
      philosophy:
          'Le Mans adalah ujian disiplin pengereman dan traksi: motor yang stabil saat berhenti mendadak dan cepat menegakkan badan keluar chicane akan berjaya di hadapan ratusan ribu fans Prancis.',
      iconicCorners: [
        'Courbe Dunlop & Chicane (T1–T4)',
        'La Chapelle (T6)',
        'Musée (T7)',
        'Garage Vert (T8)',
        'Raccordement (T13–T14)',
      ],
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
      nickname: 'The Corkscrew of Spain',
      description:
          'Berada di wilayah semi-gurun Alcañiz, MotorLand Aragón adalah salah satu trek paling teknis dan menantang di MotoGP. Berarah berlawanan jarum jam dengan 10 tikungan kiri, sirkuit ini memadukan sektor naik-turun curam ala Corkscrew (T8–T9) dengan lintasan lurus belakang sepanjang 968 meter.\n\nDinding batu khas di luar sektor akhir dan perubahan suhu aspal yang cepat menuntut keseimbangan sempurna antara kelincahan di sektor teknis dan stabilitas pengereman keras dari 345 km/jam menuju Tikungan 16.',
      philosophy:
          'Aragón adalah surga bagi spesialis tikungan kiri dan pengontrol ban belakang: setiap kombinasi tikungan mengalir menuntut presisi posisi tubuh dan keberanian di turunan curam.',
      iconicCorners: [
        'Turn 1 Hard Braking',
        'Spanish Corkscrew (T8–T9)',
        'Fast Left T10',
        '968m Back Straight & T16',
      ],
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
      nickname: 'Cathedral of Speed',
      description:
          'Terhampar di lembah hijau perbukitan Toscana, Mugello dianggap banyak rider sebagai sirkuit terindah sekaligus paling memacu adrenalin di dunia. Lintasan lurus utamanya sepanjang 1,141 km memiliki punuk kecil di mana motor MotoGP melesat lebih dari 360 km/jam sebelum rem ekstrem ke San Donato.\n\nRangkaian chicane cepat Casanova-Savelli diikuti dua tikungan kanan menanjak Arrabbiata 1 & 2 menuntut perubahan arah fisik super cepat dan keberanian menjaga kecepatan di puncak bukit buta.',
      philosophy:
          'Mugello adalah "Cathedral of Speed"—perpaduan keindahan alam Italia, raungan mesin 360 km/jam, dan ujian keberanian murni di tikungan cepat tanpa ampun.',
      iconicCorners: [
        'San Donato (T1)',
        'Casanova–Savelli (T6–T7)',
        'Arrabbiata 1 & 2 (T8–T9)',
        'Bucine (T15)',
      ],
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
      nickname: 'Cathedral of Motorcycling',
      description:
          'Satu-satunya venue yang selalu menggelar Kejuaraan Dunia Grand Prix motor sejak musim perdana 1949 (kecuali 2020), TT Circuit Assen menyandang gelar abadi "The Cathedral of Motorcycling". Lintasan sempit ber-camber dengan tikungan super cepat yang mengalir menjadikannya surga corner speed.\n\nPembalap dituntut menjaga ritme tinggi melibas Strubben, Meeuwenmeer, hingga Ramshoek yang ditempuh di atas 240 km/jam, sebelum memasuki chicane terakhir Geert Timmer yang telah melahirkan puluhan finis legendaris.',
      philosophy:
          'Assen adalah katedral suci balap motor dunia: tempat di mana kehalusan mengalir di tikungan cepat berpadu dengan drama pengereman terakhir menuju garis finis.',
      iconicCorners: [
        'Haarbocht (T1)',
        'Strubben Hairpin (T5)',
        'Meeuwenmeer (T12)',
        'Ramshoek (T15)',
        'Geert Timmer Chicane (T16–T18)',
      ],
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
      nickname: 'The Left-Turn Fortress',
      description:
          'Menjadi trek terpendek di kalender MotoGP (3,671 km), Sachsenring terkenal dengan tata letaknya yang sangat asimetris: 10 tikungan kiri berbanding hanya 3 tikungan kanan. Sebagian besar putaran dihabiskan dalam posisi miring ke kiri dengan beban termal ekstrem pada sisi kiri ban.\n\nTantangan paling menakutkan adalah Tikungan 11 ("The Waterfall"), tikungan kanan menurun buta super cepat yang muncul setelah tujuh tikungan kiri beruntun—sehingga sisi kanan ban sering mendingin dan rawan memicu highside brutal.',
      philosophy:
          'Sachsenring adalah ujian penguasaan tikungan kiri dan kontrol suhu ban asimetris. Hanya rider yang berani menaklukkan "The Waterfall" dengan presisi penuh yang mampu mendominasi Jerman.',
      iconicCorners: [
        'Omega Complex (T1–T3)',
        'Continuous Lefts (T4–T10)',
        'The Waterfall (T11)',
        'Sachsenkurve (T12)',
      ],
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
      nickname: 'The Moravian Amphitheatre',
      description:
          'Terletak di mangkuk alami perbukitan hijau Ceko, Automotodrom Brno adalah salah satu sirkuit paling klasik dan dicintai pembalap MotoGP. Lebar lintasan mencapai 15 meter memungkinkan garis balap beragam serta duel salip-menyalip bersih dari berbagai sudut.\n\nPerubahan elevasi drastis—turunan panjang di sektor tengah lalu tanjakan terjal penuh tenaga di sektor akhir—menuntut mesin bertenaga, pengereman stabil menuruni bukit, dan keberanian membawa corner speed tinggi.',
      philosophy:
          'Brno adalah mahakarya aliran alami: lebar, bergelombang, dan menghadiahi motor serta rider yang mampu memadukan corner speed tinggi dengan tenaga mesin di tanjakan panjang.',
      iconicCorners: [
        'Turn 1–3 Opening Sweep',
        'Schwantz Curve (T5)',
        'Downhill Stadium Esses (T8–T10)',
        'Uphill Final Chicane (T13–T14)',
      ],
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
      nickname: 'Lakeside Technical Arena',
      description:
          'Berjarak singkat dari Danau Balaton yang ikonik di Hungaria, Balaton Park membawa kembali Grand Prix motor ke negara tersebut dengan fasilitas modern berstandar FIM Grade A. Tata letaknya yang berlawanan arah jarum jam menampilkan kombinasi chicane rapat dan zona pengereman kuat.\n\nKarena banyak tikungan lambat-menengah yang sambung-menyambung, kelincahan perpindahan arah motor, manajemen anti-wheelie saat akselerasi, serta ketepatan pengereman menjadi penentu catatan waktu.',
      philosophy:
          'Balaton Park mewakili generasi baru sirkuit teknikal Eropa: kompak, menuntut kelincahan tinggi, dan membuka peluang duel jarak dekat yang intens bagi seluruh grid.',
      iconicCorners: [
        'Turn 1 Braking Zone',
        'Technical Mid-Chicane (T5–T7)',
        'Double-Left Sweeper (T11–T12)',
        'Final Hairpin Complex',
      ],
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
      nickname: 'Riders\' Land Arena',
      description:
          'Terletak di pesisir Adriatik hanya beberapa kilometer dari kampung halaman banyak bintang MotoGP Italia dan dinamai untuk menghormati mendiang Marco Simoncelli. Misano dikenal dengan aspal ber-grip sangat tinggi yang memicu sudut kemiringan ekstrem.\n\nTata letaknya menggabungkan pengereman keras gigi rendah (Quercia & Tramonto) dengan tikungan kanan legendaris Curvone (T11) yang dilibas pada gigi lima dengan kecepatan lebih dari 250 km/jam tanpa ragu.',
      philosophy:
          'Misano adalah rumah emosional motorsport Italia: datar, cepat, ber-grip tinggi, dan menguji nyali total saat memasuki Curvone dengan gas terbuka lebar.',
      iconicCorners: [
        'Variante del Parco (T1–T3)',
        'Curva della Quercia (T8)',
        'Curva del Tramonto (T10)',
        'Curvone (T11)',
        'Curva del Carro (T14)',
      ],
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
      nickname: 'The Braking Battlefield',
      description:
          'Dibangun oleh Honda di perbukitan Tochigi pada 1997, Motegi menyandang reputasi sebagai sirkuit paling brutal bagi sistem rem MotoGP—sampai-sampai cakram rem karbon berukuran terbesar (355 mm) wajib dipakai di sini.\n\nKarakter stop-and-go memaksa rider melakukan pengereman keras berulang dari 310 ke 70 km/jam, puncaknya di turunan tajam menuju 90 Degree Corner (T11) yang selalu menjadi titik overtake paling dramatis. Cuaca musim gugur Jepang juga sering membawa kabut dan hujan deras.',
      philosophy:
          'Motegi adalah medan perang rem dan akselerasi: siapa yang mampu menghentikan motor paling telat tanpa mengangkat ban belakang lalu melesat keluar apex akan menguasai Jepang.',
      iconicCorners: [
        'Turn 1–2 Braking',
        'V-Corner (T5)',
        'Downhill 90° Corner (T11)',
        'Victory Corner (T14)',
      ],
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
      nickname: 'Tropical Technical Flow',
      description:
          'Terletak di tepi pantai berpasir putih Kuta Lombok dengan latar perbukitan hijau, Pertamina Mandalika langsung menjadi salah satu sirkuit paling memikat di kalender MotoGP sejak debutnya pada 2022. Tata letaknya menampilkan 17 tikungan mengalir cepat yang mengutamakan ritme dan kelincahan.\n\nSuhu aspal tropis yang kerap menembus 55°C hingga 60°C—ditambah kelembapan tinggi dan potensi hujan deras tropis—menuntut manajemen ban khusus serta daya tahan fisik prima dari setiap rider sepanjang 27 putaran.',
      philosophy:
          'Mandalika memadukan eksotisme tropis Indonesia dengan tantangan ritme cepat: sektor T5 hingga T10 menuntut perpindahan arah lincah tanpa memutus momentum kecepatan.',
      iconicCorners: [
        'Turn 1 High-Speed Entry',
        'Flowing Esses (T5–T9)',
        'Turn 10 Braking Zone',
        'Fast Right Sweeper (T12–T13)',
        'Final Hairpin T16–T17',
      ],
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
      nickname: 'Oceanic Slide Paradise',
      description:
          'Berdiri di tepi tebing menghadap langsung Selat Bass, Phillip Island adalah sirkuit paling spektakuler dan tercepat secara rata-rata di kalender MotoGP. Tanpa satu pun chicane lambat, motor melesat mengalir di tikungan kiri super cepat yang menyiksa sisi kiri ban belakang.\n\nAngin laut yang kencang dan dingin, cuaca Australia yang bisa berganti empat musim dalam satu hari, serta kontrol slide roda belakang di Stoner Corner (T3) menjadikan setiap balapan di sini sebagai tontonan klasik penuh drama.',
      philosophy:
          'Phillip Island adalah surga murni bagi penunggang motor sejati: tempat di mana keberanian membuka gas saat ban belakang meluncur di tepi samudra memisahkan sang legenda dari yang lain.',
      iconicCorners: [
        'Doohan Corner (T1)',
        'Stoner Corner (T3)',
        'Siberia (T6)',
        'Lukey Heights (T9)',
        'MG Corner (T10)',
      ],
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
      nickname: 'The Tropical Testbed',
      description:
          'Menjadi lokasi utama tes pramusim MotoGP sekaligus tuan rumah GP Malaysia sejak 1999, Sepang menawarkan paket lengkap: lintasan super lebar, tikungan cepat mengalir (T5–T6), hairpin teknikal, serta dua lintasan lurus paralel sepanjang 920 meter yang hanya dipisahkan oleh Tikungan 15.\n\nPanas menyengat dan kelembapan khatulistiwa menguras fisik pembalap sekaligus memanaskan suhu ban dan rem hingga batas kritis, sementara badai hujan sore sering menambah ketidakpastian balapan.',
      philosophy:
          'Sepang adalah cermin sejati kekuatan motor MotoGP: jalurnya yang lebar mengundang beragam gaya balap dan duel overtake berbalas di dua trek lurus kembar.',
      iconicCorners: [
        'Turn 1–2 Hairpin Complex',
        'High-Speed T5–T6',
        'Turn 9 Hairpin',
        'Twin Straights & Turn 15',
      ],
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
      nickname: 'The Algarve Rollercoaster',
      description:
          'Berada di perbukitan selatan Portugal, Portimão langsung memikat penggemar MotoGP sejak 2020 berkat kontur elevasi ekstremnya yang menyerupai rollercoaster. Puncak bukit buta membuat roda depan motor kerap terangkat (wheelie) pada kecepatan di atas 250 km/jam.\n\nTurunan curam menuju Tikungan 1 dari kecepatan puncak 340 km/jam serta tikungan akhir Galp (T15) yang menurun cepat menuntut kontrol elektronik anti-wheelie presisi, keberanian pengereman, dan kekuatan fisik bagian atas tubuh rider.',
      philosophy:
          'Portimão adalah tantangan gravitasi: rider harus menari di atas puncak bukit buta dan turunan curam di mana motor terus-menerus ingin terlepas dari aspal.',
      iconicCorners: [
        'Downhill Turn 1 Braking',
        'Hairpin Turn 5',
        'Blind Crest Craig Jones (T9)',
        'Fast Downhill Galp (T15)',
      ],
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
      nickname: 'The Season Finale Amphitheatre',
      description:
          'Dirancang dengan konsep amfiteater unik pada 1999 sehingga lebih dari 100.000 penonton dapat menyaksikan seluruh lintasan dari tempat duduknya, Circuit Ricardo Tormo adalah panggung penutup musim MotoGP yang penuh tensi.\n\nBerarah berlawanan jarum jam dengan 9 tikungan kiri yang rapat dan ruang salip terbatas, Valencia memaksa rider melakukan pengereman tajam di Tikungan 1 (Aspar) dan Tikungan 14 (Adrián Campos) yang telah berkali-kali menentukan juara dunia MotoGP.',
      philosophy:
          'Valencia adalah stadion puncak drama akhir tahun: rapat, berisik, penuh tekanan, dan tidak memberi ruang sedikit pun bagi kesalahan saat gelar juara dunia dipertaruhkan.',
      iconicCorners: [
        'Curva Aspar (T1)',
        'Curva Doohan (T2)',
        'Curva Ángel Nieto (T6)',
        'Fast Left T13',
        'Curva Adrián Campos (T14)',
      ],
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
      nickname: defaultCircuit.nickname,
      description: defaultCircuit.description,
      philosophy: defaultCircuit.philosophy,
      iconicCorners: defaultCircuit.iconicCorners,
    );
  }
}
