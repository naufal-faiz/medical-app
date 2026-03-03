import 'package:design_poli/models/dokter.dart';
import 'package:design_poli/models/jadwal_dokter.dart';
import 'package:design_poli/models/poli.dart';
import 'package:design_poli/services/dokter_service.dart';
import 'package:design_poli/services/jadwal_dokter_service.dart';
import 'package:design_poli/services/poli_service.dart';
import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

class JadwalForm extends StatefulWidget {
  const JadwalForm({super.key});

  @override
  State<JadwalForm> createState() => _JadwalFormState();
}

class _JadwalFormState extends State<JadwalForm> {
  final _formKey = GlobalKey<FormState>();
  List<Dokter> _dokterList = [];
  List<Poli> _poliList = [];
  int? _selectedDokterId;
  String? _selectedHari;
  final TextEditingController _jamMulaiController = TextEditingController();
  final TextEditingController _jamSelesaiController = TextEditingController();

  final List<String> _hariList = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
  ];

  @override
  void initState() {
    super.initState();
    _getDokterList();
  }

  Future<void> _getDokterList() async {
    List<Dokter> data = await DokterService().listData();
    List<Poli> poli = await PoliService().listData();
    setState(() {
      _dokterList = data;
      _poliList = poli;
    });
  }

  @override
  void dispose() {
    _jamMulaiController.dispose();
    _jamSelesaiController.dispose();
    super.dispose();
  }

  Future<void> _selectTime(TextEditingController controller) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (BuildContext context, Widget? child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );
    if (picked != null) {
      final String formattedTime =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      controller.text = formattedTime;
    }
  }

  Future<void> createJadwal() async {
    if (_formKey.currentState!.validate()) {
      JadwalDokter jadwal = JadwalDokter(
        dokter_id: _selectedDokterId!,
        hari: _selectedHari!,
        jam_mulai: _jamMulaiController.text,
        jam_selesai: _jamSelesaiController.text,
      );

      try {
        await JadwalDokterService().simpan(jadwal).then((value) {
          Navigator.pop(context);
          Navigator.pop(context, true);
        });
      } on Exception {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Dokter sudah memiliki jadwal pada jam tersebut'),
          ),
        );
      }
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
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Pilih Dokter",
              style: TextStyle(
                color: Theme.of(context).primaryColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              isExpanded: true,
              decoration: InputDecoration(
                labelText: "Dokter",
                icon: Icon(
                  Ionicons.person_outline,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              initialValue: _selectedDokterId,
              items: _dokterList.map((Dokter dokter) {
                String namaPoli = '';
                try {
                  namaPoli = _poliList
                      .firstWhere((p) => p.id == dokter.poli_id)
                      .nama_poli;
                } catch (e) {
                  throw Exception(e);
                }
                return DropdownMenuItem<int>(
                  value: dokter.id,
                  child: Text(
                    "${dokter.nama} ($namaPoli)",
                    style: TextStyle(color: Theme.of(context).primaryColor),
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedDokterId = value;
                });
              },
              validator: (value) {
                if (value == null) {
                  return "Dokter harus dipilih";
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Text(
              "Hari Kerja",
              style: TextStyle(
                color: Theme.of(context).primaryColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: "Hari",
                icon: Icon(Icons.today, color: Theme.of(context).primaryColor),
              ),
              initialValue: _selectedHari,
              items: _hariList.map((String hari) {
                return DropdownMenuItem<String>(
                  value: hari,
                  child: Text(
                    hari,
                    style: TextStyle(color: Theme.of(context).primaryColor),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedHari = value;
                });
              },
              validator: (value) {
                if (value == null) {
                  return "Hari harus dipilih";
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Text(
              "Jam Kerja",
              style: TextStyle(
                color: Theme.of(context).primaryColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _jamMulaiController,
              decoration: InputDecoration(
                labelText: "Jam Mulai",
                icon: Icon(
                  Ionicons.stopwatch_outline,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              readOnly: true,
              onTap: () => _selectTime(_jamMulaiController),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Jam Mulai tidak boleh kosong";
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _jamSelesaiController,
              decoration: InputDecoration(
                labelText: "Jam Selesai",
                icon: Icon(
                  Ionicons.alarm_outline,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              readOnly: true,
              onTap: () => _selectTime(_jamSelesaiController),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Jam Selesai tidak boleh kosong";
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        title: const Text("Tambah Jadwal"),
                        content: const Text("Yakin dengan penambahan jadwal?"),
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
                            child: Text(
                              "Kembali",
                            ),
                          ),
                          TextButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).primaryColor,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              minimumSize: Size.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: createJadwal,
                            child: Text(
                              "Tambah",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text("Simpan"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
