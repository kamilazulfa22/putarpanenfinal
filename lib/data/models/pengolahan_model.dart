class PengolahanModel {
  final String idPengolahan;
  final String idUser;
  final String namaPengolahan;
  final String idProduk;
  final double jumlahHasil;
  final String satuan;
  final String status;
  final DateTime tanggal;

  PengolahanModel({
    required this.idPengolahan,
    required this.idUser,
    required this.namaPengolahan,
    required this.idProduk,
    required this.jumlahHasil,
    required this.satuan,
    required this.status,
    required this.tanggal,
  });

  factory PengolahanModel.fromJson(Map<String, dynamic> json) {
    return PengolahanModel(
      idPengolahan: json['id_pengolahan'].toString(),
      idUser: json['id_user'] ?? '',
      namaPengolahan: json['nama_pengolahan'] ?? '',
      idProduk: json['id_produk'] ?? '',
      jumlahHasil:
          (json['jumlah_hasil'] as num?)?.toDouble() ?? 0,
      satuan: json['satuan'] ?? 'kg',
      status: json['status'] ?? 'Selesai',
      tanggal: DateTime.parse(json['tanggal']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_pengolahan': idPengolahan,
      'id_user': idUser,
      'nama_pengolahan': namaPengolahan,
      'id_produk': idProduk,
      'jumlah_hasil': jumlahHasil,
      'satuan': satuan,
      'status': status,
      'tanggal': tanggal.toIso8601String(),
    };
  }
}