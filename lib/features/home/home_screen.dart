
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../analysis/analisis_limbah_screen.dart';
import '../harvest/setor_panen_screen.dart';
import '../history/history_screen.dart';
import '../guide/panduan_screen.dart';
import '../profile/profile_screen.dart';
import '../bantu_olah/bantu_olah_screen.dart';
import '../guide/edukasi_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const Color primaryGreen = Color(0xFF8BC63F);
  static const Color darkGreen = Color(0xFF003D2F);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  late final List<Widget> pages = [
    const _HomeContent(),
    const HistoryScreen(),
    const EdukasiScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: _HomeBottomNavigation(
        selectedIndex: selectedIndex,
        onTap: (index) {
          setState(() => selectedIndex = index);
        },
      ),
    );
  }
}

// =====================================================
// HOME CONTENT
// =====================================================

class _HomeContent extends StatelessWidget {
  const _HomeContent();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFD2F4B8),
            Color(0xFFE5F5D9),
            Color(0xFFF4F9EF),
            Colors.white,
          ],
          stops: [0.0, 0.30, 0.65, 1.0],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              _HeaderSection(),
              SizedBox(height: 28),
              _DashboardSection(),
              SizedBox(height: 30),
              _QuickAccessSection(),
              SizedBox(height: 30),
              _TopPanenSection(),
              SizedBox(height: 28),
              _HargaPasarSection(),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================
// HEADER
// =====================================================

class _HeaderSection extends StatelessWidget {
  const _HeaderSection();

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    final namaLengkap =
        user?.userMetadata?['nama_lengkap']?.toString().trim();

    final namaSapaan = (namaLengkap != null && namaLengkap.isNotEmpty)
        ? namaLengkap
        : 'Petani';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 25, 25, 0),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey.shade200,
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.asset(
              'assets/images/profile.png',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.person,
                size: 35,
                color: Colors.grey,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selamat datang, $namaSapaan!',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: HomeScreen.darkGreen,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                const Text(
                  'Ayo bersama kurangi limbah dan\n'
                  'ciptakan nilai baru!',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: HomeScreen.darkGreen,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.notifications_none_rounded,
            size: 27,
            color: HomeScreen.darkGreen,
          ),
        ],
      ),
    );
  }
}

// =====================================================
// DASHBOARD STATISTIK SUPABASE
// =====================================================

class _DashboardSection extends StatefulWidget {
  const _DashboardSection();

  @override
  State<_DashboardSection> createState() =>
      _DashboardSectionState();
}

class _DashboardSectionState extends State<_DashboardSection> {
  RealtimeChannel? dashboardChannel;
  final supabase = Supabase.instance.client;

  late Future<Map<String, dynamic>> statistikFuture;

  @override
  void initState() {
    super.initState();
    statistikFuture = loadStatistik();
    listenDashboardRealtime();
  }

