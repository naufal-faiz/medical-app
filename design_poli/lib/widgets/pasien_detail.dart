import 'package:design_poli/models/kunjungan.dart';
import 'package:design_poli/models/pasien.dart';
import 'package:design_poli/pages/item_page.dart';
import 'package:design_poli/services/kunjungan_service.dart';
import 'package:design_poli/utils/build_section.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ionicons/ionicons.dart';

class PasienDetail extends StatefulWidget {
  final Pasien pasien;
  final Kunjungan kunjungan;
  const PasienDetail({
    super.key,
    required this.pasien,
    required this.kunjungan,
  });

  @override
  State<PasienDetail> createState() => _PasienDetailState();
}

class _PasienDetailState extends State<PasienDetail> {
  void periksa() async {
    await KunjunganService()
        .periksa(widget.kunjungan, widget.kunjungan.id.toString())
        .then((value) {
          Navigator.pop(context);
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => ItemPage(
                title: "Pemeriksaan",
                pasien: widget.pasien,
                kunjungan: widget.kunjungan,
              ),
            ),
            (route) => false,
          );
        });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DetailCard(
            icon: Ionicons.clipboard_outline,
            label: "Nomor Rekam Medis",
            value: widget.pasien.no_rm ?? "",
          ),
          DetailCard(
            icon: Ionicons.person_outline,
            label: "Nama",
            value: widget.pasien.nama,
          ),
          DetailCard(
            icon: Ionicons.card_outline,
            label: "Nomor Induk Kependudukan",
            value: widget.pasien.nik,
          ),
          DetailCard(
            icon: Ionicons.calendar_outline,
            label: "Tanggal Lahir",
            value: DateFormat(
              'dd-MM-yyyy',
            ).format(DateTime.parse(widget.pasien.tanggal_lahir)),
          ),
          DetailCard(
            icon: widget.pasien.jenis_kelamin == "L"
                ? Ionicons.male_outline
                : Ionicons.female_outline,
            label: "Jenis Kelamin",
            value: widget.pasien.jenis_kelamin == "L"
                ? "Laki-laki"
                : "Perempuan",
          ),
          DetailCard(
            icon: Ionicons.call_outline,
            label: "Telepon",
            value: widget.pasien.no_hp,
          ),
          DetailCard(
            icon: Ionicons.home_outline,
            label: "Alamat",
            value: widget.pasien.alamat,
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Row(
              children: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ItemPage(
                          title: "Riwayat Rekam Medis",
                          pasien: widget.pasien,
                          kunjungan: widget.kunjungan,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[300],
                    padding: const EdgeInsets.all(12),
                    minimumSize: Size.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Icon(Ionicons.clipboard_outline, size: 20),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) {
                          return AlertDialog(
                            title: const Text("Lakukan Pemeriksaan"),
                            content: const Text(
                              "Jika melakukan pemeriksaan maka anda tidak bisa ke halaman lain selama pemeriksaan berlanjut",
                            ),
                            titleTextStyle: TextStyle(
                              color: Theme.of(context).primaryColor,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                            contentTextStyle: TextStyle(
                              color: Theme.of(context).primaryColor,
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green[300],
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  minimumSize: Size.zero,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: Text("Kembali"),
                              ),
                              TextButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue[300],
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  minimumSize: Size.zero,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: periksa,
                                child: Text(
                                  "Periksa",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      backgroundColor: Colors.blue[300],
                    ),
                    child: Text(
                      "Periksa",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
