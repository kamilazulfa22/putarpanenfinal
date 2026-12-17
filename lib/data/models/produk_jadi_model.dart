class ProdukJadiModel {
  final String idProduk;
  final String namaProduk;
  final double stokTersedia;
  final double hargaJual;
  final String satuan;
  final String? foto;

  ProdukJadiModel({
    required this.idProduk,
    required this.namaProduk,
    required this.stokTersedia,
    required this.hargaJual,
    required this.satuan,
    this.foto,
  });

  factory ProdukJadiModel.fromJson(Map<String, dynamic> json) {
    return ProdukJadiModel(
      idProduk: json['id_produk'].toString(),
      namaProduk: json['nama_produk'] ?? '',
      stokTersedia:
          (json['stok_tersedia'] as num?)?.toDouble() ?? 0,
      hargaJual:
          (json['harga_jual'] as num?)?.toDouble() ?? 0,
      satuan: json['satuan'] ?? 'pcs',
      foto: json['foto'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_produk': idProduk,
      'nama_produk': namaProduk,
      'stok_tersedia': stokTersedia,
      'harga_jual': hargaJual,
      'satuan': satuan,
      'foto': foto,
    };
  }
}