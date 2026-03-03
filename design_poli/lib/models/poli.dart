class Poli {
  int? id;
  String nama_poli;
  String status;

  Poli({
    this.id,
    required this.nama_poli,
    required this.status,
  });

  factory Poli.fromJson(Map<String, dynamic> json) => Poli(
    id: json["id"],
    nama_poli: json["nama_poli"] ?? "",
    status: json["status"] ?? "",
  );

  Map<String, dynamic> toJson() => {
    "nama_poli": nama_poli,
    "status": status,
  };
}

enum Status { aktif, nonAktif }