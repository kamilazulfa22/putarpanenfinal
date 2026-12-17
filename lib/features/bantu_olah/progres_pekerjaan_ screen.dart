
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProgresPekerjaanScreen extends StatefulWidget {
  final int pesertaId;
  final String namaPekerjaan;

  const ProgresPekerjaanScreen({
    super.key,
    required this.pesertaId,
    required this.namaPekerjaan,
  });

  @override
  State<ProgresPekerjaanScreen> createState() =>
      _ProgresPekerjaanScreenState();
}

class _ProgresPekerjaanScreenState
    extends State<ProgresPekerjaanScreen> {
  final SupabaseClient db = Supabase.instance.client;
  final TextEditingController catatanController =
      TextEditingController();

  final List<Map<String, dynamic>> tahapan = [
    {
      'nama': 'Persiapan bahan',
      'icon': Icons.inventory_2_outlined,
      'deskripsi': 'Menyiapkan dan memilah bahan olahan',
    },
    {
      'nama': 'Pembersihan bahan',
      'icon': Icons.water_drop_outlined,
      'deskripsi': 'Membersihkan bahan sebelum diolah',
    },
    {
      'nama': 'Proses pengolahan',
      'icon': Icons.soup_kitchen_outlined,
      'deskripsi': 'Melakukan proses pengolahan bahan',
    },
    {
      'nama': 'Pengeringan',
      'icon': Icons.wb_sunny_outlined,
      'deskripsi': 'Mengeringkan hasil pengolahan',
    },
    {
      'nama': 'Pengemasan',
      'icon': Icons.inventory_outlined,
      'deskripsi': 'Mengemas produk hasil olahan',
    },
    {
      'nama': 'Selesai diolah',
      'icon': Icons.check_circle_outline,
      'deskripsi': 'Produk sudah selesai diproses',
    },
  ];

  String tahap = 'Persiapan bahan';
  bool loading = false;
  bool loadingRiwayat = true;

  List<Map<String, dynamic>> riwayat = [];

  @override
  void initState() {
    super.initState();
    ambilRiwayat();
  }

  @override
  void dispose() {
    catatanController.dispose();
    super.dispose();
  }

  Future<void> ambilRiwayat() async {
    try {
      final data = await db
          .from('progres_pekerjaan_olah')
          .select()
          .eq('peserta_id', widget.pesertaId)
          .order('created_at', ascending: false);

      if (!mounted) return;

      setState(() {
        riwayat = List<Map<String, dynamic>>.from(data);
        loadingRiwayat = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loadingRiwayat = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat riwayat: $e')),
      );
    }
  }

  Future<void> kirimProgres() async {
    final catatan = catatanController.text.trim();

    if (catatan.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Isi dulu aktivitas yang sedang kamu kerjakan.'),
        ),
      );
      return;
    }

    setState(() => loading = true);

    try {
      await db.from('progres_pekerjaan_olah').insert({
        'peserta_id': widget.pesertaId,
        'tahap': tahap,
        'catatan': catatan,
      });

      if (!mounted) return;

      catatanController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Progres berhasil dikirim!'),
          backgroundColor: Color(0xFF25865A),
        ),
      );

      await ambilRiwayat();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengirim progres: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  String formatTanggal(dynamic value) {
    if (value == null) return '-';

    final tanggal = DateTime.tryParse(value.toString())?.toLocal();
    if (tanggal == null) return '-';

    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];

    return '${tanggal.day} ${bulan[tanggal.month - 1]} '
        '${tanggal.year} • '
        '${tanggal.hour.toString().padLeft(2, '0')}:'
        '${tanggal.minute.toString().padLeft(2, '0')}';
  }

  IconData iconTahap(String nama) {
    for (final item in tahapan) {
      if (item['nama'] == nama) {
        return item['icon'] as IconData;
      }
    }
    return Icons.work_outline;
  }

  @override
  Widget build(BuildContext context) {
    const hijau = Color(0xFF25865A);
    const background = Color(0xFFF5F8F5);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: hijau,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Progres Pekerjaan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: ambilRiwayat,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            // INFORMASI PEKERJAAN
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: hijau,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.agriculture,
                        color: Colors.white,
                        size: 25,
                      ),
                      const SizedBox(width: 9),
                      Text(
                        'PEKERJAAN SAYA',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.namaPekerjaan,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Laporkan aktivitas pengolahan yang sedang kamu lakukan.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // TAHAP PENGOLAHAN
            const Text(
              'Tahap Pengolahan',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF26372D),
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Pilih tahap yang sedang kamu kerjakan.',
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 13),

            ...List.generate(tahapan.length, (index) {
              final item = tahapan[index];
              final nama = item['nama'] as String;
              final terpilih = tahap == nama;

              return GestureDetector(
                onTap: () {
                  setState(() => tahap = nama);
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: terpilih
                        ? const Color(0xFFE6F4EB)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: terpilih
                          ? hijau
                          : Colors.grey.shade200,
                      width: terpilih ? 1.6 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 43,
                        height: 43,
                        decoration: BoxDecoration(
                          color: terpilih
                              ? hijau
                              : const Color(0xFFF0F3F0),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          item['icon'] as IconData,
                          color: terpilih ? Colors.white : Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nama,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: terpilih
                                    ? hijau
                                    : const Color(0xFF26372D),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item['deskripsi'] as String,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        terpilih
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: terpilih ? hijau : Colors.grey,
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 15),

            // FORM CATATAN
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ceritakan Aktivitasmu',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Tuliskan apa yang sudah kamu kerjakan hari ini.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: catatanController,
                    maxLines: 5,
                    decoration: InputDecoration(
                      hintText:
                          'Contoh: Hari ini saya membersihkan kulit bawang, '
                          'memisahkan bagian yang masih bagus, kemudian '
                          'menyiapkan bahan untuk proses pengolahan...',
                      hintStyle: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF8FAF8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.grey.shade200,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.grey.shade200,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: hijau,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 17),

                  SizedBox(
                    width: double.infinity,
                    height: 51,
                    child: ElevatedButton.icon(
                      onPressed: loading ? null : kirimProgres,
                      icon: loading
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send_rounded),
                      label: Text(
                        loading ? 'Mengirim...' : 'Kirim Progres',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: hijau,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 27),

            // RIWAYAT
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Riwayat Aktivitas',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF26372D),
                  ),
                ),
                Text(
                  '${riwayat.length} laporan',
                  style: const TextStyle(
                    fontSize: 12,
                    color: hijau,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 13),

            if (loadingRiwayat)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(25),
                  child: CircularProgressIndicator(color: hijau),
                ),
              )
            else if (riwayat.isEmpty)
              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.assignment_outlined,
                      size: 42,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Belum ada aktivitas dilaporkan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Progres yang kamu kirim akan muncul di sini.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...riwayat.map((data) {
                final namaTahap =
                    data['tahap']?.toString() ?? 'Aktivitas';

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6F4EB),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          iconTahap(namaTahap),
                          color: hijau,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              namaTahap,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              data['catatan']?.toString() ?? '-',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF59645C),
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 9),
                            Row(
                              children: [
                                const Icon(
                                  Icons.access_time,
                                  size: 13,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  formatTanggal(data['created_at']),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}
