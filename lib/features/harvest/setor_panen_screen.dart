
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SetorPanenScreen extends StatefulWidget {
  const SetorPanenScreen({super.key});

  @override
  State<SetorPanenScreen> createState() => _SetorPanenScreenState();
}

class _SetorPanenScreenState extends State<SetorPanenScreen> {
  final supabase = Supabase.instance.client;
  
    // DATA PENYETOR OTOMATIS DARI AKUN LOGIN
  User? get user => supabase.auth.currentUser;

  String get emailPenyetor => user?.email ?? '-';

  String get nomorHpPenyetor => user?.phone ?? '-';

  String get namaPenyetor =>
      user?.userMetadata?['full_name'] ?? user?.email ?? 'Pengguna';

  final picker = ImagePicker();

  final beratController = TextEditingController();
  final keteranganController = TextEditingController();

  final namaController = TextEditingController();
  final hpController = TextEditingController();
  final alamatController = TextEditingController();

  final List<String> jenisPanenList = [
    // Sayuran
    'Tomat',
    'Terong',
    'Timun',
    'Wortel',
    'Kentang',
    'Kol',
    'Sawi',
    'Bayam',
    'Kangkung',
    'Buncis',
    'Kacang Panjang',
    'Labu Siam',
    'Labu Kuning',
    'Brokoli',
    'Kembang Kol',
    'Selada',
    'Pakcoy',
    'Pare',
    'Oyong',
    'Lobak',
    'Seledri',
    'Daun Bawang',
    'Jagung Manis',

    // Cabai dan bumbu
    'Cabai Merah',
    'Cabai Rawit',
    'Cabai Hijau',
    'Bawang Merah',
    'Bawang Putih',

    // Palawija dan tanaman pangan
    'Jagung',
    'Kedelai',
    'Kacang Tanah',
    'Kacang Hijau',
    'Padi',

    // Umbi-umbian
    'Singkong',
    'Ubi Jalar',
    'Talas',

    // Lainnya
    'Lainnya',
  ];

  String? selectedJenisPanen;
  String? selectedOwnerId;
  String selectedOwnerName = 'Saya sendiri';

  List<Map<String, dynamic>> daftarPemilik = [];

  Uint8List? imageBytes;
  String? imageName;

  bool isLoading = false;
  bool isLoadingOwners = true;

  static const Color primaryGreen = Color(0xFF8BC63F);
  static const Color darkGreen = Color(0xFF003D2F);

  @override
  void initState() {
    super.initState();
    loadPemilik();
  }

  @override
  void dispose() {
    beratController.dispose();
    keteranganController.dispose();
    namaController.dispose();
    hpController.dispose();
    alamatController.dispose();
    super.dispose();
  }

  Future<void> loadPemilik() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final result = await supabase
          .from('panen_pemilik')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      if (!mounted) return;

