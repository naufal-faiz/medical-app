class Dokter {
  int? id;
  String nama;
  String sip;
  String no_hp;
  String tanggal_lahir;
  String jenis_kelamin;
  int poli_id;
  String password;
  String status;

  Dokter({
    this.id,
    required this.nama,
    required this.sip,
    required this.no_hp,
    required this.tanggal_lahir,
    required this.jenis_kelamin,
    required this.poli_id,
    required this.password,
    required this.status,
  });

  factory Dokter.fromJson(Map<String, dynamic> json) {
    return Dokter(
      id: json['id'],
      nama: json['nama'] ?? "",
      sip: json['sip'] ?? "",
      no_hp: json['no_hp'] ?? "",
      tanggal_lahir: json['tanggal_lahir'] ?? "",
      jenis_kelamin: json['jenis_kelamin'] ?? "",
      poli_id: json['poli_id'] ?? 0,
      password: json['password'] ?? "",
      status: json['status'] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama': nama,
      'sip': sip,
      'no_hp': no_hp,
      'tanggal_lahir': tanggal_lahir,
      'jenis_kelamin': jenis_kelamin,
      'poli_id': poli_id,
      'password': password,
      'status': status,
    };
  }
}
