class PenyetoranModel {
  final String idPenyetoran;
  final String idUser;
  final String idPanen;
  final double jumlah;
  final String satuan;
  final String? foto;
  final String status;
  final DateTime tanggal;

  PenyetoranModel({
    required this.idPenyetoran,
    required this.idUser,
    required this.idPanen,
    required this.jumlah,
    required this.satuan,
    this.foto,
    required this.status,
    required this.tanggal,
  });

  factory PenyetoranModel.fromJson(Map<String, dynamic> json) {
    return PenyetoranModel(
      idPenyetoran: json['id_penyetoran'].toString(),
      idUser: json['id_user'] ?? '',
      idPanen: json['id_panen'] ?? '',
      jumlah: (json['jumlah'] as num?)?.toDouble() ?? 0,
      satuan: json['satuan'] ?? 'kg',
      foto: json['foto'],
      status: json['status'] ?? 'Menunggu',
      tanggal: DateTime.parse(json['tanggal']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_penyetoran': idPenyetoran,
      'id_user': idUser,
      'id_panen': idPanen,
      'jumlah': jumlah,
      'satuan': satuan,
      'foto': foto,
      'status': status,
      'tanggal': tanggal.toIso8601String(),
    };
  }
}