      setState(() {
        daftarPemilik = List<Map<String, dynamic>>.from(result);
      });
    } catch (e) {
      if (mounted) {
        showMessage('Gagal mengambil daftar pemilik: $e');
      }
    } finally {
      if (mounted) {
        setState(() => isLoadingOwners = false);
      }
    }
  }

  Future<void> pilihFoto() async {
    try {
      final file = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (file == null) return;

      final bytes = await file.readAsBytes();

      if (!mounted) return;

      setState(() {
        imageBytes = bytes;
        imageName = file.name;
      });
    } catch (e) {
      showMessage('Gagal memilih foto: $e');
    }
  }

  Future<void> tambahPemilik() async {
    namaController.clear();
    hpController.clear();
    alamatController.clear();

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Tambah Pemilik Panen'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: namaController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Pemilik',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        value == null || value.trim().isEmpty
                            ? 'Nama wajib diisi'
                            : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: hpController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Nomor HP',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: alamatController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Alamat',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: darkGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                try {
                  final user = supabase.auth.currentUser;
                  if (user == null) {
                    showMessage('Silakan login terlebih dahulu');
                    return;
                  }

                  final result = await supabase
                      .from('panen_pemilik')
                      .insert({
                        'user_id': user.id,
                        'nama': namaController.text.trim(),
                        'nomor_hp': hpController.text.trim(),
                        'alamat': alamatController.text.trim(),
                      })
                      .select()
                      .single();

                  if (!mounted) return;

                  setState(() {
                    daftarPemilik.insert(0, result);
                    selectedOwnerId = result['id'].toString();
                    selectedOwnerName = result['nama'].toString();
                  });

                  Navigator.pop(dialogContext);
                  showMessage('Pemilik berhasil ditambahkan');
                } catch (e) {
                  showMessage('Gagal menambahkan pemilik: $e');
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  String getNamaAkun() {
    final user = supabase.auth.currentUser;
    final metadata = user?.userMetadata;

    return metadata?['full_name']?.toString() ??
        user?.email ??
        'Pengguna';
  }

  Future<void> simpanSetoran() async {
    if (isLoading) return;

    final berat = double.tryParse(beratController.text.trim());

    if (selectedJenisPanen == null) {
      showMessage('Pilih jenis panen terlebih dahulu');
      return;
    }

    if (berat == null || berat <= 0) {
      showMessage('Masukkan estimasi berat yang valid');
      return;
    }

    if (imageBytes == null) {
      showMessage('Silakan unggah foto hasil panen');
      return;
    }

    final user = supabase.auth.currentUser;

    if (user == null) {
      showMessage('Silakan login terlebih dahulu');
      return;
    }

    setState(() => isLoading = true);

    String? uploadedPath;

    try {
      final extension = imageName?.split('.').last.toLowerCase() ?? 'jpg';

      final allowedExtensions = ['jpg', 'jpeg', 'png', 'webp'];

      if (!allowedExtensions.contains(extension)) {
        throw Exception('Format foto harus JPG, JPEG, PNG, atau WEBP');
      }

      final mimeType = switch (extension) {
        'png' => 'image/png',
        'webp' => 'image/webp',
        _ => 'image/jpeg',
      };

      final path =
          '${user.id}/${DateTime.now().microsecondsSinceEpoch}.$extension';

      await supabase.storage.from('panen-images').uploadBinary(
            path,
            imageBytes!,
            fileOptions: FileOptions(
              contentType: mimeType,
              upsert: false,
            ),
          );

      uploadedPath = path;

      await supabase.from('setor_panen').insert({
        'user_id': user.id,
        'pemilik_id': selectedOwnerId,
        'nama_pemilik': selectedOwnerName == 'Saya sendiri'
            ? getNamaAkun()
            : selectedOwnerName,
        'jenis_panen': selectedJenisPanen,
        'estimasi_berat': berat,
        'keterangan': keteranganController.text.trim().isEmpty
            ? null
            : keteranganController.text.trim(),
        'foto_path': path,
      });

      if (!mounted) return;

      showMessage('Setoran panen berhasil dikirim!');

      setState(() {
        selectedJenisPanen = null;
        selectedOwnerId = null;
        selectedOwnerName = 'Saya sendiri';
        beratController.clear();
        keteranganController.clear();
        imageBytes = null;
        imageName = null;
      });
    } catch (e) {
      if (uploadedPath != null) {
        try {
          await supabase.storage
              .from('panen-images')
              .remove([uploadedPath]);
        } catch (_) {}
      }

      showMessage('Gagal menyimpan setoran: $e');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  InputDecoration inputDecoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: primaryGreen,
          width: 2,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9F1),
      appBar: AppBar(
        title: const Text(
          'Setor Panen',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: darkGreen,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Form Setor Hasil Panen',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: darkGreen,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Lengkapi data hasil panen yang ingin kamu setorkan.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),

            // DATA PENYETOR
            const Text(
              'Data Penyetor',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.person, color: primaryGreen),
                  const SizedBox(width: 10),
                  Expanded(child: Text(getNamaAkun())),
                  const Icon(Icons.verified_user, color: primaryGreen),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // PEMILIK PANEN
            const Text(
              'Pemilik Hasil Panen',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: selectedOwnerId ?? 'self',
              decoration: inputDecoration('Pilih Pemilik'),
              items: [
                const DropdownMenuItem(
                  value: 'self',
                  child: Text('Saya sendiri'),
                ),
                ...daftarPemilik.map((pemilik) {
                  return DropdownMenuItem<String>(
                    value: pemilik['id'].toString(),
                    child: Text(pemilik['nama'].toString()),
                  );
                }),
              ],
              onChanged: isLoadingOwners
                  ? null
                  : (value) {
                      setState(() {
                        selectedOwnerId = value == 'self' ? null : value;
                        if (value == 'self') {
                          selectedOwnerName = 'Saya sendiri';
                        } else {
                          final owner = daftarPemilik.firstWhere(
                            (item) => item['id'].toString() == value,
                          );
                          selectedOwnerName = owner['nama'].toString();
                        }
                      });
                    },
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: isLoading ? null : tambahPemilik,
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Tambah Pemilik Baru'),
              style: OutlinedButton.styleFrom(
                foregroundColor: darkGreen,
              ),
            ),

            const SizedBox(height: 22),

            // JENIS PANEN DROPDOWN
            const Text(
              'Jenis Hasil Panen',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: selectedJenisPanen,
              decoration: inputDecoration(
                'Jenis Panen',
                hint: 'Pilih jenis hasil panen',
              ),
              isExpanded: true,
              items: jenisPanenList.map((jenis) {
                return DropdownMenuItem<String>(
                  value: jenis,
                  child: Text(jenis),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedJenisPanen = value;
                });
              },
            ),

            const SizedBox(height: 22),

            // BERAT
            const Text(
              'Estimasi Berat',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: beratController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: inputDecoration(
                'Estimasi Berat (kg)',
                hint: 'Contoh: 10',
              ),
            ),

            const SizedBox(height: 22),

            // KETERANGAN
            const Text(
              'Keterangan',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: keteranganController,
              maxLines: 3,
              decoration: inputDecoration(
                'Keterangan tambahan',
                hint: 'Contoh: Hasil panen baru dipetik',
              ),
            ),

            const SizedBox(height: 22),

            // FOTO
            const Text(
              'Foto Hasil Panen',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: isLoading ? null : pilihFoto,
              child: Container(
                width: double.infinity,
                height: 190,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: primaryGreen,
                    width: 1.5,
                  ),
                ),
                child: imageBytes != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.memory(
                          imageBytes!,
                          width: double.infinity,
                          height: 190,
                          fit: BoxFit.cover,
                        ),
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_photo_alternate_outlined,
                            size: 48,
                            color: primaryGreen,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Pilih Foto dari Galeri',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: darkGreen,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'JPG, PNG, atau WEBP',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 28),

            // TOMBOL SIMPAN
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: isLoading ? null : simpanSetoran,
                style: ElevatedButton.styleFrom(
                  backgroundColor: darkGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Kirim Setoran Panen',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
