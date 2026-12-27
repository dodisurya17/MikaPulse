import 'package:myfinance/shared/widgets/mika_avatar.dart';

/// A small, fully offline content pack for Mika's daily corner.
///
/// The selected entry is deterministic for the device's local calendar date,
/// so reopening PULSE does not reshuffle the greeting or daily activities.
class MikaCornerContent {
  const MikaCornerContent({
    required this.greeting,
    required this.question,
    required this.funFact,
    required this.motivation,
    required this.activity,
    required this.expression,
  });

  final String greeting;
  final String question;
  final String funFact;
  final String motivation;
  final String activity;
  final MikaExpression expression;

  static const List<MikaCornerContent> _dailyContent = [
    MikaCornerContent(
      greeting:
          "Senang kamu mampir. Mika sudah menyiapkan kejutan kecil untukmu!",
      question:
          'Kamu lebih memilih naga mungil yang bersin mengeluarkan kilau bintang, atau rubah yang meninggalkan jejak bintang di setiap langkahnya?',
      funFact:
          'Gurita punya tiga jantung. Dua memompa darah ke insang, sedangkan satu lagi memompanya ke seluruh tubuh.',
      motivation:
          'Hari ini tidak harus sempurna. Satu hal kecil yang baik sudah cukup untuk memulai.',
      activity: 'Mika sedang menjelajahi buku berisi fakta-fakta unik.',
      expression: MikaExpression.thinking,
    ),
    MikaCornerContent(
      greeting: 'Hari baru, lembaran baru. Senang bisa bertemu denganmu lagi!',
      question:
          'Kalau rumahmu punya satu ruangan rahasia, kamu pilih perpustakaan mungil atau rumah kaca yang penuh tanaman?',
      funFact:
          'Burung kolibri bisa terbang mundur, kemampuan yang jarang dimiliki burung lain.',
      motivation:
          'Kemajuan terkadang tidak terlihat. Teruslah melangkah, meski belum ada yang menyadarinya.',
      activity: 'Mika sedang menyirami koleksi tanaman kecilnya.',
      expression: MikaExpression.cheerful,
    ),
    MikaCornerContent(
      greeting:
          'Halo, halo! Mika sudah menyiapkan sedikit ruang untuk kebahagiaanmu hari ini.',
      question:
          'Teman mungil mana yang akan kamu pilih: awan seukuran saku atau kelinci bulan yang suka mengantuk?',
      funFact:
          'Kupu-kupu mengecap rasa menggunakan sensor yang ada di kakinya.',
      motivation:
          'Hari yang berjalan lebih lambat tetap layak dijalani. Beri dirimu ruang untuk bernapas.',
      activity:
          'Mika sedang beristirahat sambil menikmati secangkir teh hangat.',
      expression: MikaExpression.relaxed,
    ),
    MikaCornerContent(
      greeting:
          'Selamat datang kembali! Siap menemukan satu hal kecil yang menyenangkan?',
      question:
          'Kamu lebih ingin menjelajahi kota kaca di bawah laut atau desa tersembunyi di antara pepohonan raksasa?',
      funFact: 'Satu hari di Venus lebih lama daripada satu tahunnya.',
      motivation:
          'Tidak apa-apa belajar sambil berjalan. Kamu tidak harus punya semua jawabannya sekarang.',
      activity: 'Mika sedang menggambar tempat yang ada di dalam khayalannya.',
      expression: MikaExpression.focused,
    ),
    MikaCornerContent(
      greeting:
          'Psst… Mika senang kamu ada di sini. Ada pertanyaan kecil untukmu!',
      question:
          'Kalau satu benda biasa bisa berubah menjadi benda ajaib, kamu pilih tas punggung atau lampu mejamu?',
      funFact:
          'Wombat menghasilkan kotoran berbentuk kubus. Bentuk itu membuatnya tidak mudah menggelinding.',
      motivation:
          'Langkah kecil tetap membawamu maju. Ambil langkah berikutnya dengan ritmemu sendiri.',
      activity: 'Mika sedang menata bintang-bintang kecil di mejanya.',
      expression: MikaExpression.confident,
    ),
    MikaCornerContent(
      greeting:
          'Salam kecil dari Mika! Semoga ada sesuatu yang membuatmu tersenyum hari ini.',
      question:
          'Kamu lebih memilih bisa memahami semua burung atau berbicara dengan setiap tanaman hias?',
      funFact: 'Sekelompok flamingo dalam bahasa Inggris disebut flamboyance.',
      motivation:
          'Kamu sudah melewati setiap hari sulit yang datang sejauh ini. Hari ini, tetaplah bersikap baik kepada dirimu sendiri.',
      activity: 'Mika sedang mendengarkan kicauan burung dari luar jendelanya.',
      expression: MikaExpression.cheerful,
    ),
    MikaCornerContent(
      greeting:
          'Hai lagi! Mari sisihkan sedikit waktu untuk sesuatu yang menyenangkan.',
      question:
          'Untuk petualangan akhir pekan, kamu lebih memilih kapal selam mungil atau kapal udara mungil?',
      funFact:
          'Secara botani, pisang termasuk buah beri, sedangkan stroberi bukan buah beri sejati.',
      motivation:
          'Beristirahat bukan berarti membuang waktu. Terkadang justru itulah yang membantumu melanjutkan perjalanan.',
      activity: 'Mika sedang merencanakan petualangan kecil untuk akhir pekan.',
      expression: MikaExpression.thinking,
    ),
    MikaCornerContent(
      greeting:
          'Mika hadir untuk mengecek kabar baikmu hari ini. Bagaimana harimu?',
      question:
          'Kamu lebih suka tinggal di tepi danau yang tenang atau di atas toko buku yang nyaman?',
      funFact:
          'Madu bisa mengkristal secara alami. Itu bukan berarti madunya sudah basi.',
      motivation:
          'Jangan bandingkan bab pertamamu dengan bab kedua puluh milik orang lain.',
      activity:
          'Mika sedang membaca buku di dekat jendela yang terkena sinar matahari.',
      expression: MikaExpression.relaxed,
    ),
    MikaCornerContent(
      greeting:
          'Kamu sudah sampai di sini. Itu saja sudah cukup menjadi alasan untuk merayakan sesuatu!',
      question:
          'Kalau bisa langsung mahir dalam satu keterampilan, kamu pilih membuat keramik atau membuat miniatur kayu?',
      funFact:
          'Kucing tidak memiliki reseptor pengecap manis yang berfungsi seperti manusia, jadi mereka tidak merasakan rasa manis dengan cara yang sama.',
      motivation:
          'Lakukan satu hal bermanfaat, satu hal baik, dan sisakan sedikit ruang untuk bersenang-senang.',
      activity: 'Mika sedang membuat hadiah kecil buatan tangan.',
      expression: MikaExpression.focused,
    ),
    MikaCornerContent(
      greeting:
          'Halo! Mika membawa satu pemikiran kecil untuk menemani harimu.',
      question:
          'Kamu lebih memilih menemukan air terjun tersembunyi atau taman bercahaya di malam hari?',
      funFact:
          'Bulan perlahan menjauh dari Bumi sekitar 3,8 sentimeter setiap tahun.',
      motivation:
          'Tidak apa-apa kalau hari ini kamu hanya mampu memulai. Memulai juga sebuah kemajuan.',
      activity: 'Mika sedang mengamati langit senja yang berubah warna.',
      expression: MikaExpression.explaining,
    ),
    MikaCornerContent(
      greeting:
          'Selamat datang di sudut kecil yang menenangkan ini. Mika senang kamu mampir.',
      question:
          'Kamu lebih memilih robot ramah yang bisa memasak atau robot ramah yang bisa merapikan kamarmu?',
      funFact:
          'Jupiter berputar dengan sangat cepat: satu hari di sana berlangsung sekitar sepuluh jam di Bumi.',
      motivation:
          'Rutinitas yang baik seharusnya mendukung hidupmu, bukan membuat hidupmu terasa semakin sempit.',
      activity: 'Mika sedang merapikan mejanya sebelum memulai proyek baru.',
      expression: MikaExpression.confident,
    ),
    MikaCornerContent(
      greeting: 'Tok, tok! Mika datang membawa sedikit rasa penasaran.',
      question:
          'Kamu lebih memilih menemukan peta menuju pulau rahasia atau kunci untuk membuka menara tua yang misterius?',
      funFact:
          'Gagak dapat mengenali wajah manusia satu per satu dan mengingatnya.',
      motivation:
          'Kamu boleh mengubah arah tanpa harus menganggap perjalanan sebelumnya sebagai kegagalan.',
      activity: 'Mika sedang mempelajari sebuah peta kecil yang misterius.',
      expression: MikaExpression.thinking,
    ),
    MikaCornerContent(
      greeting: 'Ada momen kecil yang baru untukmu. Terima kasih sudah mampir!',
      question:
          'Kamu lebih memilih punya taman yang menumbuhkan bintang-bintang kecil atau air mancur yang memainkan musik?',
      funFact:
          'Beberapa lumba-lumba menggunakan siulan khas untuk saling mengenali.',
      motivation:
          'Berikan perhatianmu pada hal-hal yang benar-benar penting. Sisanya bisa menunggu.',
      activity: 'Mika sedang bersenandung mengikuti lagu kesukaannya.',
      expression: MikaExpression.cheerful,
    ),
    MikaCornerContent(
      greeting:
          'Hai! Mika sudah menyiapkan tempat paling nyaman di sudut ini untukmu.',
      question:
          'Kamu lebih ingin menghabiskan malam di rumah pohon atau kabin nyaman di tepi laut?',
      funFact:
          'Menara Eiffel dari logam bisa sedikit lebih tinggi saat cuaca panas karena logam memuai ketika dipanaskan.',
      motivation:
          'Kamu boleh bangga pada hal-hal kecil yang berhasil kamu hadapi hari ini.',
      activity: 'Mika sedang bersantai di kursi baca favoritnya.',
      expression: MikaExpression.relaxed,
    ),
  ];

  static MikaCornerContent forDate(DateTime date) {
    final localDate = DateTime(date.year, date.month, date.day);
    final dayKey =
        DateTime.utc(
          localDate.year,
          localDate.month,
          localDate.day,
        ).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    return _dailyContent[dayKey % _dailyContent.length];
  }

  static String greetingForHour(int hour) {
    if (hour >= 5 && hour < 11) return 'Selamat pagi!';
    if (hour >= 11 && hour < 15) return 'Selamat siang!';
    if (hour >= 15 && hour < 19) return 'Selamat sore!';
    return 'Selamat malam!';
  }

  static int get contentCount => _dailyContent.length;
}
