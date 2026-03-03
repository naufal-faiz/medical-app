class RekamMedis {
  int? id;
  int kunjunganId;
  String keluhan;
  String diagnosa;
  String tindakan;
  String resep;
  String tanggal;

  RekamMedis({
    this.id,
    required this.kunjunganId,
    required this.keluhan,
    required this.diagnosa,
    required this.tindakan,
    required this.resep,
    required this.tanggal,
  });

  factory RekamMedis.fromJson(Map<String, dynamic> json) {
    return RekamMedis(
      id: json['id'],
      kunjunganId: json['kunjungan_id'] ?? 0,
      keluhan: json['keluhan'] ?? '',
      diagnosa: json['diagnosa'] ?? '',
      tindakan: json['tindakan'] ?? '',
      resep: json['resep'] ?? '',
      tanggal: json['tanggal'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'kunjungan_id': kunjunganId,
      'keluhan': keluhan,
      'diagnosa': diagnosa,
      'tindakan': tindakan,
      'resep': resep,
      'tanggal': tanggal,
    };
  }
}
