
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AnalisisLimbahScreen extends StatefulWidget {
  const AnalisisLimbahScreen({super.key});

  @override
  State<AnalisisLimbahScreen> createState() =>
      _AnalisisLimbahScreenState();
}

class _AnalisisLimbahScreenState
    extends State<AnalisisLimbahScreen> {
  XFile? selectedImage;
  Uint8List? selectedImageBytes;

  final ImagePicker picker = ImagePicker();

  bool isLoading = false;
  Map<String, dynamic>? hasilAnalisis;

  static const darkGreen = Color(0xFF003D2F);
  static const primaryGreen = Color(0xFF8BC63F);

  // PILIH GAMBAR DARI GALERI
  Future<void> pilihGambar() async {
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );

      if (image != null && mounted) {
        final bytes = await image.readAsBytes();

        setState(() {
          selectedImage = image;
          selectedImageBytes = bytes;
          hasilAnalisis = null;
        });
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memilih gambar: $error'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // HAPUS GAMBAR
  void hapusGambar() {
    setState(() {
      selectedImage = null;
      selectedImageBytes = null;
      hasilAnalisis = null;
    });
  }

  // MENGIRIM GAMBAR KE AI GEMINI
  Future<void> mulaiAnalisis() async {
    if (selectedImage == null || selectedImageBytes == null) {
      return;
    }

    setState(() {
      isLoading = true;
      hasilAnalisis = null;
    });

    try {
      // Mengubah gambar menjadi Base64
      final imageBase64 = base64Encode(selectedImageBytes!);

      // Menentukan format gambar
      final extension =
          selectedImage!.name.split('.').last.toLowerCase();

      String mimeType;

      switch (extension) {
        case 'jpg':
        case 'jpeg':
          mimeType = 'image/jpeg';
          break;
        case 'png':
          mimeType = 'image/png';
          break;
        case 'webp':
          mimeType = 'image/webp';
          break;
        default:
          throw Exception(
            'Format gambar tidak didukung. Gunakan JPG, PNG, atau WEBP.',
          );
      }

      // Memanggil Supabase Edge Function
      final response = await Supabase.instance.client.functions
          .invoke(
        'analisis-limbah',
        body: {
          'imageBase64': imageBase64,
          'mimeType': mimeType,
        },
      );

      final responseData = response.data;

      if (responseData is! Map) {
        throw Exception('Respons server tidak valid.');
      }

      final data = Map<String, dynamic>.from(responseData);

      if (data['success'] != true) {
        throw Exception(
          data['error'] ?? 'Analisis gagal dilakukan.',
        );
      }

      if (data['data'] is! Map) {
        throw Exception('Hasil analisis tidak valid.');
      }

      if (!mounted) return;

      setState(() {
        hasilAnalisis =
            Map<String, dynamic>.from(data['data']);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Analisis berhasil dilakukan!'),
          backgroundColor: darkGreen,
        ),
      );
    } on FunctionException catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menghubungi AI: ${error.details ?? error.reasonPhrase}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // TAMPILAN HASIL ANALISIS
  Widget hasilAnalisisWidget() {
    if (hasilAnalisis == null) {
      return const SizedBox.shrink();
    }

    final hasil = hasilAnalisis!;

    final recommendations =
        hasil['recommendations'] is List
            ? hasil['recommendations'] as List
            : [];

    final minValue =
        (hasil['estimated_value_min'] as num?)?.toDouble() ?? 0;

    final maxValue =
        (hasil['estimated_value_max'] as num?)?.toDouble() ?? 0;

    final confidence =
        (hasil['confidence'] as num?)?.toDouble() ?? 0;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 25, bottom: 20),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: primaryGreen.withOpacity(0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.auto_awesome,
                color: primaryGreen,
                size: 23,
              ),
              SizedBox(width: 8),
              Text(
                'Hasil Analisis AI',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: darkGreen,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Text(
            hasil['waste_name']?.toString() ??
                'Tidak teridentifikasi',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),

          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF5DF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              hasil['waste_category']?.toString() ?? '-',
              style: const TextStyle(
                color: darkGreen,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 15),

          Text(
            hasil['description']?.toString() ?? '-',
            style: const TextStyle(
              height: 1.5,
              color: Colors.black87,
              fontSize: 13,
            ),
          ),

          const Divider(height: 30),

          const Text(
            'Potensi Nilai Ekonomi',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Rp ${minValue.toStringAsFixed(0)} - '
            'Rp ${maxValue.toStringAsFixed(0)} / kg',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: primaryGreen,
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Rekomendasi Pengolahan',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),

          const SizedBox(height: 12),

          if (recommendations.isEmpty)
            const Text('Belum ada rekomendasi.')
          else
            ...recommendations.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: primaryGreen,
                      size: 19,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item.toString(),
                        style: const TextStyle(
                          height: 1.5,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const Divider(height: 25),

          Text(
            'Tingkat keyakinan AI: '
            '${(confidence * 100).toStringAsFixed(0)}%',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Estimasi nilai ekonomi hanya perkiraan, '
            'bukan harga pasar terverifikasi.',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF4),

      appBar: AppBar(
        title: const Text(
          'Analisis Limbah',
          style: TextStyle(
            color: darkGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFF7FAF4),
        elevation: 0,
        iconTheme: const IconThemeData(color: darkGreen),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Kenali Potensi Limbahmu!',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: darkGreen,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Unggah gambar hasil panen atau limbah '
              'pertanian untuk mengetahui potensi pemanfaatannya.',
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: Colors.grey.shade700,
              ),
            ),

            const SizedBox(height: 25),

            // AREA UPLOAD GAMBAR
            GestureDetector(
              onTap: isLoading ? null : pilihGambar,
              child: Container(
                width: double.infinity,
                height: 270,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: primaryGreen,
                    width: 1.5,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: selectedImage == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 75,
                            height: 75,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEAF5DF),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(
                              Icons.image_outlined,
                              color: darkGreen,
                              size: 38,
                            ),
                          ),

                          const SizedBox(height: 16),

                          const Text(
                            'Upload Gambar',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: darkGreen,
                            ),
                          ),

                          const SizedBox(height: 7),

                          Text(
                            'Pilih gambar dari galeri perangkatmu',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),

                          const SizedBox(height: 12),

                          const Text(
                            'JPG, PNG, WEBP',
                            style: TextStyle(
                              color: primaryGreen,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      )
                    : Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.memory(
                            selectedImageBytes!,
                            fit: BoxFit.cover,
                          ),

                          Positioned(
                            top: 10,
                            right: 10,
                            child: IconButton(
                              onPressed: isLoading
                                  ? null
                                  : hapusGambar,
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.white,
                              ),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                            ),
                          ),

                          Positioned(
                            bottom: 12,
                            left: 12,
                            child: Container(
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Gambar dipilih',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 18),

            // TOMBOL GALERI
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: isLoading ? null : pilihGambar,
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Pilih dari Galeri'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: darkGreen,
                  side: const BorderSide(color: primaryGreen),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 22),

            // INFORMASI
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF5DF),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lightbulb_outline,
                    color: darkGreen,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Gunakan gambar yang jelas dan '
                      'objek terlihat utuh agar identifikasi '
                      'lebih akurat.',
                      style: TextStyle(
                        color: darkGreen,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // TOMBOL ANALISIS
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: selectedImage == null || isLoading
                    ? null
                    : mulaiAnalisis,
                style: ElevatedButton.styleFrom(
                  backgroundColor: darkGreen,
                  disabledBackgroundColor: Colors.grey.shade300,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: isLoading
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          ),
                          SizedBox(width: 12),
                          Text('AI sedang menganalisis...'),
                        ],
                      )
                    : const Text(
                        'Mulai Analisis',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
              ),
            ),

            // HASIL ANALISIS
            hasilAnalisisWidget(),
          ],
        ),
      ),
    );
  }
}
