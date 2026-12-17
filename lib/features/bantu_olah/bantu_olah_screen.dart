
import 'package:flutter/material.dart';
import 'package:putarpanenfinal/features/bantu_olah/progres_pekerjaan_%20screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'detail_pekerjaan_screen.dart';
import 'detail_alur_pekerjaan_screen.dart';

class BantuOlahScreen extends StatefulWidget {
  const BantuOlahScreen({super.key});

  @override
  State<BantuOlahScreen> createState() => _BantuOlahScreenState();
}

class _BantuOlahScreenState extends State<BantuOlahScreen> {
  final db = Supabase.instance.client;

  bool loading = true;
  bool tabAktif = false;

  List<Map<String, dynamic>> stok = [];
  List<Map<String, dynamic>> kegiatan = [];
  List<Map<String, dynamic>> pekerjaanSaya = [];

  double totalStok = 0;

  static const hijau = Color(0xFF2E7D32);
  static const background = Color(0xFFF6F8F3);

  @override
  void initState() {
    super.initState();
    loadData();
  }

  double angka(dynamic value) {
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  String formatAngka(dynamic value) {
    return angka(value).toStringAsFixed(1);
  }

  String rupiah(dynamic value) {
    final nominal = angka(value).round();
    final hasil = nominal.toString();

    return 'Rp${hasil.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    )}';
  }

  String namaBahan(dynamic value) {
    if (value is Map) {
      return value['nama']?.toString() ?? 'Bahan';
    }
    return 'Bahan';
  }

  Color warnaStatus(String status) {
    switch (status) {
      case 'menunggu':
        return Colors.orange;
      case 'diterima':
        return Colors.blue;
      case 'berjalan':
        return Colors.green;
      case 'selesai':
        return Colors.teal;
      case 'ditolak':
      case 'dibatalkan':
        return Colors.red;
      case 'dibuka':
        return hijau;
      default:
        return Colors.grey;
    }
  }

  String labelStatus(String status) {
    switch (status) {
      case 'menunggu':
        return 'Menunggu keputusan BUMDes';
      case 'diterima':
        return 'Diterima BUMDes';
      case 'berjalan':
        return 'Sedang dikerjakan';
      case 'selesai':
        return 'Selesai';
      case 'ditolak':
        return 'Tidak diterima';
      case 'dibatalkan':
        return 'Dibatalkan';
      case 'dibuka':
        return 'Tersedia';
      default:
        return status;
    }
  }

  // =========================
  // LOAD DATA
  // =========================

  Future<void> loadData() async {
    if (mounted) setState(() => loading = true);

    try {
      final stokResponse = await db
          .from('stok_bahan')
          .select('jumlah_tersedia, satuan, bahan(nama)')
          .gt('jumlah_tersedia', 0);

      final stokData =
          List<Map<String, dynamic>>.from(stokResponse);

      final kegiatanResponse = await db
          .from('pekerjaan_olah')
          .select()
          .inFilter('status', ['dibuka', 'berjalan'])
          .order('created_at', ascending: false);

      final kegiatanData =
          List<Map<String, dynamic>>.from(kegiatanResponse);

      List<Map<String, dynamic>> saya = [];

      final user = db.auth.currentUser;

      if (user != null) {
        final pesertaResponse = await db
            .from('peserta_olah')
            .select()
            .eq('user_id', user.id)
            .order('created_at', ascending: false);

        final pesertaData =
            List<Map<String, dynamic>>.from(pesertaResponse);

        final ids = pesertaData
            .map((item) => item['pekerjaan_id'])
            .where((id) => id != null)
            .toSet()
            .toList();

        if (ids.isNotEmpty) {
          final detailResponse = await db
              .from('pekerjaan_olah')
              .select()
              .inFilter('id', ids);

          final detailData =
              List<Map<String, dynamic>>.from(detailResponse);

          final detailMap = {
            for (final item in detailData)
              item['id'].toString(): item,
          };

          saya = pesertaData.map((peserta) {
            final id = peserta['pekerjaan_id'];

            return {
              ...peserta,
              'pekerjaan': detailMap[id.toString()] ?? {},
            };
          }).toList();
        }
      }

      double total = 0;
      for (final item in stokData) {
        total += angka(item['jumlah_tersedia']);
      }

      if (!mounted) return;

      setState(() {
        stok = stokData;
        kegiatan = kegiatanData;
        pekerjaanSaya = saya;
        totalStok = total;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat data Bantu Olah: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: hijau,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Bantu Olah',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: loadData,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(color: hijau),
            )
          : RefreshIndicator(
              onRefresh: loadData,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 30),
                children: [
                  _header(),
                  _ringkasan(),
                  _daftarStok(),
                  _menu(),
                  if (!tabAktif) ...[
                    _judul(
                      'Kegiatan Pengolahan',
                      'Kegiatan yang dibuka oleh BUMDes',
                    ),
                    _daftarKegiatan(),
                  ] else ...[
                    _judul(
                      'Pekerjaan Saya',
                      'Pantau lamaran dan penugasanmu',
                    ),
                    _daftarPekerjaanSaya(),
                  ],
                ],
              ),
            ),
    );
  }