  void listenDashboardRealtime() {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    dashboardChannel = supabase
        .channel('dashboard_setor_panen_${user.id}')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'setor_panen',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: user.id,
          ),
          callback: (payload) {
            if (mounted) {
              refreshStatistik();
            }
          },
        )
        .subscribe();
  }

  @override
  void dispose() {
    if (dashboardChannel != null) {
      supabase.removeChannel(dashboardChannel!);
    }
    super.dispose();
  }

  Future<Map<String, dynamic>> loadStatistik() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      return {
        'aktivitas': 0,
        'limbah': 0.0,
      };
    }

    final data = await supabase
        .from('setor_panen')
        .select('status, estimasi_berat')
        .eq('user_id', user.id);

    int aktivitas = 0;
    double limbah = 0;

    for (final item in data) {
      final status = item['status']?.toString();

      // Aktivitas yang belum selesai dan belum ditolak.
      if (status != 'selesai' &&
          status != 'ditolak' &&
          status != 'dibatalkan') {
        aktivitas++;
      }

      // Total berat transaksi yang sudah selesai.
      if (status == 'selesai') {
        final berat = double.tryParse(
              item['estimasi_berat']?.toString() ?? '0',
            ) ??
            0;

        limbah += berat;
      }
    }

    return {
      'aktivitas': aktivitas,
      'limbah': limbah,
    };
  }

  Future<void> refreshStatistik() async {
    setState(() {
      statistikFuture = loadStatistik();
    });

    await statistikFuture;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: statistikFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 145,
            child: Center(
              child: CircularProgressIndicator(
                color: HomeScreen.primaryGreen,
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Gagal memuat statistik.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                  IconButton(
                    onPressed: refreshStatistik,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
            ),
          );
        }

        final data = snapshot.data ?? {};

        final aktivitas = data['aktivitas'] ?? 0;
        final limbah = (data['limbah'] as num?)?.toDouble() ?? 0;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              GestureDetector(
                onTap: refreshStatistik,
                child: const Padding(
                  padding: EdgeInsets.only(bottom: 7),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Icon(
                        Icons.refresh,
                        size: 14,
                        color: HomeScreen.darkGreen,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Perbarui statistik',
                        style: TextStyle(
                          fontSize: 10,
                          color: HomeScreen.darkGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: _DashboardCard(
                      icon: Icons.monitor_heart_outlined,
                      title: 'Aktivitas\nberlangsung',
                      value: '$aktivitas',
                      unit: 'Aktivitas',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _DashboardCard(
                      icon: Icons.autorenew,
                      title: 'Limbah\nterselamatkan',
                      value: limbah.toStringAsFixed(
                        limbah % 1 == 0 ? 0 : 1,
                      ),
                      unit: 'Kilogram',
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String unit;

  const _DashboardCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 145,
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: HomeScreen.primaryGreen,
                size: 22,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: HomeScreen.primaryGreen,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: HomeScreen.primaryGreen,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            unit,
            style: const TextStyle(
              color: HomeScreen.primaryGreen,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// AKSES CEPAT
// =====================================================

class _QuickAccessSection extends StatelessWidget {
  const _QuickAccessSection();

  @override
  Widget build(BuildContext context) {
    final menus = [
      {
        'title': 'Analisis Limbah',
        'icon': Icons.center_focus_strong,
        'color': const Color(0xFF63C43D),
      },
      {
        'title': 'Setor Panen',
        'icon': Icons.agriculture,
        'color': const Color(0xFF003D2F),
      },
      {
        'title': 'Bantu Olah',
        'icon': Icons.crop_free,
        'color': const Color(0xFF8BC63F),
      },
      {
        'title': 'Panduan',
        'icon': Icons.help_outline_rounded,
        'color': const Color(0xFFA0A33F),
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Akses Cepat',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 15),
          Row(
            children: menus.map((menu) {
              return Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(19),
                  onTap: () {
                    final title = menu['title'];

                    Widget? destination;

                    if (title == 'Analisis Limbah') {
                      destination = const AnalisisLimbahScreen();
                    } else if (title == 'Setor Panen') {
                      destination = const SetorPanenScreen();
                    } else if (title == 'Panduan') {
                      destination = const PanduanScreen();
                    } else if (title == 'Bantu Olah') {
                      destination = const BantuOlahScreen();
                    }

                    if (destination != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => destination!,
                        ),
                      );
                    }
                  },
                  child: Column(
                    children: [
                      Container(
                        width: 66,
                        height: 66,
                        decoration: BoxDecoration(
                          color: menu['color'] as Color,
                          borderRadius: BorderRadius.circular(19),
                        ),
                        child: Icon(
                          menu['icon'] as IconData,
                          color: Colors.white,
                          size: 25,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        menu['title'] as String,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.black54,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// TOP 3 PANEN TERLARIS
// =====================================================

class _TopPanenSection extends StatefulWidget {
  const _TopPanenSection();

  @override
  State<_TopPanenSection> createState() =>
      _TopPanenSectionState();
}

class _TopPanenSectionState extends State<_TopPanenSection> {
  final supabase = Supabase.instance.client;

  late Future<List<Map<String, dynamic>>> topPanenFuture;

  @override
  void initState() {
    super.initState();
    topPanenFuture = loadTopPanen();
  }

  Future<List<Map<String, dynamic>>> loadTopPanen() async {
    final result = await supabase.rpc('get_top_panen');
    return List<Map<String, dynamic>>.from(result);
  }

  String? getGambarPanen(String nama) {
    final jenis = nama.toLowerCase().trim();

    if (jenis.contains('tomat')) {
      return 'assets/images/tomat.png';
    }

    if (jenis.contains('jagung')) {
      return 'assets/images/jagung.png';
    }

    if (jenis.contains('bawang')) {
      return 'assets/images/bawang_merah.png';
    }

    if (jenis.contains('cabai') || jenis.contains('cabe')) {
      return 'assets/images/cabai_rawit.png';
    }

    return null;
  }

  Widget gambarKomoditas(String nama) {
    final gambar = getGambarPanen(nama);

    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F6EB),
        borderRadius: BorderRadius.circular(13),
      ),
      clipBehavior: Clip.antiAlias,
      child: gambar != null
          ? Image.asset(
              gambar,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.image_not_supported_outlined,
                color: Colors.black26,
              ),
            )
          : const Icon(
              Icons.image_not_supported_outlined,
              color: Colors.black26,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Top 3 Panen Terlaris Disetor',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: HomeScreen.darkGreen,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Komoditas yang paling sering disetorkan seluruh pengguna.',
            style: TextStyle(
              fontSize: 11,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 14),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: topPanenFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (snapshot.hasError) {
                return _infoBox(
                  'Gagal memuat data panen. Periksa fungsi get_top_panen.',
                );
              }

              final data = snapshot.data ?? [];

              if (data.isEmpty) {
                return _infoBox('Belum ada data setoran panen.');
              }

              final topData = data.take(3).toList();

              return Column(
                children: List.generate(topData.length, (index) {
                  final item = topData[index];

                  final nama =
                      item['jenis_panen']?.toString() ?? '-';

                  final jumlah =
                      item['jumlah']?.toString() ?? '0';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.black12),
                    ),
                    child: Row(
                      children: [
                        gambarKomoditas(nama),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${index + 1}. $nama',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: HomeScreen.darkGreen,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$jumlah kali disetorkan',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (index == 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF5D9),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'TERATAS',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFB78300),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                }),
              );
            },
          ),
        ],
      ),
    );
  }
}

// =====================================================
// ESTIMASI HARGA SISA PANEN
// =====================================================

class _HargaPasarSection extends StatefulWidget {
  const _HargaPasarSection();

  @override
  State<_HargaPasarSection> createState() =>
      _HargaPasarSectionState();
}

class _HargaPasarSectionState extends State<_HargaPasarSection> {
  final supabase = Supabase.instance.client;

  late Future<List<Map<String, dynamic>>> hargaFuture;

  String? kondisiDipilih;

  @override
  void initState() {
    super.initState();
    hargaFuture = loadHarga();
  }

  Future<List<Map<String, dynamic>>> loadHarga() async {
    final result = await supabase
        .from('harga_sisa_panen')
        .select(
          'jenis_panen, kondisi, keterangan, urutan, satuan, harga_min, harga_max, tanggal_data',
        )
        .order('urutan')
        .order('jenis_panen');

    return List<Map<String, dynamic>>.from(result);
  }

  String formatRupiah(dynamic value) {
    final angka = double.tryParse(value?.toString() ?? '');

    if (angka == null) return '-';

    final hasil = angka.round().toString();
    final buffer = StringBuffer();

    for (int i = 0; i < hasil.length; i++) {
      buffer.write(hasil[i]);

      final sisa = hasil.length - i - 1;

      if (sisa > 0 && sisa % 3 == 0) {
        buffer.write('.');
      }
    }

    return 'Rp$buffer';
  }

  String formatRentang(
    dynamic min,
    dynamic max,
    String satuan,
  ) {
    return '${formatRupiah(min)} - '
        '${formatRupiah(max)}/$satuan';
  }

  TableRow headerRow() {
    const style = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.bold,
      color: Colors.white,
    );

    Widget cell(String text, {TextAlign align = TextAlign.left}) {
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        child: Text(text, style: style, textAlign: align),
      );
    }

    return TableRow(
      decoration: const BoxDecoration(
        color: HomeScreen.darkGreen,
      ),
      children: [
        cell('Komoditas'),
        cell('Kisaran Harga', align: TextAlign.right),
      ],
    );
  }

  TableRow dataRow(Map<String, dynamic> item, bool isOdd) {
    final nama = item['jenis_panen']?.toString() ?? '-';
    final satuan = item['satuan']?.toString() ?? 'kg';

    Widget cell(Widget child) {
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 11,
        ),
        child: child,
      );
    }

    return TableRow(
      decoration: BoxDecoration(
        color: isOdd ? const Color(0xFFF4F9EF) : Colors.white,
      ),
      children: [
        cell(
          Text(
            nama,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        cell(
          Text(
            formatRentang(
              item['harga_min'],
              item['harga_max'],
              satuan,
            ),
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: HomeScreen.darkGreen,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Estimasi Harga Sisa Panen',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: HomeScreen.darkGreen,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Kisaran harga hasil panen yang tidak lolos pasar, '
            'menyesuaikan kondisinya.',
            style: TextStyle(
              fontSize: 11,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 14),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: hargaFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (snapshot.hasError) {
                return _infoBox(
                  'Gagal memuat estimasi harga. Periksa tabel harga_sisa_panen.',
                );
              }

              final data = snapshot.data ?? [];

              if (data.isEmpty) {
                return _infoBox('Data harga belum tersedia.');
              }

              final kondisiList = <String, String>{};

              for (final item in data) {
                kondisiList.putIfAbsent(
                  item['kondisi']?.toString() ?? '',
                  () => item['keterangan']?.toString() ?? '',
                );
              }

              final aktif =
                  kondisiDipilih != null &&
                          kondisiList.containsKey(kondisiDipilih)
                      ? kondisiDipilih!
                      : kondisiList.keys.first;

              final rows = data
                  .where((e) => e['kondisi']?.toString() == aktif)
                  .toList();

              if (rows.isEmpty) {
                return _infoBox(
                  'Data harga untuk kondisi ini belum tersedia.',
                );
              }

              final tanggal = rows
                  .map((e) => e['tanggal_data']?.toString() ?? '')
                  .reduce((a, b) => a.compareTo(b) > 0 ? a : b);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: kondisiList.keys.map((k) {
                      final selected = k == aktif;

                      return ChoiceChip(
                        label: Text(
                          k,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? Colors.white
                                : HomeScreen.darkGreen,
                          ),
                        ),
                        selected: selected,
                        showCheckmark: false,
                        selectedColor: HomeScreen.darkGreen,
                        backgroundColor: Colors.white,
                        onSelected: (_) {
                          setState(() => kondisiDipilih = k);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    kondisiList[aktif] ?? '',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.black54,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.black12),
                    ),
                    child: Table(
                      columnWidths: const {
                        0: FlexColumnWidth(2),
                        1: FlexColumnWidth(3),
                      },
                      defaultVerticalAlignment:
                          TableCellVerticalAlignment.middle,
                      children: [
                        headerRow(),
                        for (int i = 0; i < rows.length; i++)
                          dataRow(rows[i], i.isOdd),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Acuan harga pasar diperbarui: $tanggal',
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.black54,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          const Text(
            'Ini hanya estimasi untuk hasil panen yang tidak lolos pasar. '
            'Harga pembelian resmi BUMDes dapat berbeda sesuai hasil '
            'pengecekan langsung.',
            style: TextStyle(
              fontSize: 10,
              color: Colors.black54,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// INFO BOX
// =====================================================

Widget _infoBox(String message) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: Colors.black12),
    ),
    child: Text(
      message,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 12,
        color: Colors.black54,
      ),
    ),
  );
}

// =====================================================
// BOTTOM NAVIGATION
// =====================================================

class _HomeBottomNavigation extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _HomeBottomNavigation({
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: 76,
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 8),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(40),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavItem(
              icon: Icons.home_rounded,
              label: 'Beranda',
              active: selectedIndex == 0,
              onTap: () => onTap(0),
            ),
            _NavItem(
              icon: Icons.history_rounded,
              label: 'Riwayat',
              active: selectedIndex == 1,
              onTap: () => onTap(1),
            ),
            _NavItem(
              icon: Icons.menu_book_outlined,
              label: 'Edukasi',
              active: selectedIndex == 2,
              onTap: () => onTap(2),
            ),
            _NavItem(
              icon: Icons.person_outline_rounded,
              label: 'Profil',
              active: selectedIndex == 3,
              onTap: () => onTap(3),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    this.active = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 24,
              color: active
                  ? HomeScreen.darkGreen
                  : Colors.black38,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight:
                    active ? FontWeight.bold : FontWeight.normal,
                color: active
                    ? HomeScreen.darkGreen
                    : Colors.black38,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
