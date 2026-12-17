class PanenSisaModel {
  final String idPanen;
  final String namaPanen;
  final String kategori;
  final double stokTersedia;
  final String satuan;
  final String? foto;
  final String? deskripsi;

  PanenSisaModel({
    required this.idPanen,
    required this.namaPanen,
    required this.kategori,
    required this.stokTersedia,
    required this.satuan,
    this.foto,
    this.deskripsi,
  });

  factory PanenSisaModel.fromJson(Map<String, dynamic> json) {
    return PanenSisaModel(
      idPanen: json['id_panen'].toString(),
      namaPanen: json['nama_panen'] ?? '',
      kategori: json['kategori'] ?? '',
      stokTersedia:
          (json['stok_tersedia'] as num?)?.toDouble() ?? 0,
      satuan: json['satuan'] ?? 'kg',
      foto: json['foto'],
      deskripsi: json['deskripsi'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_panen': idPanen,
      'nama_panen': namaPanen,
      'kategori': kategori,
      'stok_tersedia': stokTersedia,
      'satuan': satuan,
      'foto': foto,
      'deskripsi': deskripsi,
    };
  }
}