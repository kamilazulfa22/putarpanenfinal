
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class EdukasiScreen extends StatefulWidget {
  const EdukasiScreen({super.key});

  @override
  State<EdukasiScreen> createState() => _EdukasiScreenState();
}

class _EdukasiScreenState extends State<EdukasiScreen> {
  static const Color darkGreen = Color(0xFF245C3A);
  static const Color lightGreen = Color(0xFFEAF4EC);

  String kategoriAktif = 'Semua';

  final List<String> kategori = [
    'Semua',
    'Menanam',
    'Merawat',
    'Panen',
    'Pengolahan',
  ];

  final List<Map<String, dynamic>> artikel = [
    {
      'judul': 'Cara Menanam Cabai di Polybag',
      'kategori': 'Menanam',
      'deskripsi': 'Panduan menanam cabai sendiri di rumah.',
      'durasi': '5 menit baca',
      'icon': Icons.spa,
      'warna': Color(0xFFE8F5E9),
      'langkah': [
        'Siapkan benih cabai yang berkualitas dan sudah matang.',
        'Semai benih pada media tanam yang gembur dan lembap.',
        'Setelah bibit memiliki beberapa daun, pindahkan ke polybag.',
        'Gunakan campuran tanah, kompos, dan sekam sebagai media tanam.',
        'Letakkan tanaman di tempat yang mendapat sinar matahari.',
        'Lakukan penyiraman secara teratur dan hindari genangan air.',
      ],
    },
    {
      'judul': 'Mengenal Cara Menanam Tomat',
      'kategori': 'Menanam',
      'deskripsi': 'Mulai menanam tomat dari benih hingga tumbuh.',
      'durasi': '4 menit baca',
      'icon': Icons.eco,
      'warna': Color(0xFFFFF1E5),
      'langkah': [
        'Pilih benih tomat yang sehat dan berkualitas.',
        'Semai benih pada wadah berisi media tanam.',
        'Jaga kelembapan media selama proses perkecambahan.',
        'Pindahkan bibit ke lahan atau pot setelah cukup kuat.',
        'Pasang penyangga agar batang tomat tidak mudah roboh.',
        'Lakukan penyiraman dan pemupukan sesuai kebutuhan.',
      ],
    },
    {
      'judul': 'Mengatasi Daun Sayuran Menguning',
      'kategori': 'Merawat',
      'deskripsi': 'Kenali penyebab dan cara mengatasinya.',
      'durasi': '3 menit baca',
      'icon': Icons.health_and_safety,
      'warna': Color(0xFFFFF8D9),
      'langkah': [
        'Periksa apakah tanaman mendapat air terlalu banyak atau terlalu sedikit.',
        'Pastikan tanah memiliki drainase yang baik.',
        'Amati bagian daun untuk mengetahui adanya hama atau penyakit.',
        'Periksa kondisi media tanam dan kebutuhan nutrisi tanaman.',
        'Buang daun yang sudah rusak parah menggunakan alat bersih.',
        'Pantau perubahan kondisi tanaman setelah perawatan.',
      ],
    },
    {
      'judul': 'Tips Merawat Tanaman Sayuran',
      'kategori': 'Merawat',
      'deskripsi': 'Cara menjaga tanaman tetap sehat dan produktif.',
      'durasi': '4 menit baca',
      'icon': Icons.water_drop,
      'warna': Color(0xFFE3F2FD),
      'langkah': [
        'Siram tanaman sesuai kebutuhan dan kondisi cuaca.',
        'Pastikan tanaman mendapatkan sinar matahari yang cukup.',
        'Gunakan pupuk sesuai jenis dan usia tanaman.',
        'Bersihkan gulma yang tumbuh di sekitar tanaman.',
        'Periksa daun dan batang secara rutin untuk mendeteksi hama.',
        'Pastikan jarak antartanaman tidak terlalu rapat.',
      ],
    },
    {
      'judul': 'Cara Memanen Sayuran dengan Benar',
      'kategori': 'Panen',
      'deskripsi': 'Menjaga hasil panen agar tetap segar dan berkualitas.',
      'durasi': '3 menit baca',
      'icon': Icons.agriculture,
      'warna': Color(0xFFE8F5E9),
      'langkah': [
        'Kenali ciri sayuran yang sudah siap dipanen.',
        'Panen pada waktu yang tepat sesuai jenis sayuran.',
        'Gunakan alat panen yang bersih dan tajam.',
        'Hindari menarik atau merusak bagian tanaman.',
        'Pisahkan hasil panen yang rusak dari yang masih bagus.',
        'Simpan hasil panen di tempat bersih dan sesuai kebutuhan suhu.',
      ],
    },
    {
      'judul': 'Mengolah Sampah Sayuran Menjadi Kompos',
      'kategori': 'Pengolahan',
      'deskripsi': 'Manfaatkan sisa sayuran menjadi pupuk organik.',
      'durasi': '5 menit baca',
      'icon': Icons.compost,
      'warna': Color(0xFFF1E8D9),
      'langkah': [
        'Kumpulkan sisa sayuran dan bahan organik yang mudah terurai.',
        'Potong bahan menjadi bagian kecil agar lebih cepat terurai.',
        'Campurkan dengan bahan kering seperti daun kering.',
        'Masukkan ke wadah kompos yang memiliki sirkulasi udara.',
        'Jaga kelembapan dan aduk secara berkala.',
        'Tunggu hingga bahan berubah menjadi kompos berwarna gelap dan berbau tanah.',
      ],
    },
  ];

