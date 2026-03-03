class JadwalDokter {
  int? id;
  int dokter_id;
  String hari;
  String jam_mulai;
  String jam_selesai;
  String? nama_dokter;
  String? nama_poli;
  String? status_saat_ini;

  JadwalDokter({
    this.id,
    required this.dokter_id,
    required this.hari,
    required this.jam_mulai,
    required this.jam_selesai,
    this.nama_dokter,
    this.nama_poli,
    this.status_saat_ini,
  });

  factory JadwalDokter.fromJson(Map<String, dynamic> json) => JadwalDokter(
    id: json["id"],
    dokter_id: json["dokter_id"] ?? 0,
    hari: json["hari"] ?? '',
    jam_mulai: json["jam_mulai"] ?? '',
    jam_selesai: json["jam_selesai"] ?? '',
    nama_dokter: json["nama_dokter"] ?? '',
    nama_poli: json["nama_poli"] ?? '',
    status_saat_ini: json["status_saat_ini"] ?? '',
  );

  Map<String, dynamic> toJson() => {
    "hari": hari,
    "dokter_id": dokter_id,
    "jam_mulai": jam_mulai,
    "jam_selesai": jam_selesai,
    "name_dokter": nama_dokter,
    "nama_poli": nama_poli,
    "status_saat_ini": status_saat_ini,
  };
}
