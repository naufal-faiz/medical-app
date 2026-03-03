class Pasien {
  int? id;
  String? no_rm;
  String nama;
  String nik;
  String no_hp;
  String tanggal_lahir;
  String jenis_kelamin;
  String alamat;
  String password;

  Pasien({
    this.id,
    this.no_rm,
    required this.nama,
    required this.nik,
    required this.no_hp,
    required this.tanggal_lahir,
    required this.jenis_kelamin,
    required this.alamat,
    required this.password,
  });

  factory Pasien.fromJson(Map<String, dynamic> json) => Pasien(
    id: json["id"],
    no_rm: json["no_rm"],
    nama: json["nama"] ?? "",
    nik: json["nik"] ?? "",
    no_hp: json["no_hp"] ?? "",
    tanggal_lahir: json["tanggal_lahir"] ?? "",
    jenis_kelamin: json["jenis_kelamin"] ?? "",
    alamat: json["alamat"] ?? "",
    password: json["password"] ?? "",
  );

  Map<String, dynamic> toJson() => {
    "no_rm": no_rm,
    "nama": nama,
    "nik": nik,
    "no_hp": no_hp,
    "tanggal_lahir": tanggal_lahir,
    "jenis_kelamin": jenis_kelamin,
    "alamat": alamat,
    "password": password,
  };
}

enum Gender { pria, wanita }
