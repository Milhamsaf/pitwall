class DriverCharacterProfile {
  final String name;
  final String code;
  final String number;
  final String nationality;
  final String series; // 'f1' or 'motogp'
  final String nickname;
  final String summary; // Bio panjang (2 paragraf)
  final String racingPhilosophy; // Filosofi & pendekatan mental balap
  final List<String> strengths;
  final String drivingStyle;
  final List<String> styleTags;
  final String wikiTitle;
  /// Nama file foto potret terkurasi (2025/2026) di Wikimedia Commons
  /// agar seragam/livery sesuai tim musim 2026 dan tidak menampilkan foto lawas.
  final String? commonsPortraitFile;

  const DriverCharacterProfile({
    required this.name,
    required this.code,
    required this.number,
    required this.nationality,
    required this.series,
    required this.nickname,
    required this.summary,
    this.racingPhilosophy = '',
    required this.strengths,
    required this.drivingStyle,
    required this.styleTags,
    required this.wikiTitle,
    this.commonsPortraitFile,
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
    // ---------- FORMULA 1 (22 DRIVERS) ----------
    DriverCharacterProfile(
      name: 'Max Verstappen',
      code: 'VER',
      number: '1',
      nationality: 'Belanda',
      series: 'f1',
      nickname: 'Super Max',
      summary:
          'Pembalap termuda yang pernah memulai sekaligus memenangkan Grand Prix Formula 1, kini menjelma menjadi salah satu juara dunia paling dominan di era modern. Tumbuh dalam lingkungan balap ekstrem sejak kecil, Max dikenal memiliki naluri kecepatan alami yang nyaris instan di lintasan kering maupun hujan.\n\nDi balik agresivitasnya saat duel roda-ke-roda, Verstappen memiliki ketenangan kalkulatif layaknya pembalap sim-racing perfeksionis—sanggup mencetak catatan waktu identik hingga seperseratus detik secara beruntun sepanjang stint balapan.',
      racingPhilosophy:
          '“Selalu serang batas maksimal sejak lap pertama.” Max percaya bahwa mengendalikan bagian depan mobil yang sangat tajam (oversteery) adalah cara tercepat memutar mobil di apex, meski menuntut refleks koreksi luar biasa.',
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
      nickname: 'Last Lap Lando',
      summary:
          'Bintang utama McLaren asal Inggris yang berkembang dari rookie karismatik menjadi penantang gelar juara dunia papan atas. Lando terkenal memiliki kecepatan luar biasa pada tikungan medium-cepat serta daya ledak pada putaran-putaran penutup balapan.\n\nKesetiaannya membangun kembali kejayaan McLaren dari papan tengah hingga ke puncak konstruktor membentuk mentalitas analitis yang kritis terhadap diri sendiri sekaligus sangat presisi membaca perkembangan strategi di hari Minggu.',
      racingPhilosophy:
          'Memadukan ketenangan menjaga umur ban di paruh awal stint dengan serangan penuh di lap-lap penentu—mengalir sehalus mungkin di apex agar kecepatan keluar tikungan selalu maksimal.',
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
          'Putra asli Monte Carlo yang dijuluki "Il Predestinato" (Sang Terpilih) oleh para Tifosi sejak promosi cepatnya ke Scuderia Ferrari. Charles memiliki salah satu bakat satu-putaran tercepat di sejarah modern F1, dengan koleksi pole position impresif bahkan saat mobilnya bukan yang tercepat di grid.\n\nKemenangan emosional di kandangnya sendiri di Monako serta di hadapan Tifosi di Monza menegaskan statusnya sebagai ikon Ferrari masa kini yang berani menantang batas dinding sirkuit jalan raya.',
      racingPhilosophy:
          'Mendorong mobil tepat di tepi jurang saat kualifikasi dan mencari celah pengereman terakhir di hari Minggu—menggabungkan keberanian jalan raya dengan kecintaan total pada kesempurnaan satu lap.',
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
      nickname: 'The Iceman 2.0',
      summary:
          'Pembalap muda Australia yang menyapu bersih gelar Formula Renault, Formula 3, dan Formula 2 secara beruntun sebelum mencuri perhatian di Formula 1. Oscar dikenal di seluruh paddock karena ketenangan dinginnya di radio tim, bahkan ketika bertarung memperebutkan kemenangan Grand Prix.\n\nMeski baru beberapa musim di kelas premier, kematangan racecraft dan keberaniannya melakukan manuver overtake tegas dari sisi luar membuatnya disegani sebagai calon juara dunia masa depan.',
      racingPhilosophy:
          'Emosi tidak menambah kecepatan. Oscar mengandalkan ketenangan absolut, eksekusi klinis tanpa gerakan sia-sia, dan keberanian mengambil celah pertama yang terbuka.',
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
      nickname: 'Sir Lewis / The Hammer',
      summary:
          'Pemegang rekor kemenangan Grand Prix, pole position, dan podium terbanyak sepanjang sejarah Formula 1 dengan tujuh gelar juara dunia. Karier ikoniknya membentang dari debut sensasional bersama McLaren, era dominasi historis bersama Mercedes, hingga babak baru legendaris berseragam merah Scuderia Ferrari.\n\nDi luar kecepatan murni, Lewis dikenal sebagai master manajemen balapan jarak jauh yang mampu menjaga ban tetap hidup jauh melampaui simulasi tim—serta tak tertandingi saat hujan deras mengguyur lintasan.',
      racingPhilosophy:
          '“Hammer Time.” Menjaga ketenangan dan efisiensi ban sepanjang lomba, lalu melepaskan ledakan kecepatan penuh pada momen krusial pit-window untuk mematahkan strategi lawan.',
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
          'Dijuluki "Mr. Saturday" sejak era awalnya bersama Williams berkat kemampuannya membawa mobil ke Q2 dan Q3 melampaui batas performa teoretis. Kini memimpin proyek Mercedes-AMG PETRONAS, George telah membuktikan diri sebagai pemenang Grand Prix yang cerdas dan konsisten.\n\nDi dalam kokpit, Russell memiliki kapasitas mental luar biasa untuk membaca tabel waktu, memprediksi jendela cuaca, dan berdiskusi strategi secara aktif bersama pit wall di tengah kecepatan 300 km/jam.',
      racingPhilosophy:
          'Setiap detail data adalah keunggulan kompetitif. George menggabungkan disiplin persiapan teknis yang metodis dengan ketegasan penuh saat mempertahankan posisi di lintasan.',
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
          'Putra legenda reli dunia Carlos Sainz Sr. yang membangun reputasi sebagai salah satu pemikir taktis terbaik di grid Formula 1. Berbekal pengalaman panjang di Toro Rosso, Renault, McLaren, hingga kemenangan gemilang bersama Ferrari, Carlos kini membawa kecerdasan teknisnya memimpin kebangkitan Williams Racing.\n\nIa kerap memukau penggemar lewat kecerdikan strategi mandiri—seperti sengaja memberikan DRS kepada rival di belakangnya di Singapura demi melindungi kemenangan.',
      racingPhilosophy:
          'Balapan adalah permainan catur 300 km/jam. Carlos selalu memikirkan tiga langkah ke depan tentang degradasi ban, jendela pit, dan dinamika DRS dibanding hanya menatap mobil di depannya.',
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
      nickname: 'Il Talento di Bologna',
      summary:
          'Prodigy muda asal Bologna yang diproyeksikan Mercedes sejak usia 12 tahun setelah mendominasi kejuaraan karting, Formula 4, dan Formula Regional Eropa. Kimi melompat langsung dari F2 ke kursi pabrikan Mercedes-AMG PETRONAS dengan membawa ekspektasi terbesar bagi pembalap Italia dalam dua dekade terakhir.\n\nKecepatan alaminya saat membawa entry speed tinggi ke tikungan cepat langsung memikat para insinyur, dipadukan dengan keberanian khas generasi baru yang tidak gentar menghadapi para juara dunia.',
      racingPhilosophy:
          'Mempercayai insting murni dan rasa mekanis terhadap grip. Kimi selalu mencari kecepatan tertinggi sejak tikungan masuk dan tak ragu belajar cepat dari setiap batas yang disentuhnya.',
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
      nickname: 'El Padre / El Nano',
      summary:
          'Juara dunia dua kali (2005–2006) yang mengakhiri dominasi Michael Schumacher dan tetap tampil di level elit dunia lebih dari dua dekade setelah debutnya. Dijuluki "El Padre" oleh generasi fans modern, Fernando memiliki rekor start Grand Prix terbanyak dalam sejarah Formula 1.\n\nKelengkapan keterampilannya—mulai dari start lap pertama yang mematikan, pertahanan posisi kelas master, hingga kemampuan mengekstrak hasil mustahil dari mobil yang kalah kencang—menjadikannya legenda hidup motorsport.',
      racingPhilosophy:
          '“Beradaptasi atau tertinggal.” Fernando percaya seorang pembalap sejati tidak mengeluhkan karakter mobil, melainkan mengubah teknik kemudinya di setiap tikungan untuk memeras 100% potensi paket yang ada.',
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
      nickname: 'The Rain Whisperer',
      summary:
          'Pembalap Kanada yang pernah merebut podium di Baku pada musim debutnya dan pole position sensasional di lintasan basah Turki 2020. Meski kerap menghadapi sorotan tajam, Lance secara konsisten menunjukkan naluri balapan kuat pada kondisi cuaca kacau dan tikungan pertama selepas start.\n\nPengalamannya yang luas bersama proyek Aston Martin menjadikannya aset penting dalam memahami evolusi mobil di era regulasi baru.',
      racingPhilosophy:
          'Memanfaatkan kekacauan menjadi peluang—mengambil garis luar yang berani di lap pertama serta mencari grip tersembunyi ketika hujan turun mengacaukan grid.',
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
      nickname: 'PG10 / The Monza Hero',
      summary:
          'Pemenang Grand Prix Italia 2020 di Monza yang melahirkan salah satu kisah kebangkitan paling emosional di era modern Formula 1. Pierre kini menjadi pemimpin berpengalaman BWT Alpine Formula One Team dengan catatan kualifikasi tajam dan konsistensi poin tinggi di papan tengah.\n\nMentalitas pantang menyerah yang ditempa melalui berbagai tantangan karier menjadikannya salah satu pembalap paling tenang saat balapan berubah menjadi drama penuh insiden.',
      racingPhilosophy:
          'Ketangguhan mental adalah pembeda utama di papan tengah yang ketat. Pierre fokus menjaga eksekusi tanpa kesalahan agar selalu berada di posisi tepat saat peluang podium terbuka.',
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
      name: 'Franco Colapinto',
      code: 'COL',
      number: '43',
      nationality: 'Argentina',
      series: 'f1',
      nickname: 'El Pibe',
      summary:
          'Pembalap muda sensasional asal Pilar, Argentina yang mengakhiri penantian lebih dari dua dekade publik Argentina akan wakil di Formula 1. Franco langsung mencuri hati dunia motorsport sejak debutnya berkat keberanian menyalip, kecepatan instan di sirkuit jalan raya Baku dan Singapura, serta kepribadian hangat penuh semangat.\n\nKini membela BWT Alpine Formula One Team dengan nomor balap #43, Colapinto membawa energi baru Amerika Selatan dan ambisi besar untuk membawa bendera Argentina kembali bersaing di papan atas.',
      racingPhilosophy:
          '“Tanpa rasa takut, selalu serang celah yang ada.” Franco percaya pada keberanian duel jarak dekat, adaptasi secepat kilat di trek asing, dan menikmati setiap detik pertarungan di lintasan.',
      strengths: [
        'Adaptasi sangat cepat di sirkuit jalan raya menantang',
        'Keberanian tinggi pada duel overtake jarak dekat',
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
          'Pembalap cepat asal Sagamihara, Jepang yang berkembang pesat dari talenta eksplosif menjadi pembalap matang, konsisten, dan sangat tajam di kualifikasi. Yuki sering kali membawa mobilnya menembus Q3 dan bertarung ketat melawan tim-tim papan atas.\n\nKombinasi keberanian di zona pengereman dan umpan balik teknis yang makin terstruktur menjadikannya salah satu pembalap Asia terbaik di Formula 1 modern.',
      racingPhilosophy:
          'Serang zona pengereman paling dalam dan jangan pernah menyerahkan posisi dengan mudah. Yuki menyalurkan intensitas emosinya menjadi fokus murni di balik kemudi.',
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
      nickname: 'The Kiwi Enforcer',
      summary:
          'Petarung tangguh asal Hastings, Selandia Baru yang terkenal lewat adaptasi kilat setiap kali dipanggil ke grid F1—termasuk langsung mencetak poin di balapan malam Singapura yang brutal. Liam mewarisi tradisi balap keras khas Selandia Baru.\n\nIa tidak pernah gentar berduel roda-ke-roda melawan juara dunia sekalipun, menjadikannya salah satu pesaing paling sulit ditaklukkan di papan tengah.',
      racingPhilosophy:
          'Respek diraih lewat ketegasan di lintasan. Liam selalu membalap dengan mentalitas keras, mempertahankan garis balap dengan disiplin tinggi, dan siap memanfaatkan setiap kesempatan.',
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
      nickname: 'Le Petit Prost',
      summary:
          'Lulusan papan atas Formula 2 asal Paris yang dikenal dengan kecepatan murni eksplosif dan keberanian tinggi di lintasan. Julukan "Le Petit Prost" merujuk pada kombinasi kecerdasan membaca balapan serta rasa lapar kompetitifnya yang menyala-nyala.\n\nBersama Racing Bulls, Isack membawa gaya balap agresif yang aktif menyerang kerb dan cepat beradaptasi pada sektor-sektor teknis.',
      racingPhilosophy:
          'Setiap putaran adalah kesempatan membuktikan diri. Isack membalap dengan komitmen tinggi pada setiap kerb dan intensitas maksimal dari sesi latihan pertama hingga bendera finis.',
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
          'Pembalap berdarah Thailand-Inggris yang menjadi tulang punggung kebangkitan Williams Racing. Alex dikenal luas sebagai salah satu pembalap paling cerdas dalam memperpanjang umur ban dan menahan rombongan mobil lebih cepat dengan pertahanan bersih tanpa pelanggaran.\n\nKepribadiannya yang tenang di luar lintasan berbanding lurus dengan presisi umpan balik teknisnya yang sangat dihargai para insinyur tim.',
      racingPhilosophy:
          'Kemenangan di papan tengah ditentukan oleh efisiensi: jaga ban tetap dingin, posisikan mobil secara cerdas di apex, dan manfaatkan baterai di saat paling tepat.',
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
          'Bintang muda Inggris lulusan Ferrari Driver Academy yang menggemparkan dunia saat melakoni debut F1 mendadak bersama Scuderia Ferrari di sirkuit jalan raya Jeddah dan langsung finis di zona poin.\n\nKematangan luar biasa di usia belia, konsistensi ritme lap, dan ketenangannya di sirkuit berkecepatan tinggi menjadikannya andalan jangka panjang Haas F1 Team.',
      racingPhilosophy:
          'Ketenangan menciptakan kecepatan. Ollie mengandalkan aliran kemudi yang mulus dan kepercayaan diri tinggi pada tikungan cepat tanpa memaksa mobil secara berlebihan.',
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
      nickname: 'Estie Bestie',
      summary:
          'Pemenang GP Hungaria 2021 dan peraih podium dramatis di hujan deras Interlagos asal Normandia, Prancis. Tumbuh dari keluarga pekerja keras yang menjual rumah demi mendukung karier balapnya, Esteban membawa etos kerja luar biasa dan kegigihan tak kenal lelah.\n\nIa terkenal sebagai salah satu petarung defensif paling ulet di grid sekaligus sangat berbahaya saat kondisi lintasan licin.',
      racingPhilosophy:
          'Tidak ada satu sentimeter pun aspal yang diberikan secara gratis. Esteban membalap dengan disiplin defensif tinggi dan kesiapan fisik 100% di setiap kondisi cuaca.',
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
          'Veteran Jerman yang juga juara 24 Hours of Le Mans, dihormati di seluruh paddock berkat konsistensi kualifikasi luar biasa dan keahliannya membangun fondasi teknis tim. Kini memimpin proyek pabrikan Audi Revolut F1 Team di era regulasi 2026.\n\nPengalamannya lintas berbagai era mesin menjadikan Nico mentor ideal sekaligus mesin pencetak poin andal di hari Minggu.',
      racingPhilosophy:
          'Presisi dan keandalan jangka panjang. Nico mengutamakan lap bersih tanpa kesalahan, keseimbangan mobil yang stabil, dan pembangunan performa tim secara bertahap.',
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
      nickname: 'Borto',
      summary:
          'Pembalap muda Brasil yang mencetak prestasi langka dengan menjuarai Formula 3 dan Formula 2 secara beruntun pada musim debutnya masing-masing. Di bawah bimbingan manajemen Fernando Alonso, Gabriel membawa kembali bendera Brasil ke grid penuh Formula 1.\n\nKematangan membaca strategi jarak jauh dan minimnya kesalahan di duel ketat menjadikannya pilar masa depan Audi Revolut F1 Team.',
      racingPhilosophy:
          'Konsistensi memenangkan kejuaraan. Gabriel lebih memilih eksekusi cerdas, pengelolaan ban disiplin, dan serangan tepat waktu daripada manuver berisiko tanpa perhitungan.',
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
      nickname: 'Checo / Minister of Defence',
      summary:
          'Pemenang enam Grand Prix asal Guadalajara, Meksiko yang meraih kemenangan ikonik di Sakhir, Baku, Monako, Singapura, hingga Jeddah. Dijuluki "Minister of Defence" berkat aksi pertahanan legendarisnya di Abu Dhabi, Checo kini membawa pengalaman panjangnya membangun tim baru Cadillac Formula 1 Team.\n\nKeahliannya menjaga ban belakang tetap awet di sirkuit jalan raya stop-and-go tetap menjadi salah satu yang terbaik di grid.',
      racingPhilosophy:
          'Sabar adalah senjata paling mematikan di balapan panjang. Checo menghemat ban belakang saat rival memaksa di awal, lalu menyerang balik ketika grip lawan mulai runtuh.',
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
      nickname: 'VB77 / The Flying Finn',
      summary:
          'Pemenang 10 Grand Prix dan pemegang 20 pole position asal Nastola, Finlandia yang turut mengantarkan lima gelar konstruktor beruntun bersama Mercedes. Dengan ketenangan khas Nordik dan pengalaman teknis lebih dari satu dekade, Valtteri kini menjadi jangkar berpengalaman Cadillac Formula 1 Team.\n\nKecepatan kualifikasi bersih dan reaksi start presisinya menjadi standar emas profesionalisme di paddock.',
      racingPhilosophy:
          'Ketenangan murni ala Finlandia—jauhkan gangguan dari pikiran, percaya pada garis balap paling bersih, dan eksekusi setiap sektor dengan presisi tinggi.',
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
          'Salah satu pembalap motor terhebat sepanjang masa asal Cervera, Spanyol yang merebut gelar juara dunia di seluruh kelas hingga mendominasi era modern MotoGP bersama Ducati Lenovo Team. Marc terkenal karena keberaniannya mencari batas grip pada sesi latihan agar menguasai total karakter motor saat hari Minggu.\n\nKemampuan penyelamatan ban depan mustahil dengan siku dan lutut menyentuh aspal, plus dominasi mutlak di sirkuit berlawanan arah jarum jam seperti Sachsenring dan COTA, menjadikannya ikon hidup MotoGP.',
      racingPhilosophy:
          '“Temukan batasnya dengan melewatinya lebih dulu.” Marc selalu mengendarai motor dengan intensitas 100%, mengubah ketidakstabilan slide menjadi senjata menyalip yang tak terbaca lawan.',
      strengths: [
        'Kecepatan ekstrem di tikungan kiri dan trek anti-clockwise',
        'Refleks penyelamatan front-end kelas dunia',
        'Naluri menyalip tajam pada duel lap terakhir',
      ],
      drivingStyle:
          'Sangat agresif dengan sudut kemiringan siku menyentuh aspal, memanfaatkan slide belakang untuk membelokkan motor di apex.',
      styleTags: ['Elbow-Down', 'Left-Turn King', 'Limit-Defying'],
      wikiTitle: 'Marc_Márquez',
      commonsPortraitFile:
          'Marc Marquez at the 2026 Spanish Grand Prix (cropped).jpg',
    ),
    DriverCharacterProfile(
      name: 'Francesco Bagnaia',
      code: 'BAG',
      number: '63',
      nationality: 'Italia',
      series: 'motogp',
      nickname: 'Pecco',
      summary:
          'Lulusan tersukses VR46 Riders Academy asal Turin yang mempersembahkan gelar juara dunia MotoGP beruntun bagi Ducati. Pecco adalah definisi kesempurnaan teknik pengereman modern—mampu mengerem lebih dalam dan lebih stabil dibandingkan hampir semua rivalnya.\n\nPendekatannya yang tenang dan sistematis dari Jumat hingga Minggu sering membuatnya tampak tak terkejar ketika berhasil menemukan jendela setup ideal di hari balapan.',
      racingPhilosophy:
          'Presisi mengalahkan kepanikan. Pecco membangun kecepatan secara metodis lewat analisis data telemetri, memaksimalkan titik pengereman terakhir lalu mengendalikan balapan dari barisan terdepan.',
      strengths: [
        'Pengereman keras dan stabil hingga titik apex',
        'Pengembangan setup sistematis menuju hari Minggu',
        'Ketenangan memimpin balapan dari depan',
      ],
      drivingStyle:
          'Menghentikan motor sangat dalam dengan feel ban depan luar biasa sebelum mengangkat motor cepat untuk akselerasi lurus.',
      styleTags: ['Surgical Braker', 'Front-End Feel', 'Sunday Pace'],
      wikiTitle: 'Francesco_Bagnaia',
      commonsPortraitFile: 'Pecco Bagnaia at the 2026 Spanish Grand Prix.jpg',
    ),
    DriverCharacterProfile(
      name: 'Jorge Martín',
      code: 'JMA',
      number: '89',
      nationality: 'Spanyol',
      series: 'motogp',
      nickname: 'Martinator',
      summary:
          'Juara dunia MotoGP asal Madrid yang dikenal sebagai raja sesi kualifikasi dan Sprint Race berkat start eksplosif serta kecepatan satu putaran mematikan. Kini memimpin proyek pabrikan Aprilia Racing, Jorge membawa ambisi besar menorehkan sejarah baru bersama pabrikan Noale.\n\nGaya tubuhnya yang menggantung ultra-rendah di sisi motor hingga bahu nyaris menyentuh aspal menjadi ciri visual paling khas di grid MotoGP.',
      racingPhilosophy:
          'Hancurkan ritme lawan sejak tikungan pertama. Martinator mengandalkan ledakan kecepatan murni sejak lampu start padam untuk segera menciptakan jarak aman di depan.',
      strengths: [
        'Start kopling eksplosif di setiap balapan',
        'Spesialis pole position dan Sprint Race',
        'Akselerasi keluar tikungan sangat agresif',
      ],
      drivingStyle:
          'Menggantung tubuh sangat rendah di sisi motor untuk menjaga kecepatan mid-corner tinggi lalu membuka gas seawal mungkin.',
      styleTags: ['Sprint King', 'Qualifying Ace', 'Explosive Launch'],
      wikiTitle: 'Jorge_Martín',
      commonsPortraitFile: 'Jorge Martin at the 2026 Spanish Grand Prix.jpg',
    ),
    DriverCharacterProfile(
      name: 'Pedro Acosta',
      code: 'ACO',
      number: '37',
      nationality: 'Spanyol',
      series: 'motogp',
      nickname: 'El Tiburón de Mazarrón',
      summary:
          'Fenomena muda asal Mazarrón yang merebut gelar Moto3 sebagai rookie dan gelar Moto2 hanya dua tahun berselang sebelum langsung mengguncang kelas premier. Julukan "El Tiburón" (Sang Hiu) menggambarkan naluri predatornya saat memburu rival di zona pengereman.\n\nSebagai ujung tombak Red Bull KTM Factory Racing, Pedro memikat fans dunia lewat gaya berkendara old-school yang berani dan kontrol slide roda belakang super natural.',
      racingPhilosophy:
          '“Balap motor itu untuk bertarung, bukan sekadar mengikuti garis.” Pedro tidak pernah segan menantang juara dunia dengan manuver block-pass berani dan komitmen penuh di setiap tikungan.',
      strengths: [
        'Kontrol slide roda belakang yang sangat natural',
        'Block-pass bersih dan berani di pengereman berat',
        'Cepat menguasai karakter motor kelas premier',
      ],
      drivingStyle:
          'Mengalir agresif dengan pengereman dalam sambil membiarkan ban belakang membantu mengarahkan motor menuju keluar tikungan.',
      styleTags: ['Late-Braker', 'Rear-Slide Control', 'Prodigy'],
      wikiTitle: 'Pedro_Acosta_(motorcyclist)',
      commonsPortraitFile:
          'Pedro Acosta at the 2025 Italian motorcycle Grand Prix.jpg',
    ),
    DriverCharacterProfile(
      name: 'Álex Márquez',
      code: 'AMQ',
      number: '73',
      nationality: 'Spanyol',
      series: 'motogp',
      nickname: 'El Pistolero',
      summary:
          'Juara dunia dua kali (Moto3 2014 & Moto2 2019) yang terus membuktikan kualitasnya di kelas utama bersama Gresini Racing. Álex memiliki ketajaman luar biasa di sirkuit mengalir cepat serta reputasi tangguh ketika lintasan berubah basah.\n\nKematangan mental dan konsistensinya di Sprint maupun balapan utama menjadikannya ancaman podium reguler sepanjang musim.',
      racingPhilosophy:
          'Aliran kecepatan yang bersih dan konsisten. Álex menjaga sasis tetap tenang di tengah tikungan cepat agar energi ban tetap utuh saat memasuki fase penentuan lomba.',
      strengths: [
        'Kecepatan tinggi di tikungan panjang mengalir',
        'Konsistensi kuat pada balapan Sprint dan utama',
        'Tampil impresif pada kondisi lintasan basah',
      ],
      drivingStyle:
          'Mengandalkan garis halus dan kestabilan sasis untuk membawa corner speed tinggi tanpa membebani ban berlebihan.',
      styleTags: ['Corner Speed', 'Wet Performer', 'Smooth Lines'],
      wikiTitle: 'Álex_Márquez',
      commonsPortraitFile:
          'Álex Márquez in the Estrella Galicia stand at the 2026 Grand Prix of Aragon.jpg',
    ),
    DriverCharacterProfile(
      name: 'Franco Morbidelli',
      code: 'FMO',
      number: '21',
      nationality: 'Italia',
      series: 'motogp',
      nickname: 'Franky',
      summary:
          'Juara dunia Moto2 2017 dan runner-up MotoGP 2020 jebolan pertama VR46 Academy yang berdarah Italia-Brasil. Franco dikenal luas dengan kepribadian tenang, filosofis, serta kehalusan kontrol gas yang elegan di atas motor.\n\nBersama Pertamina Enduro VR46, pengalamannya membaca dinamika balapan grup panjang menjadi aset berharga.',
      racingPhilosophy:
          'Ketenangan batin menciptakan harmoni dengan motor. Franky percaya pada ritme lembut dan kontrol bukaan gas presisi untuk menjaga kestabilan hingga bendera finis.',
      strengths: [
        'Pengendalian gas sangat halus menjaga keawetan ban',
        'Rapi mempertahankan ritme pada balapan panjang',
        'Cerdas membaca celah di pertarungan grup',
      ],
      drivingStyle:
          'Mengalir lembut dari pengereman ke apex dengan gaya klasik yang mengutamakan kestabilan motor.',
      styleTags: ['Smooth Throttle', 'Flowing Style', 'Composed'],
      wikiTitle: 'Franco_Morbidelli',
      commonsPortraitFile:
          'Franco Morbidelli at the 2025 Malaysian Grand Prix.jpg',
    ),
    DriverCharacterProfile(
      name: 'Fabio Di Giannantonio',
      code: 'DIG',
      number: '49',
      nationality: 'Italia',
      series: 'motogp',
      nickname: 'Diggia',
      summary:
          'Pemenang Grand Prix Qatar asal Roma yang mencatatkan kebangkitan karier paling inspiratif di MotoGP modern. Dari nyaris kehilangan kursi, Diggia membuktikan kelasnya hingga dipercaya memacu motor spesifikasi pabrikan bersama Pertamina Enduro VR46.\n\nIa terkenal sangat kuat pada separuh kedua balapan ketika grip ban belakang para rival mulai menurun.',
      racingPhilosophy:
          'Jangan habiskan segalanya di lima lap pertama. Diggia menjaga garis melingkar halus agar ban tetap segar untuk melancarkan serangan di paruh akhir balapan.',
      strengths: [
        'Pace sangat kuat pada separuh akhir balapan',
        'Kestabilan tinggi di tikungan berkecepatan menengah',
        'Pengereman halus dan presisi',
      ],
      drivingStyle:
          'Memilih garis sedikit lebih melingkar untuk mempertahankan kecepatan puncak di tengah tikungan dan menjaga ban tetap dingin.',
      styleTags: ['Late-Race Pace', 'Smooth Cornering', 'Steady'],
      wikiTitle: 'Fabio_Di_Giannantonio',
      commonsPortraitFile:
          'Fabio Di Giannantonio at the 2026 Spanish Grand Prix.jpg',
    ),
    DriverCharacterProfile(
      name: 'Marco Bezzecchi',
      code: 'BEZ',
      number: '72',
      nationality: 'Italia',
      series: 'motogp',
      nickname: 'Bez / Simply The Bez',
      summary:
          'Bintang penuh warna asal Rimini yang meraih kemenangan perdana bersejarah di Argentina dan India sebelum bergabung dengan tim pabrikan Aprilia Racing. Marco memadukan karakter ceria di paddock dengan keberanian ekstrem di atas motor.\n\nKepercayaan dirinya yang sangat tinggi pada lintasan basah dan duel pengereman keras menjadikannya penantang gelar serius di 2026.',
      racingPhilosophy:
          'Balap dengan hati dan nyali penuh. Bez menyukai serangan langsung di zona pengereman dan tidak pernah ragu mengambil risiko saat kondisi lintasan licin.',
      strengths: [
        'Kepercayaan diri tinggi di lintasan basah',
        'Serangan pengereman tegas di sektor teknis',
        'Kuat menjaga ritme saat memimpin balapan',
      ],
      drivingStyle:
          'Agresif saat masuk tikungan dengan posisi tubuh dinamis untuk mempercepat perpindahan arah chicane.',
      styleTags: ['Wet Specialist', 'Hard Braker', 'Expressive'],
      wikiTitle: 'Marco_Bezzecchi',
      commonsPortraitFile:
          'Marco Bezzecchi at the 2025 Malaysian motorcycle Grand Prix.jpg',
    ),
    DriverCharacterProfile(
      name: 'Enea Bastianini',
      code: 'BAS',
      number: '23',
      nationality: 'Italia',
      series: 'motogp',
      nickname: 'La Bestia',
      summary:
          'Juara dunia Moto2 2020 asal Rimini yang dijuluki "La Bestia" (Sang Monster) karena kebiasaannya menerkam lawan pada lima lap terakhir balapan. Enea adalah salah satu master manajemen ban belakang terbaik yang pernah dimiliki MotoGP.\n\nKini memperkuat Red Bull KTM Tech3, kesabaran serta ledakan kecepatannya di lap penutup selalu membuat rival waspada.',
      racingPhilosophy:
          'Biarkan lawan membakar ban mereka di awal, lalu lepaskan sang monster di lap-lap penutup. Enea mengandalkan kesabaran dan kontrol gas ultra-efisien.',
      strengths: [
        'Manajemen ban belakang terbaik di MotoGP',
        'Serangan mematikan pada 5 lap terakhir',
        'Akselerasi keluar tikungan sangat efisien',
      ],
      drivingStyle:
          'Sabar di awal balapan dengan input gas terkontrol sebelum melancarkan serangan pengereman dalam di lap penutup.',
      styleTags: ['Tyre Whisperer', 'Late-Race Beast', 'Smooth Exit'],
      wikiTitle: 'Enea_Bastianini',
      commonsPortraitFile:
          'Enea Bastianini at the 2026 Spanish Grand Prix.jpg',
    ),
    DriverCharacterProfile(
      name: 'Maverick Viñales',
      code: 'VIN',
      number: '12',
      nationality: 'Spanyol',
      series: 'motogp',
      nickname: 'Top Gun',
      summary:
          'Pembalap pertama di era MotoGP modern yang berhasil memenangkan Grand Prix bersama tiga pabrikan berbeda (Suzuki, Yamaha, dan Aprilia) sebelum menerima tantangan baru bersama KTM Tech3. Maverick adalah pemilik kecepatan alami luar biasa ketika mendapatkan rasa percaya pada ban depan.\n\nSaat ritmenya menyatu sempurna seperti di COTA, Top Gun sanggup melesat tak terbendung dari awal hingga akhir.',
      racingPhilosophy:
          'Menyatu penuh dengan aliran motor. Maverick mencari harmoni sempurna antara stabilitas ban depan dan corner speed tinggi agar setiap putaran mengalir tanpa hambatan.',
      strengths: [
        'Ritme lap sangat kencang saat mendapat grip ideal',
        'Adaptasi terbukti di berbagai karakter mesin',
        'Kecepatan tinggi pada tikungan cepat mengalir',
      ],
      drivingStyle:
          'Memanfaatkan corner speed tinggi dan stabilitas ban depan untuk melibas sektor cepat tanpa kehilangan momentum.',
      styleTags: ['Three-Brand Winner', 'Corner Speed', 'Pure Pace'],
      wikiTitle: 'Maverick_Viñales',
      commonsPortraitFile:
          'Maverick Viñales at the 2025 Italian motorcycle Grand Prix (cropped).jpg',
    ),
    DriverCharacterProfile(
      name: 'Brad Binder',
      code: 'BIN',
      number: '33',
      nationality: 'Afrika Selatan',
      series: 'motogp',
      nickname: 'Brad Attack',
      summary:
          'Ikon balap Afrika Selatan dan juara dunia Moto3 2016 yang terkenal sebagai salah satu "Sunday Fighter" paling berani di MotoGP. Brad mempersembahkan kemenangan perdana KTM di kelas utama pada musim rookie-nya di Brno dan mencetak kemenangan legendaris dengan ban slick di tengah hujan Austria.\n\nAksinya meluncurkan roda belakang menyamping (sideways) saat mengerem keras menjadi tontonan favorit fans di seluruh dunia.',
      racingPhilosophy:
          '“Jangan pernah menyerah sampai bendera kotak-kotak.” Brad membalap dengan mentalitas gladiator hari Minggu—melakukan start kilat dan menembus barisan lewat duel rapat tanpa gentar.',
      strengths: [
        'Comeback impresif dari posisi start tengah',
        'Duel rapat fairing-to-fairing tanpa ragu',
        'Pengereman belakang agresif ala flat-track',
      ],
      drivingStyle:
          'Membiarkan roda belakang meluncur lebar saat mengerem untuk memutar motor tajam dan keluar tikungan dengan cepat.',
      styleTags: ['Sunday Fighter', 'Sideways Braker', 'Hard Duelist'],
      wikiTitle: 'Brad_Binder',
      commonsPortraitFile:
          'Brad Binder at the 2026 Czech Republic motorcycle Grand Prix.jpg',
    ),
    DriverCharacterProfile(
      name: 'Fabio Quartararo',
      code: 'QUA',
      number: '20',
      nationality: 'Prancis',
      series: 'motogp',
      nickname: 'El Diablo',
      summary:
          'Juara dunia MotoGP pertama asal Prancis (2021) yang memukau dunia sejak musim debutnya lewat pole position spektakuler dan kehalusan corner speed ala maestro. Julukan "El Diablo" menjadi simbol karisma serta ketajamannya di atas motor Monster Energy Yamaha.\n\nFeel ban depannya saat melakukan pengereman dalam di batas grip diakui sebagai salah satu yang terbaik di grid.',
      racingPhilosophy:
          'Kecepatan adalah seni menjaga momentum. El Diablo memaksimalkan garis balap sehalus sutra dan ketepatan ban depan untuk membawa kecepatan maksimal di tengah tikungan.',
      strengths: [
        'Corner speed dan garis balap sangat presisi',
        'Feel ban depan luar biasa saat pengereman dalam',
        'Kualifikasi kuat memaksimalkan potensi motor',
      ],
      drivingStyle:
          'Mengalir mulus dengan sudut miring stabil untuk mempertahankan kecepatan tinggi di tengah tikungan.',
      styleTags: ['Corner Speed', 'Front-End Master', 'Smooth Flow'],
      wikiTitle: 'Fabio_Quartararo',
      commonsPortraitFile:
          'Fabio Quartararo at the 2026 German motorcycle Grand Prix (cropped).jpg',
    ),
    DriverCharacterProfile(
      name: 'Álex Rins',
      code: 'RIN',
      number: '42',
      nationality: 'Spanyol',
      series: 'motogp',
      nickname: 'The Bakery / Rins 42',
      summary:
          'Pemenang enam Grand Prix MotoGP yang terkenal lewat kemenangan heroik di Silverstone, Phillip Island, serta dominasinya bersama Suzuki dan Honda di COTA. Álex memiliki gaya berkendara sangat luwes dan elegan di sirkuit mengalir cepat.\n\nPengalamannya lintas tiga pabrikan menjadikannya aset teknis penting dalam proyek kebangkitan Monster Energy Yamaha.',
      racingPhilosophy:
          'Gerakan tubuh yang luwes menghemat tenaga sekaligus ban. Álex mengutamakan aliran garis melingkar agar motor meluncur cepat di sirkuit teknikal tanpa kehilangan traksi.',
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
          'Pembalap penuh semangat asal Townsville, Australia yang melompat langsung dari Moto3 ke kelas premier MotoGP dan meraih kemenangan ikonik di Assen, Jerez, Le Mans, dan Motegi. Jack dikenal luas karena kepribadian lugas dan nyali besarnya saat cuaca berubah ekstrem.\n\nPengalamannya menunggangi Honda, Ducati, KTM, hingga Yamaha menjadikannya salah satu pengembang motor paling serba bisa di paddock.',
      racingPhilosophy:
          'Tancap gas sejak meter pertama dan nikmati setiap tantangan cuaca. Thriller Miller tidak pernah takut memacu motor di kondisi setengah basah yang membuat lawan ragu.',
      strengths: [
        'Start sangat cepat dan agresif di lap awal',
        'Sangat kompetitif di lintasan basah dan setengah kering',
        'Pengalaman luas mengembangkan berbagai motor MotoGP',
      ],
      drivingStyle:
          'Pengereman keras dan gaya agresif di awal lomba untuk langsung merebut ruang udara bersih di depan.',
      styleTags: ['Rain Specialist', 'Rocket Starts', 'Aggressive'],
      wikiTitle: 'Jack_Miller_(motorcyclist)',
      commonsPortraitFile: 'Jack Miller at the 2025 Malaysian Grand Prix.jpg',
    ),
    DriverCharacterProfile(
      name: 'Toprak Razgatlıoğlu',
      code: 'RAZ',
      number: '7',
      nationality: 'Turki',
      series: 'motogp',
      nickname: 'El Turco',
      summary:
          'Juara dunia WorldSBK tiga kali asal Alanya, Turki yang akhirnya melakoni debut paling dinanti di kelas utama MotoGP 2026 bersama Prima Pramac Yamaha. Berbekal latar belakang stunt-riding dan bakat alami luar biasa, Toprak membawa gaya pengereman stoppie paling ekstrem di dunia balap motor.\n\nKehadirannya langsung menyuntikkan warna baru dan aksi duel jarak dekat spektakuler di papan MotoGP.',
      racingPhilosophy:
          '“Rem terakhir adalah raja tikungan.” El Turco memadukan kontrol keseimbangan luar biasa di atas roda depan dengan keberanian menyalip dari sudut-sudut yang tampak mustahil.',
      strengths: [
        'Teknik pengereman ekstrem dan stoppie ikonik jelang apex',
        'Keberanian duel jarak dekat roda-ke-roda di tikungan lambat',
        'Adaptasi cepat terhadap ban Michelin dan aerodinamika MotoGP',
      ],
      drivingStyle:
          'Sangat agresif saat late braking dengan kontrol bagian depan luar biasa untuk memotong jalur lawan dari sisi dalam.',
      styleTags: ['Extreme Braker', '2026 Rookie', 'Stoppie Master'],
      wikiTitle: 'Toprak_Razgatlıoğlu',
      commonsPortraitFile:
          'Toprak Razgatlıoğlu at the 2026 German motorcycle Grand Prix (cropped).jpg',
    ),
    DriverCharacterProfile(
      name: 'Joan Mir',
      code: 'MIR',
      number: '36',
      nationality: 'Spanyol',
      series: 'motogp',
      nickname: 'Mir 36',
      summary:
          'Juara dunia Moto3 2017 dan Juara Dunia MotoGP 2020 asal Palma de Mallorca yang mempersembahkan gelar bersejarah bagi Suzuki lewat konsistensi luar biasa. Kini memimpin kebangkitan Honda HRC Castrol, Joan tetap dikenal sebagai salah satu pengerem terdalam di grid.\n\nDaya juang dan mental juaranya terus menjadi fondasi pengembangan motor pabrikan Honda.',
      racingPhilosophy:
          'Tutup jalur di titik pengereman terakhir dan bertarung hingga lap penutup. Joan percaya konsistensi hari Minggu serta ketangguhan duel adalah kunci menjadi juara dunia.',
      strengths: [
        'Pengereman sangat dalam untuk menyalip di apex',
        'Mental juara dan daya juang tinggi',
        'Konsistensi performa sepanjang musim',
      ],
      drivingStyle:
          'Tegas di zona pengereman akhir dan langsung menempatkan motor di sisi dalam untuk mengunci jalur lawan.',
      styleTags: ['Hard Braker', '2020 Champion', 'Sunday Racer'],
      wikiTitle: 'Joan_Mir',
      commonsPortraitFile: 'Joan Mir at the 2026 Spanish Grand Prix.jpg',
    ),
    DriverCharacterProfile(
      name: 'Luca Marini',
      code: 'MRN',
      number: '10',
      nationality: 'Italia',
      series: 'motogp',
      nickname: 'Maro',
      summary:
          'Runner-up Moto2 2020 asal Urbino dan jebolan VR46 Academy yang terkenal sebagai pemikir paling metodis dan analitis di paddock MotoGP. Luca dikenal memiliki tingkat konsistensi finis sangat tinggi serta sangat jarang melakukan kesalahan sendiri.\n\nUmpan balik teknisnya yang rinci hingga detail terkecil menjadikannya pilar penting dalam program pengembangan Honda HRC Castrol.',
      racingPhilosophy:
          'Pahami setiap milimeter data dan kurangi variabel kesalahan hingga nol. Maro membangun kecepatan lewat pendekatan ilmiah, stabilitas pengereman, dan konsistensi lap.',
      strengths: [
        'Analisis teknis dan feedback pengembangan sangat detail',
        'Minim crash dan konsisten menyelesaikan balapan',
        'Pengereman lurus stabil memanfaatkan postur tubuh',
      ],
      drivingStyle:
          'Rapi dan sistematis, mengutamakan stabilitas pengereman serta garis balap konsisten di setiap putaran.',
      styleTags: ['Data-Driven', 'Ultra-Consistent', 'Smooth'],
      wikiTitle: 'Luca_Marini',
      commonsPortraitFile: 'Luca Marini at the 2025 Malaysian Grand Prix.jpg',
    ),
    DriverCharacterProfile(
      name: 'Johann Zarco',
      code: 'ZAR',
      number: '5',
      nationality: 'Prancis',
      series: 'motogp',
      nickname: 'JoJo',
      summary:
          'Juara dunia Moto2 dua kali beruntun asal Cannes yang mewujudkan impian kemenangan perdana MotoGP secara dramatis di Phillip Island 2023 dengan selebrasi backflip ikoniknya. Sebagai veteran paling berpengalaman di kubu LCR Honda, Johann menghadirkan ketenangan dan kecepatan stabil di kondisi dingin maupun basah.\n\nIa kerap melesat di paruh akhir balapan ketika ban lawan mulai kehabisan grip.',
      racingPhilosophy:
          'Kendalikan ritme, jaga ketenangan, dan nikmati pertarungan jangka panjang. JoJo memadukan disiplin pengereman progresif dengan insting tajam di lintasan licin.',
      strengths: [
        'Sangat kuat menjaga ban hingga lap terakhir',
        'Cepat di kondisi basah maupun suhu trek dingin',
        'Pengalaman teknis matang di berbagai pabrikan',
      ],
      drivingStyle:
          'Menggabungkan pengereman progresif dengan garis balap presisi untuk menjaga kestabilan motor saat ban menipis.',
      styleTags: ['Late-Race Pace', 'Wet Specialist', 'Experienced'],
      wikiTitle: 'Johann_Zarco',
      commonsPortraitFile: 'JOHANN ZARCO 2025.jpg',
    ),
    DriverCharacterProfile(
      name: 'Ai Ogura',
      code: 'OGU',
      number: '79',
      nationality: 'Jepang',
      series: 'motogp',
      nickname: 'The Quiet Assassin',
      summary:
          'Juara dunia Moto2 asal Kiyose, Jepang yang langsung mencuri perhatian bersama Trackhouse MotoGP Team berkat ketenangan luar biasa dan kecerdasan balapnya. Ai jarang terbawa emosi di lintasan, selalu mengeksekusi manuver bersih dengan akurasi tinggi.\n\nKonsistensinya menembus papan atas sejak awal musim menjadikannya bintang baru motorsport Jepang di panggung dunia.',
      racingPhilosophy:
          'Tenang, dingin, dan mematikan di momen tepat. Ai percaya bahwa disiplin menjaga traksi keluar tikungan tanpa membuang ban adalah jalur paling pasti menuju podium.',
      strengths: [
        'Ketenangan luar biasa dalam duel penentuan',
        'Manajemen ban rapi pada balapan jarak penuh',
        'Minim kesalahan di bawah tekanan',
      ],
      drivingStyle:
          'Presisi dan efisien, mengutamakan keluar tikungan bersih tanpa membuang traksi roda belakang.',
      styleTags: ['Composed', 'Moto2 Champion', 'Tyre Manager'],
      wikiTitle: 'Ai_Ogura',
      commonsPortraitFile: 'Ai Ogura at the 2026 Spanish Grand Prix.jpg',
    ),
    DriverCharacterProfile(
      name: 'Fermín Aldeguer',
      code: 'ALD',
      number: '54',
      nationality: 'Spanyol',
      series: 'motogp',
      nickname: 'El Galgo',
      summary:
          'Talenta muda eksplosif asal Murcia, Spanyol yang mencuri perhatian lewat rentetan kemenangan dominan di Moto2 sebelum dipromosikan ke MotoGP bersama Gresini Racing. Dijuluki "El Galgo" berkat kecepatan murni alaminya di tikungan cepat mengalir.\n\nKeberaniannya membawa kecepatan tinggi masuk ke apex menjadikannya salah satu bintang masa depan Ducati.',
      racingPhilosophy:
          'Kecepatan lahir dari keberanian mengalir. Fermín memacu motor dengan agresi terukur pada sektor cepat dan terus mendorong batas rasa percaya dirinya di kelas premier.',
      strengths: [
        'Kecepatan murni tinggi pada sektor cepat mengalir',
        'Berani melakukan overtake dari jarak jauh',
        'Potensi kuat pada sesi kualifikasi',
      ],
      drivingStyle:
          'Agresif membawa kecepatan masuk tikungan dan cepat beradaptasi pada karakter aerodinamika MotoGP.',
      styleTags: ['Pure Speed', 'Bold Entry', 'Rising Star'],
      wikiTitle: 'Fermín_Aldeguer',
      commonsPortraitFile:
          'Fermin Aldeguer at the 2026 Spanish Grand Prix.jpg',
    ),
    DriverCharacterProfile(
      name: 'Diogo Moreira',
      code: 'MOR',
      number: '11',
      nationality: 'Brasil',
      series: 'motogp',
      nickname: 'Moreira 11',
      summary:
          'Juara dunia Moto2 asal São Paulo, Brasil yang membawa kembali gairah publik Amerika Selatan ke kelas utama MotoGP 2026 bersama LCR Honda dan langsung menyabet gelar Rookie of the Year 2026.\n\nBerbekal latar belakang motocross dan flat-track, Diogo memadukan kelincahan alami dengan kematangan manajemen ban yang melampaui usianya.',
      racingPhilosophy:
          'Adaptasi cepat dan kendali penuh atas setiap selip ban. Diogo menyalurkan insting flat-track Brasil menjadi kehalusan kontrol gas di aspal MotoGP.',
      strengths: [
        'Rookie terbaik MotoGP 2026 dengan konsistensi poin impresif',
        'Ketenangan luar biasa dalam mengelola ban sepanjang balapan',
        'Cepat beradaptasi di sirkuit teknis maupun berkecepatan tinggi',
      ],
      drivingStyle:
          'Halus, terukur, dan lincah saat transisi tikungan cepat dengan kontrol gas sangat presisi saat keluar apex.',
      styleTags: ['2026 Rookie of the Year', 'Smooth Pace', 'Rising Star'],
      wikiTitle: 'Diogo_Moreira_(motorcyclist)',
      commonsPortraitFile:
          'Diogo Moreira in the Estrella Galicia stand at the 2026 Grand Prix of Aragon.jpg',
    ),
    DriverCharacterProfile(
      name: 'Raúl Fernández',
      code: 'FER',
      number: '25',
      nationality: 'Spanyol',
      series: 'motogp',
      nickname: 'Raúl 25',
      summary:
          'Pembalap Spanyol berbakat besar yang mencetak rekor delapan kemenangan pada musim rookie Moto2 sebelum berkembang menjadi andalan cepat Trackhouse MotoGP Team. Raúl memiliki kecepatan satu putaran alami tinggi serta transisi tubuh sangat lincah di tikungan berkecepatan tinggi.\n\nKematangannya bersama paket Aprilia RS-GP26 membuatnya konsisten bersaing di barisan terdepan.',
      racingPhilosophy:
          'Kecepatan datang dari kelincahan dan harmoni garis balap. Raúl fokus memaksimalkan kecepatan puncak di tengah tikungan dengan gaya halus yang menjaga ketahanan ban.',
      strengths: [
        'Kecepatan alami kuat di sesi kualifikasi',
        'Pengereman rapi pada chicane beruntun',
        'Transisi tubuh lincah di tikungan berkecepatan tinggi',
      ],
      drivingStyle:
          'Halus dan responsif, berusaha memaksimalkan kecepatan puncak di tengah tikungan dengan sudut miring terukur.',
      styleTags: ['Natural Pace', 'Agile Lines', 'Smooth'],
      wikiTitle: 'Raúl_Fernández_(motorcyclist)',
      commonsPortraitFile:
          'Raul Fernandez at the 2025 Malaysian motorcycle Grand Prix.jpg',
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
