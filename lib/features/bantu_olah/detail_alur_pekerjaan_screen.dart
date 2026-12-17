
import 'package:flutter/material.dart';

class DetailAlurPekerjaanScreen extends StatelessWidget {
  final int pesertaId;
  final String namaPekerjaan;

  const DetailAlurPekerjaanScreen({
    super.key,
    required this.pesertaId,
    required this.namaPekerjaan,
  });

  static const hijau = Color(0xFF25865A);

  final List<Map<String, dynamic>> alur = const [
    {
      'judul': 'Menunggu keputusan BUMDes',
      'deskripsi':
          'Pengajuan pekerjaan sedang diperiksa oleh pihak BUMDes.',
      'icon': Icons.hourglass_top,
    },
    {
      'judul': 'Pengambilan bahan',
      'deskripsi':
          'Setelah disetujui, peserta mengambil bahan baku di BUMDes.',
      'icon': Icons.inventory_2_outlined,
    },
    {
      'judul': 'Proses pengolahan',
      'deskripsi':
          'Peserta mulai mengolah bahan menjadi produk, misalnya pupuk kompos atau bawang goreng.',
      'icon': Icons.agriculture,
    },
    {
      'judul': 'Update progres',
      'deskripsi':
          'Peserta mengirim foto dan catatan aktivitas selama proses pengolahan.',
      'icon': Icons.photo_camera_outlined,
    },
    {
      'judul': 'Setor hasil olahan',
      'deskripsi':
          'Produk yang sudah selesai diserahkan kembali kepada BUMDes untuk diperiksa.',
      'icon': Icons.local_shipping_outlined,
    },
    {
      'judul': 'Penerimaan upah',
      'deskripsi':
          'BUMDes memeriksa hasil produk dan menetapkan upah akhir peserta.',
      'icon': Icons.payments_outlined,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F5),
      appBar: AppBar(
        title: const Text('Detail Alur Pekerjaan'),
        backgroundColor: hijau,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: hijau,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PEKERJAAN SAYA',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 8),
                Text(
                  namaPekerjaan,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 21,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Menunggu keputusan BUMDes',
                    style: TextStyle(
                      color: hijau,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Alur Pengerjaan',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Berikut tahapan yang akan dilalui peserta sampai menerima upah.',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 20),

          ...List.generate(alur.length, (index) {
            final item = alur[index];
            final terakhir = index == alur.length - 1;
            final aktif = index == 0;

            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 48,
                    child: Column(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: aktif
                                ? const Color(0xFFE4F2E9)
                                : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(
                            item['icon'] as IconData,
                            color: aktif
                                ? hijau
                                : Colors.grey.shade400,
                          ),
                        ),
                        if (!terakhir)
                          Expanded(
                            child: Container(
                              width: 2,
                              constraints:
                                  const BoxConstraints(minHeight: 65),
                              color: Colors.grey.shade300,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: aktif
                            ? Colors.white
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: aktif
                              ? hijau.withOpacity(0.5)
                              : Colors.grey.shade200,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TAHAP ${index + 1}',
                            style: TextStyle(
                              color: aktif
                                  ? hijau
                                  : Colors.grey.shade400,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            item['judul'] as String,
                            style: TextStyle(
                              fontWeight: aktif
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontStyle: aktif
                                  ? FontStyle.normal
                                  : FontStyle.italic,
                              fontSize: 15,
                              color: aktif
                                  ? Colors.black87
                                  : Colors.grey.shade500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item['deskripsi'] as String,
                            style: TextStyle(
                              fontSize: 12,
                              color: aktif
                                  ? Colors.black54
                                  : Colors.grey.shade400,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