  // =========================
  // HEADER
  // =========================

  Widget _header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
      decoration: const BoxDecoration(
        color: hijau,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(25),
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.eco_outlined, color: Colors.white, size: 43),
          SizedBox(height: 13),
          Text(
            'Ubah Hasil Panen Jadi Manfaat!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 7),
          Text(
            'Ikut berkontribusi mengolah hasil panen bersama BUMDes. Ciptakan produk bernilai dan dapatkan upah dari pekerjaanmu.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // RINGKASAN
  // =========================

  Widget _ringkasan() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
      child: Row(
        children: [
          Expanded(
            child: _summaryCard(
              Icons.inventory_2_outlined,
              'Stok tersedia',
              formatAngka(totalStok),
              'Akumulasi kuantitas',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _summaryCard(
              Icons.factory_outlined,
              'Kegiatan aktif',
              kegiatan.length.toString(),
              'Dikelola BUMDes',
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(
    IconData icon,
    String title,
    String value,
    String subtitle,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: hijau, size: 25),
          const SizedBox(height: 10),
          Text(title,
              style: const TextStyle(color: Colors.grey, fontSize: 11)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF1B5E20),
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(subtitle,
              style: const TextStyle(color: Colors.grey, fontSize: 9)),
        ],
      ),
    );
  }

  // =========================
  // STOK
  // =========================

  Widget _daftarStok() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bahan Tersedia untuk Diolah',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 11),
          if (stok.isEmpty)
            _kosong(
              Icons.inventory_2_outlined,
              'Belum ada bahan tersedia',
              'Stok bahan akan tampil setelah tersedia di inventaris BUMDes.',
            )
          else
            ...stok.take(4).map((item) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.eco_outlined, color: hijau),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        namaBahan(item['bahan']),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '${formatAngka(item['jumlah_tersedia'])} ${item['satuan'] ?? ''}',
                      style: const TextStyle(
                        color: hijau,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  // =========================
  // MENU
  // =========================

  Widget _menu() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Menu Bantu Olah',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _menuItem(Icons.list_alt, 'Kegiatan Olah', false),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _menuItem(
                  Icons.assignment_ind_outlined,
                  'Pekerjaan Saya',
                  true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _menuItem(IconData icon, String title, bool selected) {
    final aktif = tabAktif == selected;

    return InkWell(
      onTap: () => setState(() => tabAktif = selected),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
        decoration: BoxDecoration(
          color: aktif ? const Color(0xFFE8F5E9) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: aktif ? hijau : Colors.transparent,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: hijau, size: 27),
            const SizedBox(height: 7),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================
  // JUDUL
  // =========================

  Widget _judul(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 5, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.grey, fontSize: 11),
          ),
        ],
      ),
    );
  }

  // =========================
  // KEGIATAN
  // =========================

  Widget _daftarKegiatan() {
    if (kegiatan.isEmpty) {
      return _kosong(
        Icons.factory_outlined,
        'Belum ada kegiatan pengolahan',
        'Kegiatan baru akan tampil setelah BUMDes membukanya.',
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        children: kegiatan.map(_kegiatanCard).toList(),
      ),
    );
  }

  Widget _kegiatanCard(Map<String, dynamic> item) {
    final status = item['status']?.toString() ?? 'dibuka';

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailPekerjaanScreen(pekerjaan: item),
          ),
        ).then((_) => loadData());
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 13),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.eco_outlined, color: hijau, size: 27),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['nama_pekerjaan']?.toString() ?? '-',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item['produk']?.toString() ?? '-',
                        style: const TextStyle(color: Colors.grey, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                _statusBadge(status),
              ],
            ),
            const Divider(height: 25),
            Row(
              children: [
                Expanded(
                  child: _detailMini(
                    Icons.payments_outlined,
                    'Upah estimasi',
                    '${rupiah(item['estimasi_upah_min'])} - ${rupiah(item['estimasi_upah_max'])}',
                  ),
                ),
                Expanded(
                  child: _detailMini(
                    Icons.flag_outlined,
                    'Target',
                    '${item['target_produksi'] ?? '-'} ${item['satuan_target'] ?? ''}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            const Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Lihat kegiatan →',
                style: TextStyle(
                  color: hijau,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================
  // PEKERJAAN SAYA
  // =========================

  Widget _daftarPekerjaanSaya() {
    if (pekerjaanSaya.isEmpty) {
      return _kosong(
        Icons.assignment_outlined,
        'Belum mengikuti kegiatan',
        'Lamaran dan penugasan dari BUMDes akan tampil di sini.',
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        children: pekerjaanSaya.map((item) {
          final pekerjaan = item['pekerjaan'] is Map
              ? Map<String, dynamic>.from(item['pekerjaan'])
              : <String, dynamic>{};

          final status = item['status']?.toString() ?? 'menunggu';

          final nama = pekerjaan['nama_pekerjaan']?.toString() ??
              'Kegiatan pengolahan';

          return InkWell(
            onTap: () {
              final pesertaId = int.tryParse(item['id'].toString());

              if (pesertaId == null) return;

              if (status == 'menunggu') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DetailAlurPekerjaanScreen(
                      pesertaId: pesertaId,
                      namaPekerjaan: nama,
                    ),
                  ),
                );
              } else if (status == 'diterima' || status == 'berjalan') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProgresPekerjaanScreen(
                      pesertaId: pesertaId,
                      namaPekerjaan: nama,
                    ),
                  ),
                ).then((_) => loadData());
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DetailAlurPekerjaanScreen(
                      pesertaId: pesertaId,
                      namaPekerjaan: nama,
                    ),
                  ),
                );
              }
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.agriculture,
                          color: hijau,
                          size: 25,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          nama,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios,
                        size: 15,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    pekerjaan['produk']?.toString() ?? '-',
                    style: const TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                  const SizedBox(height: 13),
                  Row(
                    children: [
                      _statusBadge(status),
                      const Spacer(),
                      Text(
                        item['metode'] == 'penugasan'
                            ? 'Ditugaskan BUMDes'
                            : 'Lamaran pribadi',
                        style: const TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(),
                  Row(
                    children: [
                      const Icon(Icons.timeline, color: hijau, size: 17),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          status == 'menunggu'
                              ? 'Lihat informasi alur pekerjaan sampai penerimaan upah'
                              : status == 'diterima' || status == 'berjalan'
                                  ? 'Buka aktivitas dan update progres pekerjaan'
                                  : 'Lihat informasi tahapan pekerjaan',
                          style: const TextStyle(
                            fontSize: 11,
                            color: hijau,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // =========================
  // KOMPONEN
  // =========================

  Widget _detailMini(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: hijau, size: 18),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(color: Colors.grey, fontSize: 10)),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _statusBadge(String status) {
    final color = warnaStatus(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        labelStatus(status),
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _kosong(IconData icon, String title, String subtitle) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 18),
      padding: const EdgeInsets.all(27),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, size: 43, color: Colors.grey),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 11,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