  final List<Map<String, String>> video = [
    {
      'judul': 'Tutorial Menanam Cabai untuk Pemula',
      'kategori': 'Menanam',
      'durasi': 'Video tutorial',
      'query': 'cara menanam cabai untuk pemula',
    },
    {
      'judul': 'Cara Merawat Tanaman Tomat',
      'kategori': 'Merawat',
      'durasi': 'Video tutorial',
      'query': 'cara merawat tanaman tomat',
    },
    {
      'judul': 'Cara Membuat Pupuk Kompos',
      'kategori': 'Pengolahan',
      'durasi': 'Video tutorial',
      'query': 'cara membuat pupuk kompos dari sampah sayuran',
    },
  ];

  List<Map<String, dynamic>> get artikelTampil {
    if (kategoriAktif == 'Semua') return artikel;
    return artikel
        .where((item) => item['kategori'] == kategoriAktif)
        .toList();
  }

  Future<void> bukaYouTube(String query) async {
    final url = Uri.parse(
      'https://www.youtube.com/results?search_query=${Uri.encodeComponent(query)}',
    );

    try {
      final berhasil = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );

      if (!berhasil && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak dapat membuka YouTube')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Terjadi kesalahan saat membuka video')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Edukasi',
          style: TextStyle(
            color: Color(0xFF245C3A),
            fontWeight: FontWeight.bold,
            fontSize: 21,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(),
            _kategoriSection(),
            _artikelSection(),
            _videoSection(),
            _tipsSection(),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF245C3A), Color(0xFF438A55)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.menu_book, color: Colors.white, size: 35),
          const SizedBox(height: 14),
          const Text(
            'Belajar Pertanian\nJadi Lebih Mudah!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              height: 1.3,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Temukan tutorial menanam, merawat, memanen, '
            'hingga mengolah hasil pertanian.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
            ),
            // child: const Text(
            //   'Mulai Belajar  →',
            //   style: TextStyle(
            //     color: darkGreen,
            //     fontWeight: FontWeight.bold,
            //     fontSize: 12,
            //   ),
            // ),
          ),
        ],
      ),
    );
  }

  Widget _kategoriSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Kategori Pembelajaran', 'Pilih topik yang ingin dipelajari'),
        const SizedBox(height: 12),
        SizedBox(
          height: 42,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: kategori.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final item = kategori[index];
              final aktif = kategoriAktif == item;

              return ChoiceChip(
                label: Text(item),
                selected: aktif,
                selectedColor: darkGreen,
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                  color: aktif ? Colors.white : darkGreen,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                side: BorderSide(
                  color: aktif ? darkGreen : Colors.grey.shade300,
                ),
                onSelected: (_) {
                  setState(() => kategoriAktif = item);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _artikelSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Artikel & Tutorial', 'Panduan praktis untuk petani'),
        const SizedBox(height: 12),
        if (artikelTampil.isEmpty)
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text('Belum ada artikel pada kategori ini.'),
          ),
        ...artikelTampil.map((item) => _artikelCard(item)),
      ],
    );
  }

  Widget _artikelCard(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ArtikelDetailScreen(artikel: item),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              Container(
                height: 76,
                width: 76,
                decoration: BoxDecoration(
                  color: item['warna'],
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  item['icon'],
                  size: 35,
                  color: darkGreen,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['kategori'],
                      style: const TextStyle(
                        color: darkGreen,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item['judul'],
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item['deskripsi'],
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      item['durasi'],
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 15,
                color: darkGreen,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _videoSection() {
    final videoTampil = kategoriAktif == 'Semua'
        ? video
        : video.where((item) => item['kategori'] == kategoriAktif).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Video Tutorial', 'Belajar langsung melalui video'),
        const SizedBox(height: 12),
        if (videoTampil.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('Belum ada video untuk kategori ini.'),
          ),
        ...videoTampil.map(
          (item) => Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => bukaYouTube(item['query']!),
              child: Row(
                children: [
                  Container(
                    width: 105,
                    height: 85,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.horizontal(
                        left: Radius.circular(16),
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const Icon(
                          Icons.ondemand_video,
                          size: 40,
                          color: darkGreen,
                        ),
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.play_arrow,
                            color: Colors.red,
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['kategori']!,
                            style: const TextStyle(
                              color: darkGreen,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            item['judul']!,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tonton di YouTube  →',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _tipsSection() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 5, 16, 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: lightGreen,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb, color: darkGreen, size: 27),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tips Hari Ini',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Jangan menyiram tanaman secara berlebihan. '
                  'Perhatikan kelembapan tanah agar akar tetap sehat '
                  'dan tidak mudah membusuk.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: Color(0xFF435B49),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 23, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF263A2D),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class ArtikelDetailScreen extends StatelessWidget {
  final Map<String, dynamic> artikel;

  const ArtikelDetailScreen({
    super.key,
    required this.artikel,
  });

  static const Color darkGreen = Color(0xFF245C3A);

  @override
  Widget build(BuildContext context) {
    final List<String> langkah = List<String>.from(artikel['langkah']);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F6),
      appBar: AppBar(
        title: const Text(
          'Panduan Pertanian',
          style: TextStyle(color: darkGreen, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: darkGreen,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 170,
              decoration: BoxDecoration(
                color: artikel['warna'],
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                artikel['icon'],
                size: 75,
                color: darkGreen,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              artikel['kategori'],
              style: const TextStyle(
                color: darkGreen,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              artikel['judul'],
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              artikel['deskripsi'],
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'Langkah-langkah',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: darkGreen,
              ),
            ),
            const SizedBox(height: 15),
            ...List.generate(langkah.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 30,
                      width: 30,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE3F0E5),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: darkGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        langkah[index],
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF4EC),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'Catatan: Sesuaikan praktik budidaya dengan jenis tanaman, '
                'kondisi tanah, cuaca, dan lingkungan setempat.',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  color: darkGreen,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
