
import 'package:flutter/material.dart';
import 'package:putarpanenfinal/features/bantu_olah/progres_pekerjaan_%20screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DetailPekerjaanScreen extends StatefulWidget {
  final Map<String, dynamic> pekerjaan;

  const DetailPekerjaanScreen({
    super.key,
    required this.pekerjaan,
  });

  @override
  State<DetailPekerjaanScreen> createState() =>
      _DetailPekerjaanScreenState();
}

class _DetailPekerjaanScreenState
    extends State<DetailPekerjaanScreen> {
  final db = Supabase.instance.client;

  bool loading = true;
  bool mengirim = false;
  Map<String, dynamic>? peserta;

  Map<String, dynamic> get pekerjaan => widget.pekerjaan;

  double angka(dynamic value) =>
      double.tryParse(value?.toString() ?? '') ?? 0;

  String rupiah(dynamic value) {
    final hasil = angka(value).round().toString();
    return 'Rp${hasil.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    )}';
  }

  String tanggal(dynamic value) {
    if (value == null) return 'Tidak ditentukan';

    final parsed = DateTime.tryParse(value.toString());
    if (parsed == null) return '-';

    return '${parsed.day.toString().padLeft(2, '0')}/'
        '${parsed.month.toString().padLeft(2, '0')}/'
        '${parsed.year}';
  }

  @override
  void initState() {
    super.initState();
    cekPeserta();
  }

  Future<void> cekPeserta() async {
    try {
      final user = db.auth.currentUser;

      if (user == null) {
        if (mounted) setState(() => loading = false);
        return;
      }

      final idPekerjaan =
          int.tryParse(pekerjaan['id']?.toString() ?? '');

      if (idPekerjaan == null) {
        throw Exception('ID pekerjaan tidak valid');
      }

      final response = await db
          .from('peserta_olah')
          .select()
          .eq('pekerjaan_id', idPekerjaan)
          .eq('user_id', user.id)
          .maybeSingle();

      if (!mounted) return;

      setState(() {
        peserta = response;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat peserta: $e')),
      );
    }
  }

  Future<void> ajukanPekerjaan() async {
    final user = db.auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan login terlebih dahulu.'),
        ),
      );
      return;
    }

    final idPekerjaan =
        int.tryParse(pekerjaan['id']?.toString() ?? '');

    if (idPekerjaan == null) return;

    final metode =
        pekerjaan['metode_penerimaan']?.toString() ?? 'lamaran';

    if (metode == 'penugasan') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kegiatan ini menggunakan sistem penugasan BUMDes.'),
        ),
      );
      return;
    }

    setState(() => mengirim = true);

    try {
      await db.from('peserta_olah').insert({
        'pekerjaan_id': idPekerjaan,
        'user_id': user.id,
        'metode': 'melamar',
        'status': 'menunggu',
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lamaran berhasil dikirim!'),
          backgroundColor: Colors.green,
        ),
      );

      await cekPeserta();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengirim lamaran: $e')),
      );
    } finally {
      if (mounted) setState(() => mengirim = false);
    }
  }

  Future<void> bukaProgres() async {
    if (peserta == null) return;

    final status = peserta!['status']?.toString() ?? '';

    if (!['diterima', 'berjalan'].contains(status)) return;

    final pesertaId =
        int.tryParse(peserta!['id']?.toString() ?? '');

    if (pesertaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ID peserta tidak valid')),
      );
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProgresPekerjaanScreen(
          pesertaId: pesertaId,
          namaPekerjaan:
              pekerjaan['nama_pekerjaan']?.toString() ??
              'Pekerjaan Olah',
        ),
      ),
    );

    if (mounted) cekPeserta();
  }

  @override
  Widget build(BuildContext context) {
    final status = pekerjaan['status']?.toString() ?? 'dibuka';
    final metode =
        pekerjaan['metode_penerimaan']?.toString() ?? 'lamaran';

    final statusPeserta = peserta?['status']?.toString() ?? '';

    final bisaMelamar =
        status == 'dibuka' &&
        metode != 'penugasan' &&
        peserta == null;

    final bisaUpdateProgres =
        peserta != null &&
        ['diterima', 'berjalan'].contains(statusPeserta);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F3),
      appBar: AppBar(
        title: const Text('Detail Kegiatan'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(18),
              children: [
                _header(),
                const SizedBox(height: 18),
                _upahTarget(),
                const SizedBox(height: 18),
                _informasi(),
                const SizedBox(height: 18),
                _mekanisme(metode),
                const SizedBox(height: 18),

                if (peserta != null) ...[
                  _statusPeserta(),
                  const SizedBox(height: 20),
                ],

                if (peserta == null && metode == 'penugasan')
                  _infoPenugasan(),

                if (bisaMelamar)
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: mengirim ? null : ajukanPekerjaan,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        foregroundColor: Colors.white,
                      ),
                      child: mengirim
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text('Ajukan Diri Sekarang'),
                    ),
                  ),

                if (bisaUpdateProgres)
                  SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: bukaProgres,
                      icon: const Icon(Icons.trending_up),
                      label: const Text('Update Progres Pengerjaan'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _header() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF2E7D32),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.eco_outlined,
              color: Colors.white, size: 40),
          const SizedBox(height: 15),
          Text(
            pekerjaan['nama_pekerjaan']?.toString() ?? '-',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            pekerjaan['produk']?.toString() ?? '-',
            style: const TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _upahTarget() {
    return Row(
      children: [
        Expanded(
          child: _cardInfo(
            Icons.payments_outlined,
            'Estimasi upah',
            '${rupiah(pekerjaan['estimasi_upah_min'])} - '
                '${rupiah(pekerjaan['estimasi_upah_max'])}',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _cardInfo(
            Icons.flag_outlined,
            'Target produksi',
            '${pekerjaan['target_produksi'] ?? '-'} '
                '${pekerjaan['satuan_target'] ?? ''}',
          ),
        ),
      ],
    );
  }

  Widget _cardInfo(IconData icon, String title, String value) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF2E7D32)),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(
            fontSize: 11,
            color: Colors.grey,
          )),
          const SizedBox(height: 5),
          Text(value, style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          )),
        ],
      ),
    );
  }

  Widget _informasi() {
    return _section('Informasi Kegiatan', [
      _baris('Deskripsi', pekerjaan['deskripsi']?.toString() ?? '-'),
      _baris('Kuota pekerja', '${pekerjaan['kuota_pekerja'] ?? '-'} orang'),
      _baris('Batas pengerjaan', tanggal(pekerjaan['batas_pengerjaan'])),
      _baris('Status', pekerjaan['status']?.toString() ?? '-'),
    ]);
  }

  Widget _mekanisme(String metode) {
    final keterangan = metode == 'penugasan'
        ? 'Peserta dipilih dan ditugaskan langsung oleh BUMDes.'
        : metode == 'gabungan'
            ? 'Peserta dapat mengajukan diri atau dipilih langsung oleh BUMDes.'
            : 'Masyarakat dapat mengajukan diri untuk mengikuti kegiatan ini.';

    return _section('Mekanisme Keikutsertaan', [
      Text(keterangan, style: const TextStyle(
        fontSize: 12,
        height: 1.6,
      )),
    ]);
  }

  Widget _statusPeserta() {
    final status = peserta?['status']?.toString() ?? 'menunggu';

    final keterangan = {
      'menunggu': 'Lamaranmu menunggu keputusan BUMDes.',
      'diterima': 'Lamaran diterima. Kamu sudah bisa mulai bekerja.',
      'berjalan': 'Kegiatan sedang kamu kerjakan.',
      'selesai': 'Kegiatanmu telah selesai.',
      'ditolak': 'Lamaranmu belum diterima BUMDes.',
    }[status] ?? 'Status keikutsertaan: $status';

    return _section('Status Keikutsertaan', [
      Text(status.toUpperCase(), style: const TextStyle(
        fontWeight: FontWeight.bold,
        color: Color(0xFF2E7D32),
      )),
      const SizedBox(height: 7),
      Text(keterangan),
    ]);
  }

  Widget _infoPenugasan() {
    return _section('Informasi Penugasan', [
      const Text(
        'Kegiatan ini menggunakan sistem penugasan. '
        'Jika BUMDes memilihmu, informasi kegiatan akan muncul '
        'di menu Pekerjaan Saya.',
        style: TextStyle(fontSize: 12, height: 1.6),
      ),
    ]);
  }

  Widget _section(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: Color(0xFF26332A),
          )),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _baris(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(label, style: const TextStyle(
              color: Colors.grey,
              fontSize: 11,
            )),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
            )),
          ),
        ],
      ),
    );
  }
}
