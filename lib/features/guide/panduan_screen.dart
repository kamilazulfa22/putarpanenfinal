
import 'package:flutter/material.dart';

class PanduanScreen extends StatelessWidget {
  const PanduanScreen({super.key});

  static const Color primaryGreen = Color(0xFF8BC63F);
  static const Color darkGreen = Color(0xFF003D2F);

  final List<Map<String, dynamic>> panduan = const [
    {
      'title': 'Analisis Limbah',
      'subtitle': 'Analisis limbah pertanian menggunakan AI.',
      'icon': Icons.center_focus_strong,
      'color': Color(0xFF63C43D),
      'steps': [
        'Buka menu Analisis Limbah di Beranda.',
        'Ambil foto atau unggah gambar limbah pertanian.',
        'Pastikan objek limbah terlihat jelas.',
        'Tekan tombol Analisis.',
        'Tunggu AI memproses gambar.',
        'Baca hasil analisis dan rekomendasi pemanfaatannya.',
      ],
    },
    {
      'title': 'Setor Panen',
      'subtitle': 'Ajukan hasil panen untuk disetorkan ke BUMDes.',
      'icon': Icons.agriculture,
      'color': Color(0xFF003D2F),
      'steps': [
        'Buka menu Setor Panen di Beranda.',
        'Pilih jenis panen yang ingin disetorkan.',
        'Isi perkiraan berat hasil panen.',
        'Pilih pemilik hasil panen.',
        'Unggah foto hasil panen.',
        'Lengkapi keterangan jika diperlukan.',
        'Kirim pengajuan setor panen.',
        'Tunggu analisis AI dan validasi admin.',
        'Jika disetujui, ikuti arahan admin untuk menyerahkan panen ke BUMDes.',
      ],
    },
    {
      'title': 'Bantu Olah',
      'subtitle': 'Pelajari pemanfaatan limbah menjadi produk bernilai.',
      'icon': Icons.recycling,
      'color': Color(0xFFA0A33F),
      'steps': [
        'Buka menu Bantu Olah di Beranda.',
        'Pilih jenis limbah yang ingin dimanfaatkan.',
        'Pelajari ide pengolahan yang tersedia.',
        'Ikuti bahan dan langkah pengolahan.',
        'Manfaatkan hasil olahan sesuai kebutuhan.',
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F9F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFFD2F4B8),
        foregroundColor: darkGreen,
        elevation: 0,
        title: const Text(
          'Panduan PutarPanen',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFD2F4B8),
              Color(0xFFF6F9F3),
              Colors.white,
            ],
            stops: [0, 0.35, 1],
          ),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kenali Fitur PutarPanen 🌱',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Ikuti panduan berikut agar kamu lebih mudah '
                  'menggunakan setiap fitur PutarPanen.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 25),
                ...panduan.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 15),
                    child: _PanduanCard(
                      title: item['title'] as String,
                      subtitle: item['subtitle'] as String,
                      icon: item['icon'] as IconData,
                      color: item['color'] as Color,
                      onTap: () {
                        _showDetail(context, item);
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDetail(
    BuildContext context,
    Map<String, dynamic> item,
  ) {
    final steps = item['steps'] as List<String>;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 25),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 45,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: (item['color'] as Color)
                              .withOpacity(0.15),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Icon(
                          item['icon'] as IconData,
                          color: item['color'] as Color,
                          size: 27,
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Text(
                          item['title'] as String,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: darkGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Langkah-langkah penggunaan',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...List.generate(steps.length, (index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE5F5D9),
                              borderRadius: BorderRadius.circular(10),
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
                            child: Padding(
                              padding: const EdgeInsets.only(top: 5),
                              child: Text(
                                steps[index],
                                style: const TextStyle(
                                  fontSize: 13,
                                  height: 1.5,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 5),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: darkGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Mengerti'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PanduanCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _PanduanCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.black12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.13),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 27,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: HomeScreenColors.darkGreen,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        height: 1.4,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: Colors.black38,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeScreenColors {
  static const Color darkGreen = Color(0xFF003D2F);
}
