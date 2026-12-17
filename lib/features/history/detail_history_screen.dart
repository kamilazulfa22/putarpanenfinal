
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DetailHistoryScreen extends StatelessWidget {
  final Map<String, dynamic> data;

  const DetailHistoryScreen({
    super.key,
    required this.data,
  });

  static const Color primary = Color(0xFF2E7D32);
  static const Color background = Color(0xFFF7F9F7);

  String get status => data['status']?.toString() ?? '';

  String formatDate(dynamic value) {
    if (value == null) return '-';

    try {
      final date = DateTime.parse(value.toString()).toLocal();

      const months = [
        'Januari', 'Februari', 'Maret', 'April',
        'Mei', 'Juni', 'Juli', 'Agustus',
        'September', 'Oktober', 'November', 'Desember'
      ];

      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (_) {
      return '-';
    }
  }

  String formatRupiah(dynamic value) {
    if (value == null) return '-';

    final number = num.tryParse(value.toString());
    if (number == null) return '-';

    final formatted = number.toStringAsFixed(0);
    final result = formatted.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp$result';
  }

  String statusLabel(String value) {
    switch (value) {
      case 'menunggu_validasi':
        return 'Menunggu Validasi';
      case 'setoran_disetujui':
        return 'Setoran Disetujui';
      case 'dalam_perjalanan':
        return 'Dalam Perjalanan ke BUMDes';
      case 'diterima_bumdes':
        return 'Diterima BUMDes';
      case 'menunggu_konfirmasi_harga':
        return 'Menunggu Konfirmasi Harga';
      case 'harga_disetujui':
        return 'Harga Disetujui';
      case 'menunggu_pengambilan':
        return 'Menunggu Pengambilan';
      case 'dibatalkan':
        return 'Setoran Dibatalkan';
      case 'ditolak':
        return 'Setoran Ditolak';
      case 'selesai':
        return 'Setoran Selesai';
      default:
        return 'Status Belum Tersedia';
    }
  }

  Color statusColor(String value) {
    switch (value) {
      case 'selesai':
      case 'harga_disetujui':
        return Colors.green;
      case 'menunggu_validasi':
      case 'menunggu_konfirmasi_harga':
      case 'menunggu_pengambilan':
        return Colors.orange;
      case 'setoran_disetujui':
      case 'diterima_bumdes':
        return Colors.blue;
      case 'dalam_perjalanan':
        return Colors.deepPurple;
      case 'ditolak':
      case 'dibatalkan':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;

    final fotoPath = data['foto_path']?.toString();

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Detail Riwayat Setoran',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // FOTO PANEN
            _sectionTitle('Foto Hasil Panen'),
            const SizedBox(height: 10),

            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: double.infinity,
                height: 210,
                color: Colors.green.shade50,
                child: fotoPath == null || fotoPath.isEmpty
                    ? const Icon(
                        Icons.image_not_supported_outlined,
                        color: Colors.grey,
                        size: 55,
                      )
                    : FutureBuilder<String>(
                        future: supabase.storage
                            .from('panen-images')
                            .createSignedUrl(fotoPath, 3600),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(
                                color: primary,
                              ),
                            );
                          }

                          if (!snapshot.hasData) {
                            return const Icon(
                              Icons.broken_image_outlined,
                              color: Colors.grey,
                              size: 50,
                            );
                          }

                          return Image.network(
                            snapshot.data!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            errorBuilder: (_, __, ___) {
                              return const Icon(
                                Icons.broken_image_outlined,
                                size: 50,
                              );
                            },
                          );
                        },
                      ),
              ),
            ),

            const SizedBox(height: 22),

            // STATUS TERKINI
            _sectionTitle('Status Setoran'),
            const SizedBox(height: 10),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: statusColor(status).withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: statusColor(status).withOpacity(0.25),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: statusColor(status),
                    size: 25,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      statusLabel(status),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: statusColor(status),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // INFORMASI PENGAJUAN
            _sectionTitle('Informasi Pengajuan'),
            const SizedBox(height: 10),

            _infoCard(
              icon: Icons.eco_outlined,
              label: 'Jenis Panen',
              value: data['jenis_panen']?.toString() ?? '-',
            ),

            _infoCard(
              icon: Icons.scale_outlined,
              label: 'Estimasi Berat',
              value: '${data['estimasi_berat'] ?? '-'} kg',
            ),

            _infoCard(
              icon: Icons.calendar_today_outlined,
              label: 'Tanggal Pengajuan',
              value: formatDate(data['created_at']),
            ),

            const SizedBox(height: 24),

            // HASIL PEMERIKSAAN BUMDES
            _sectionTitle('Hasil Pemeriksaan BUMDes'),
            const SizedBox(height: 5),

            const Text(
              'Informasi ini diisi setelah barang diterima dan diperiksa oleh BUMDes.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 12),

            _infoCard(
              icon: Icons.scale,
              label: 'Berat Aktual',
              value: data['berat_aktual'] == null
                  ? 'Belum diperiksa'
                  : '${data['berat_aktual']} kg',
            ),

            _infoCard(
              icon: Icons.verified_outlined,
              label: 'Kualitas Panen',
              value: data['kualitas_panen']?.toString() ??
                  'Belum diperiksa',
            ),

            const SizedBox(height: 24),

            // PENAWARAN HARGA
            _sectionTitle('Penawaran Harga'),
            const SizedBox(height: 10),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  _priceRow(
                    'Harga per kg',
                    data['harga_per_kg'] == null
                        ? 'Belum ditentukan'
                        : formatRupiah(data['harga_per_kg']),
                  ),

                  const Divider(height: 22),

                  _priceRow(
                    'Berat aktual',
                    data['berat_aktual'] == null
                        ? 'Belum ditentukan'
                        : '${data['berat_aktual']} kg',
                  ),

                  const Divider(height: 22),

                  _priceRow(
                    'Total penawaran',
                    data['total_harga'] == null
                        ? 'Belum ditentukan'
                        : formatRupiah(data['total_harga']),
                    bold: true,
                  ),
                ],
              ),
            ),

            if (data['catatan_admin'] != null &&
                data['catatan_admin'].toString().isNotEmpty) ...[
              const SizedBox(height: 14),
              _noteCard(
                title: 'Catatan BUMDes',
                content: data['catatan_admin'].toString(),
              ),
            ],

            if (data['alasan_penolakan'] != null &&
                data['alasan_penolakan'].toString().isNotEmpty) ...[
              const SizedBox(height: 14),
              _noteCard(
                title: 'Alasan Penolakan',
                content: data['alasan_penolakan'].toString(),
                isError: true,
              ),
            ],

            const SizedBox(height: 24),

            // TIMELINE
            _sectionTitle('Progres Setoran'),
            const SizedBox(height: 16),

            _buildTimeline(),

            const SizedBox(height: 24),

            // INFORMASI AKHIR
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: primary,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Perubahan status, hasil pemeriksaan, dan penawaran harga diperbarui oleh admin BUMDes. Petani dapat melihat informasi tersebut melalui halaman ini.',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: Color(0xFF263238),
      ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: primary, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceRow(
    String label,
    String value, {
    bool bold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 13,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: bold ? 16 : 14,
              fontWeight: FontWeight.bold,
              color: bold ? primary : Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _noteCard({
    required String title,
    required String content,
    bool isError = false,
  }) {
    final color = isError ? Colors.red : Colors.blue;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            content,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline() {
    final steps = [
      {
        'status': 'menunggu_validasi',
        'title': 'Menunggu Validasi',
        'description': 'Pengajuan sedang diperiksa oleh admin.',
        'icon': Icons.hourglass_top,
      },
      {
        'status': 'setoran_disetujui',
        'title': 'Setoran Disetujui',
        'description': 'Pengajuan disetujui untuk dikirim ke BUMDes.',
        'icon': Icons.verified_outlined,
      },
      {
        'status': 'dalam_perjalanan',
        'title': 'Dalam Perjalanan ke BUMDes',
        'description': 'Hasil panen sedang dikirim ke BUMDes.',
        'icon': Icons.local_shipping_outlined,
      },
      {
        'status': 'diterima_bumdes',
        'title': 'Diterima BUMDes',
        'description': 'Barang diterima untuk pemeriksaan fisik.',
        'icon': Icons.inventory_2_outlined,
      },
      {
        'status': 'menunggu_konfirmasi_harga',
        'title': 'Menunggu Konfirmasi Harga',
        'description': 'BUMDes telah memberikan penawaran harga.',
        'icon': Icons.payments_outlined,
      },
      {
        'status': 'harga_disetujui',
        'title': 'Harga Disetujui',
        'description': 'Petani menyetujui harga yang ditawarkan.',
        'icon': Icons.thumb_up_alt_outlined,
      },
      {
        'status': 'selesai',
        'title': 'Setoran Selesai',
        'description': 'Pembayaran telah diselesaikan.',
        'icon': Icons.check_circle_outline,
      },
    ];

    final specialStatus = [
      'ditolak',
      'menunggu_pengambilan',
      'dibatalkan',
    ];

    if (specialStatus.contains(status)) {
      return _specialStatus();
    }

    final currentIndex = steps.indexWhere(
      (step) => step['status'] == status,
    );

    if (currentIndex == -1) {
      return const Text(
        'Progres belum tersedia.',
        style: TextStyle(color: Colors.grey),
      );
    }

    return Column(
      children: List.generate(steps.length, (index) {
        final completed = index <= currentIndex;
        final current = index == currentIndex;
        final step = steps[index];

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 36,
                child: Column(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: completed
                            ? primary
                            : Colors.grey.shade200,
                      ),
                      child: Icon(
                        step['icon'] as IconData,
                        color: completed ? Colors.white : Colors.grey,
                        size: 18,
                      ),
                    ),
                    if (index != steps.length - 1)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: index < currentIndex
                              ? primary
                              : Colors.grey.shade300,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 25),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step['title'] as String,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: completed
                              ? primary
                              : Colors.grey.shade500,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        step['description'] as String,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                          height: 1.4,
                        ),
                      ),
                      if (current)
                        const Padding(
                          padding: EdgeInsets.only(top: 7),
                          child: Text(
                            'Status saat ini',
                            style: TextStyle(
                              color: primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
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
    );
  }

  Widget _specialStatus() {
    late String title;
    late String description;
    late IconData icon;
    late Color color;

    switch (status) {
      case 'ditolak':
        title = 'Setoran Ditolak';
        description = data['alasan_penolakan']?.toString() ??
            'Pengajuan tidak dapat dilanjutkan.';
        icon = Icons.cancel_outlined;
        color = Colors.red;
        break;

      case 'menunggu_pengambilan':
        title = 'Menunggu Pengambilan';
        description =
            'Petani tidak menyetujui harga. Barang menunggu untuk diambil kembali dari BUMDes.';
        icon = Icons.inventory_outlined;
        color = Colors.orange;
        break;

      default:
        title = 'Setoran Dibatalkan';
        description =
            'Proses pembatalan telah diselesaikan dan barang telah diserahkan kembali kepada petani.';
        icon = Icons.cancel_outlined;
        color = Colors.red;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: color,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
