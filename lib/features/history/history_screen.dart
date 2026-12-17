
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'detail_history_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final supabase = Supabase.instance.client;

  late Future<List<Map<String, dynamic>>> historyFuture;
  RealtimeChannel? historyChannel;

  String filterStatus = 'Semua';

  static const Color primaryColor = Color(0xFF2E7D32);
  static const Color darkGreen = Color(0xFF003D2F);

  @override
  void initState() {
    super.initState();
    historyFuture = getHistory();
    listenHistoryRealtime();
  }

  void listenHistoryRealtime() {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    historyChannel = supabase
        .channel('history_setor_panen_${user.id}')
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
              refreshHistory();
            }
          },
        )
        .subscribe();
  }

  @override
  void dispose() {
    if (historyChannel != null) {
      supabase.removeChannel(historyChannel!);
    }
    super.dispose();
  }
  // ==========================================
  // AMBIL RIWAYAT BERDASARKAN USER LOGIN
  // ==========================================

  Future<List<Map<String, dynamic>>> getHistory() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      return [];
    }

    final data = await supabase
        .from('setor_panen')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(data);
  }

  // ==========================================
  // REFRESH
  // ==========================================

  Future<void> refreshHistory() async {
    final future = getHistory();

    setState(() {
      historyFuture = future;
    });

    await future;
  }

  // ==========================================
  // STATUS COLOR
  // ==========================================

  Color statusColor(String? status) {
    switch (status) {
      case 'menunggu_validasi':
        return Colors.orange;

      case 'setoran_disetujui':
        return Colors.blue;

      case 'dalam_perjalanan':
        return Colors.deepPurple;

      case 'selesai':
        return Colors.green;

      case 'ditolak':
        return Colors.red;

      case 'dibatalkan':
        return Colors.grey;

      default:
        return Colors.grey;
    }
  }

  // ==========================================
  // STATUS LABEL
  // ==========================================

  String statusLabel(String? status) {
    switch (status) {
      case 'menunggu_validasi':
        return 'Menunggu Validasi';

      case 'setoran_disetujui':
        return 'Setoran Disetujui';

      case 'dalam_perjalanan':
        return 'Dalam Perjalanan ke BUMDes';

      case 'selesai':
        return 'Setoran Selesai';

      case 'ditolak':
        return 'Setoran Ditolak';

      case 'dibatalkan':
        return 'Setoran Dibatalkan';

      default:
        return status ?? 'Status Belum Tersedia';
    }
  }

  // ==========================================
  // FORMAT TANGGAL
  // ==========================================

  String formatDate(dynamic date) {
    if (date == null) return '-';

    try {
      final parsedDate =
          DateTime.parse(date.toString()).toLocal();

      const months = [
        'Januari',
        'Februari',
        'Maret',
        'April',
        'Mei',
        'Juni',
        'Juli',
        'Agustus',
        'September',
        'Oktober',
        'November',
        'Desember',
      ];

      return '${parsedDate.day} '
          '${months[parsedDate.month - 1]} '
          '${parsedDate.year}';
    } catch (_) {
      return '-';
    }
  }

  // ==========================================
  // FORMAT BERAT
  // ==========================================

  double getBerat(dynamic value) {
    return double.tryParse(value?.toString() ?? '0') ?? 0;
  }

  String formatBerat(double berat) {
    return berat.toStringAsFixed(
      berat % 1 == 0 ? 0 : 1,
    );
  }

  // ==========================================
  // BUKA DETAIL
  // ==========================================

  void openDetail(Map<String, dynamic> item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailHistoryScreen(data: item),
      ),
    ).then((_) {
      if (mounted) {
        refreshHistory();
      }
    });
  }

  // ==========================================
  // FOTO SUPABASE STORAGE
  // ==========================================

  Future<String?> getImageUrl(String? path) async {
    if (path == null || path.isEmpty) {
      return null;
    }

    try {
      return await supabase.storage
          .from('panen-images')
          .createSignedUrl(path, 3600);
    } catch (_) {
      return null;
    }
  }

  // ==========================================
  // FILTER STATUS
  // ==========================================

  List<Map<String, dynamic>> filterHistory(
    List<Map<String, dynamic>> history,
  ) {
    if (filterStatus == 'Semua') {
      return history;
    }

    if (filterStatus == 'Berlangsung') {
      return history.where((item) {
        final status = item['status']?.toString();

        return status != 'selesai' &&
            status != 'ditolak' &&
            status != 'dibatalkan';
      }).toList();
    }

    if (filterStatus == 'Selesai') {
      return history
          .where((item) => item['status'] == 'selesai')
          .toList();
    }

    if (filterStatus == 'Ditolak') {
      return history
          .where((item) =>
              item['status'] == 'ditolak' ||
              item['status'] == 'dibatalkan')
          .toList();
    }

    return history;
  }

  // ==========================================
  // RINGKASAN TRANSAKSI SELESAI
  // ==========================================

  Widget summaryCard(
    int selesaiCount,
    double totalBerat,
  ) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFE5F5D9),
            Color(0xFFD1EDBE),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.check_circle_outline,
              color: primaryColor,
              size: 29,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Setoran Selesai',
                  style: TextStyle(
                    color: darkGreen,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '$selesaiCount transaksi berhasil diselesaikan',
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${formatBerat(totalBerat)} kg',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: darkGreen,
                ),
              ),
              const Text(
                'Total berat',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // FILTER CHIP
  // ==========================================

  Widget filterChip(String label) {
    final selected = filterStatus == label;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: darkGreen,
      backgroundColor: Colors.white,
      side: BorderSide(
        color: selected ? darkGreen : Colors.grey.shade300,
      ),
      labelStyle: TextStyle(
        color: selected ? Colors.white : darkGreen,
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
      onSelected: (_) {
        setState(() {
          filterStatus = label;
        });
      },
    );
  }

  // ==========================================
  // PLACEHOLDER FOTO
  // ==========================================

  Widget placeholderFoto() {
    return Container(
      color: Colors.green.shade50,
      child: const Icon(
        Icons.eco,
        color: primaryColor,
        size: 35,
      ),
    );
  }

  // ==========================================
  // FOTO TRANSAKSI
  // ==========================================

  Widget fotoPanen(String? fotoPath) {
    if (fotoPath == null || fotoPath.isEmpty) {
      return placeholderFoto();
    }

    return FutureBuilder<String?>(
      future: getImageUrl(fotoPath),
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return Container(
            color: Colors.grey.shade100,
            child: const Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: primaryColor,
                ),
              ),
            ),
          );
        }

        if (snapshot.data == null) {
          return placeholderFoto();
        }

        return Image.network(
          snapshot.data!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => placeholderFoto(),
        );
      },
    );
  }

  // ==========================================
  // ITEM RIWAYAT
  // ==========================================

  Widget historyItem(Map<String, dynamic> item) {
    final jenisPanen =
        item['jenis_panen']?.toString() ?? 'Panen';

    final berat = item['estimasi_berat']?.toString() ?? '-';

    final status = item['status']?.toString();

    final fotoPath = item['foto_path']?.toString();

    final color = statusColor(status);

    return InkWell(
      onTap: () => openDetail(item),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 13),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.grey.shade200,
          ),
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
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 85,
                height: 85,
                child: fotoPanen(fotoPath),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    jenisPanen,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF263238),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.scale_outlined,
                        size: 15,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '$berat kg',
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 14,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        formatDate(item['created_at']),
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusLabel(status),
                      style: TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 5),
            Icon(
              Icons.chevron_right,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // EMPTY STATE
  // ==========================================

  Widget emptyState(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 45),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 65,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 13),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Riwayat Setoran',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: refreshHistory,
        color: primaryColor,
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: historyFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return ListView(
                children: [
                  SizedBox(height: 180),
                  Center(
                    child: CircularProgressIndicator(
                      color: primaryColor,
                    ),
                  ),
                ],
              );
            }

            if (snapshot.hasError) {
              return ListView(
                children: [
                  const SizedBox(height: 140),
                  const Icon(
                    Icons.error_outline,
                    size: 60,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 12),
                  const Center(
                    child: Text(
                      'Gagal memuat riwayat setoran.',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Center(
                    child: Text(
                      'Tarik layar ke bawah untuk mencoba lagi.',
                    ),
                  ),
                ],
              );
            }

            final history = snapshot.data ?? [];

            final selesai = history
                .where((item) => item['status'] == 'selesai')
                .toList();

            final totalBeratSelesai = selesai.fold<double>(
              0,
              (total, item) =>
                  total + getBerat(item['estimasi_berat']),
            );

            final filteredHistory = filterHistory(history);

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                summaryCard(
                  selesai.length,
                  totalBeratSelesai,
                ),

                const SizedBox(height: 24),

                const Text(
                  'Daftar Setoran',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF263238),
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  '${history.length} riwayat setoran ditemukan',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 13),

                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      filterChip('Semua'),
                      const SizedBox(width: 7),
                      filterChip('Berlangsung'),
                      const SizedBox(width: 7),
                      filterChip('Selesai'),
                      const SizedBox(width: 7),
                      filterChip('Ditolak'),
                    ],
                  ),
                ),

                const SizedBox(height: 15),

                if (filteredHistory.isEmpty)
                  emptyState(
                    history.isEmpty
                        ? 'Belum Ada Riwayat Setoran'
                        : 'Tidak ada transaksi pada kategori ini.',
                  )
                else
                  ...filteredHistory.map(historyItem),
              ],
            );
          },
        ),
      ),
    );
  }
}
