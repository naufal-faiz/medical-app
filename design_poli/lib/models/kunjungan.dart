class Kunjungan {
  int? id;
  String? namaPasien;
  String? namaDokter;
  String? namaPoli;
  int pasienId;
  int dokterId;
  int poliId;
  String tanggal;
  String jam;
  String nomor_antrian;
  String status;

  Kunjungan({
    this.id,
    this.namaPasien,
    this.namaDokter,
    this.namaPoli,
    required this.pasienId,
    required this.dokterId,
    required this.poliId,
    required this.tanggal,
    required this.jam,
    required this.nomor_antrian,
    required this.status,
  });

  factory Kunjungan.fromJson(Map<String, dynamic> json) {
    return Kunjungan(
      id: json['id'],
      namaPasien: json['nama_pasien'],
      namaDokter: json['nama_dokter'],
      namaPoli: json['nama_poli'],
      pasienId: json['pasien_id'] ?? 0,
      dokterId: json['dokter_id'] ?? 0,
      poliId: json['poli_id'] ?? 0,
      tanggal: json['tanggal'] ?? '',
      jam: json['jam'] ?? '',
      nomor_antrian: json['nomor_antrian']?.toString() ?? '',
      status: json['status'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama_pasien': namaPasien,
      'nama_dokter': namaDokter,
      'nama_poli': namaPoli,
      'pasien_id': pasienId,
      'dokter_id': dokterId,
      'poli_id': poliId,
      'tanggal': tanggal,
      'jam': jam,
      'nomor_antrian': nomor_antrian,
      'status': status,
    };
  }
}
