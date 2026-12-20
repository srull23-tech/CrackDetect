import '../model/news.dart';

/// Data awal berita edukasi yang ditanam ke SQLite saat pertama kali
/// aplikasi dijalankan. Setelah itu berita dikelola (CRUD) lewat database.
List<NewsArticle> buildSeedNewsArticles({int? authorId}) {
  final now = DateTime.now();

  return [
    NewsArticle(
      title: 'Mengenal Jenis Retakan pada Beton',
      category: 'Beton',
      description:
          'Kenali berbagai jenis retakan pada beton, penyebabnya, '
          'serta hal yang perlu diperhatikan.',
      imageUrl: 'https://images.unsplash.com/photo-1541888946425-d81bb19240f5?w=1000',
      iconKey: 'foundation',
      readTime: '5 menit',
      authorId: authorId,
      createdAt: now.toIso8601String(),
      sections: const [
        ArticleSection(
          title: 'Apa Itu Retakan Beton?',
          body:
              'Retakan beton merupakan kondisi ketika permukaan atau '
              'bagian dalam beton mengalami pemisahan sehingga terlihat '
              'seperti garis atau celah. Retakan dapat muncul pada '
              'dinding, lantai, kolom, balok, maupun elemen konstruksi '
              'lainnya.\n\n'
              'Tidak semua retakan memiliki tingkat risiko yang sama. '
              'Ada retakan yang hanya terjadi pada lapisan permukaan, '
              'tetapi ada juga yang berkaitan dengan kondisi struktur '
              'bangunan.',
        ),
        ArticleSection(
          title: 'Jenis-Jenis Retakan',
          body:
              '1. Retak rambut (Hairline Crack)\n'
              'Retakan yang sangat tipis dan biasanya terlihat pada '
              'permukaan beton atau dinding. Retakan ini dapat berkaitan '
              'dengan penyusutan material.\n\n'
              '2. Retak susut (Shrinkage Crack)\n'
              'Retakan yang dapat muncul ketika beton kehilangan kadar '
              'air selama proses pengeringan atau pengerasan.\n\n'
              '3. Retak struktural (Structural Crack)\n'
              'Retakan yang dapat berkaitan dengan beban berlebih, '
              'pergerakan struktur, atau masalah pada elemen penahan '
              'beban. Kondisi ini membutuhkan pemeriksaan lebih lanjut.',
        ),
        ArticleSection(
          title: 'Apa yang Perlu Diperhatikan?',
          body:
              'Perhatikan lokasi retakan, arah garis, panjang, lebar, '
              'dan perubahan kondisinya dari waktu ke waktu. '
              'Dokumentasikan retakan menggunakan foto agar '
              'perkembangannya dapat dibandingkan.\n\n'
              'Jika retakan semakin melebar, muncul berulang, atau '
              'disertai perubahan bentuk bangunan, mintalah pemeriksaan '
              'dari tenaga ahli.',
        ),
      ],
    ),
    NewsArticle(
      title: 'Penyebab Keretakan pada Dinding Bangunan',
      category: 'Retakan',
      description:
          'Ketahui faktor yang dapat menyebabkan dinding bangunan '
          'mengalami keretakan.',
      imageUrl: 'https://images.unsplash.com/photo-1504307651254-35680f356dfd?w=1000',
      iconKey: 'repair',
      readTime: '5 menit',
      authorId: authorId,
      createdAt: now.subtract(const Duration(days: 1)).toIso8601String(),
      sections: const [
        ArticleSection(
          title: 'Mengapa Dinding Bisa Retak?',
          body:
              'Dinding merupakan bagian bangunan yang dapat mengalami '
              'perubahan akibat kondisi material, suhu, kelembapan, '
              'maupun pergerakan struktur.\n\n'
              'Retakan bisa terlihat dalam bentuk garis vertikal, '
              'horizontal, diagonal, atau pola tertentu. Bentuk retakan '
              'dapat menjadi petunjuk awal, tetapi belum cukup untuk '
              'memastikan penyebab kerusakannya.',
        ),
        ArticleSection(
          title: 'Beberapa Penyebab Umum',
          body:
              '1. Penyusutan material\n'
              'Perubahan kadar air pada material dapat menyebabkan '
              'penyusutan dan memunculkan retakan.\n\n'
              '2. Perubahan suhu\n'
              'Perubahan suhu dapat menyebabkan material memuai dan '
              'menyusut sehingga menimbulkan tegangan.\n\n'
              '3. Pergerakan tanah atau fondasi\n'
              'Perubahan kondisi tanah atau pergerakan fondasi dapat '
              'memengaruhi kondisi dinding.\n\n'
              '4. Kualitas pengerjaan\n'
              'Komposisi material dan proses pengerjaan yang kurang '
              'sesuai dapat memengaruhi kualitas dinding.',
        ),
        ArticleSection(
          title: 'Bagaimana Cara Mengamatinya?',
          body:
              'Amati apakah retakan mengalami perubahan ukuran, '
              'apakah muncul di sekitar pintu atau jendela, dan apakah '
              'terdapat tanda kerusakan lain.\n\n'
              'Jangan langsung menutup retakan tanpa memahami '
              'penyebabnya. Untuk retakan yang mencurigakan, lakukan '
              'pemeriksaan lebih lanjut oleh tenaga profesional.',
        ),
      ],
    ),
    NewsArticle(
      title: 'Tips Menjaga Kualitas Beton',
      category: 'Tips',
      description:
          'Langkah sederhana untuk membantu menjaga kualitas beton '
          'sejak proses pengerjaan.',
      imageUrl: 'https://images.unsplash.com/photo-1517581177682-a085bb7ffb15?w=1000',
      iconKey: 'tips',
      readTime: '4 menit',
      authorId: authorId,
      createdAt: now.subtract(const Duration(days: 2)).toIso8601String(),
      sections: const [
        ArticleSection(
          title: 'Pentingnya Menjaga Kualitas Beton',
          body:
              'Beton merupakan salah satu material utama dalam '
              'konstruksi bangunan. Kualitas beton dipengaruhi oleh '
              'pemilihan bahan, komposisi campuran, proses pengecoran, '
              'dan perawatan setelah pengecoran.\n\n'
              'Perawatan yang tepat membantu beton mencapai kondisi '
              'yang direncanakan dan mengurangi risiko masalah pada '
              'masa penggunaannya.',
        ),
        ArticleSection(
          title: 'Langkah-Langkah Perawatan',
          body:
              '1. Gunakan bahan yang sesuai\n'
              'Pastikan semen, agregat, dan air memiliki kualitas '
              'yang sesuai dengan kebutuhan pekerjaan.\n\n'
              '2. Perhatikan komposisi campuran\n'
              'Gunakan perbandingan campuran sesuai perencanaan '
              'teknis, bukan berdasarkan perkiraan semata.\n\n'
              '3. Lakukan pemadatan dengan baik\n'
              'Pemadatan membantu mengurangi rongga udara yang '
              'tidak diinginkan pada beton.\n\n'
              '4. Lakukan curing\n'
              'Perawatan setelah pengecoran diperlukan untuk '
              'menjaga kondisi kelembapan beton selama proses '
              'pengerasan sesuai metode yang digunakan.',
        ),
        ArticleSection(
          title: 'Lakukan Pemeriksaan Berkala',
          body:
              'Setelah beton digunakan, lakukan pemeriksaan visual '
              'secara berkala. Perhatikan perubahan permukaan, '
              'munculnya retakan, atau tanda kerusakan lainnya.\n\n'
              'Catatan pemeriksaan dapat membantu mengetahui '
              'kondisi bangunan dan menentukan apakah diperlukan '
              'pemeriksaan teknis lebih lanjut.',
        ),
      ],
    ),
    NewsArticle(
      title: 'Mengapa Pemeriksaan Bangunan Itu Penting?',
      category: 'Edukasi',
      description:
          'Pemeriksaan berkala membantu mengenali tanda kerusakan '
          'sebelum berkembang lebih jauh.',
      imageUrl: 'https://images.unsplash.com/photo-1511818966892-d7d671e672a2?w=1000',
      iconKey: 'check',
      readTime: '4 menit',
      authorId: authorId,
      createdAt: now.subtract(const Duration(days: 3)).toIso8601String(),
      sections: const [
        ArticleSection(
          title: 'Bangunan Perlu Diperiksa Secara Berkala',
          body:
              'Bangunan digunakan setiap hari dan dapat mengalami '
              'perubahan kondisi seiring waktu. Faktor lingkungan, '
              'usia material, penggunaan, dan beban dapat memengaruhi '
              'kondisi elemen konstruksi.\n\n'
              'Pemeriksaan berkala membantu menemukan tanda kerusakan '
              'lebih awal sehingga penanganan dapat direncanakan '
              'dengan lebih baik.',
        ),
        ArticleSection(
          title: 'Bagian yang Perlu Diperhatikan',
          body:
              'Beberapa bagian yang dapat diperiksa secara visual '
              'antara lain dinding, lantai, kolom, balok, dan '
              'permukaan beton lainnya.\n\n'
              'Perhatikan adanya retakan, perubahan bentuk, '
              'pengelupasan permukaan, atau tanda kerusakan lain.\n\n'
              'Setiap temuan sebaiknya dicatat dengan informasi '
              'lokasi dan dokumentasi foto.',
        ),
        ArticleSection(
          title: 'Manfaat Dokumentasi Pemeriksaan',
          body:
              'Dokumentasi membantu membandingkan kondisi bangunan '
              'dari waktu ke waktu. Foto yang diambil dari sudut '
              'serupa dapat membantu mengamati perubahan pada '
              'area yang sama.\n\n'
              'Pemeriksaan visual merupakan langkah awal dan '
              'tidak menggantikan pemeriksaan teknis oleh '
              'tenaga ahli.',
        ),
      ],
    ),
    NewsArticle(
      title: 'Perbedaan Retak Rambut dan Retak Struktural',
      category: 'Pengetahuan',
      description:
          'Memahami perbedaan retakan permukaan dan retakan yang '
          'dapat berkaitan dengan struktur bangunan.',
      imageUrl: 'https://images.unsplash.com/photo-1503387762-592deb58ef4e?w=1000',
      iconKey: 'search',
      readTime: '5 menit',
      authorId: authorId,
      createdAt: now.subtract(const Duration(days: 4)).toIso8601String(),
      sections: const [
        ArticleSection(
          title: 'Mengenal Retak Rambut',
          body:
              'Retak rambut merupakan retakan yang terlihat sangat '
              'tipis pada permukaan beton atau dinding. Retakan ini '
              'dapat berhubungan dengan penyusutan material, '
              'perubahan suhu, atau kondisi pengerjaan.\n\n'
              'Walaupun sering terlihat ringan, retakan tetap '
              'perlu diamati untuk mengetahui apakah terjadi '
              'perubahan dari waktu ke waktu.',
        ),
        ArticleSection(
          title: 'Mengenal Retak Struktural',
          body:
              'Retak struktural merupakan retakan yang dapat '
              'berkaitan dengan gangguan pada elemen struktur '
              'bangunan, misalnya kolom, balok, atau bagian '
              'yang menahan beban.\n\n'
              'Retakan seperti ini dapat berkaitan dengan beban '
              'berlebih, pergerakan fondasi, atau faktor teknis '
              'lainnya. Penilaiannya memerlukan pemeriksaan '
              'yang lebih mendalam.',
        ),
        ArticleSection(
          title: 'Bagaimana Membedakannya?',
          body:
              'Perbedaan retakan tidak dapat ditentukan hanya '
              'dari tebal atau tipisnya garis retakan. Lokasi, '
              'pola, perkembangan, dan kondisi bangunan juga '
              'perlu diperhatikan.\n\n'
              'Jika ditemukan retakan yang semakin besar atau '
              'disertai perubahan bentuk elemen bangunan, '
              'segera konsultasikan kepada tenaga ahli.',
        ),
      ],
    ),
  ];
}
