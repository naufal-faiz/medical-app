import 'package:design_poli/models/kunjungan.dart';
import 'package:design_poli/models/pasien.dart';
import 'package:design_poli/models/rekam_medis.dart';
import 'package:design_poli/pages/home_page.dart';
import 'package:design_poli/services/kunjungan_service.dart';
import 'package:design_poli/services/rekam_medis_service.dart';
import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

class RekamMedisForm extends StatefulWidget {
  final Pasien pasien;
  final Kunjungan kunjungan;
  const RekamMedisForm({
    super.key,
    required this.pasien,
    required this.kunjungan,
  });

  @override
  State<RekamMedisForm> createState() => _RekamMedisFormState();
}

class _RekamMedisFormState extends State<RekamMedisForm> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _keluhanController = TextEditingController();
  final TextEditingController _diagnosaController = TextEditingController();
  final TextEditingController _tindakanController = TextEditingController();
  final TextEditingController _resepController = TextEditingController();
  final TextEditingController _tanggalController = TextEditingController();

  @override
  void dispose() {
    _keluhanController.dispose();
    _diagnosaController.dispose();
    _tindakanController.dispose();
    _resepController.dispose();
    _tanggalController.dispose();
    super.dispose();
  }

  void createRekamMedis() async {
    if (_formKey.currentState!.validate()) {
      final newRM = RekamMedis(
        kunjunganId: widget.kunjungan.id!,
        keluhan: _keluhanController.text,
        diagnosa: _diagnosaController.text,
        tindakan: _tindakanController.text,
        resep: _resepController.text,
        tanggal: _tanggalController.text,
      );

      await RekamMedisService().simpan(newRM).then((value) async {
        await KunjunganService()
            .selesai(widget.kunjungan, widget.kunjungan.id.toString())
            .then((value) {
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => HomePage(initialIndex: 0),
                ),
                (route) => false,
              );
            });
      });
    }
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
          Text(
            "Diagnosa Pasien",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue[300],
            ),
          ),
          const SizedBox(height: 10),
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _keluhanController,
                  decoration: InputDecoration(
                    labelText: "Keluhan",
                    icon: Icon(Ionicons.chatbubble_outline),
                    iconColor: Colors.blue[300],
                  ),
                  validator: (value) => value!.isEmpty ? 'Harus diisi' : null,
                ),
                TextFormField(
                  controller: _diagnosaController,
                  decoration: InputDecoration(
                    labelText: "Diagnosa",
                    icon: Icon(Ionicons.medkit_outline),
                    iconColor: Colors.blue[300],
                  ),
                  validator: (value) => value!.isEmpty ? 'Harus diisi' : null,
                ),
                TextFormField(
                  controller: _tindakanController,
                  decoration: InputDecoration(
                    labelText: "Tindakan",
                    icon: Icon(Ionicons.git_network_outline),
                    iconColor: Colors.blue[300],
                  ),
                  validator: (value) => value!.isEmpty ? 'Harus diisi' : null,
                ),
                TextFormField(
                  controller: _resepController,
                  decoration: InputDecoration(
                    labelText: "Resep",
                    icon: Icon(Ionicons.bandage_outline),
                    iconColor: Colors.blue[300],
                  ),
                  validator: (value) => value!.isEmpty ? 'Harus diisi' : null,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: const Text("Selesai Diagnosa"),
                          content: const Text(
                            "Hasil diagnosa tidak dapat di perbarui!",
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
                              onPressed: createRekamMedis,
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}
