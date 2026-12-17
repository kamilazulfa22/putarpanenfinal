class DetailPengolahanModel {
  final String idDetail;
  final String idPengolahan;
  final String idPanen;
  final double jumlahDigunakan;

  DetailPengolahanModel({
    required this.idDetail,
    required this.idPengolahan,
    required this.idPanen,
    required this.jumlahDigunakan,
  });

  factory DetailPengolahanModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return DetailPengolahanModel(
      idDetail: json['id_detail'].toString(),
      idPengolahan: json['id_pengolahan'] ?? '',
      idPanen: json['id_panen'] ?? '',
      jumlahDigunakan:
          (json['jumlah_digunakan'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_detail': idDetail,
      'id_pengolahan': idPengolahan,
      'id_panen': idPanen,
      'jumlah_digunakan': jumlahDigunakan,
    };
  }
}