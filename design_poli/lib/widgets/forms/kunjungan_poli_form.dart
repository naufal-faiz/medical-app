import 'package:design_poli/helpers/user_info.dart';
import 'package:design_poli/models/dokter.dart';
import 'package:design_poli/models/kunjungan.dart';
import 'package:design_poli/models/pasien.dart';
import 'package:design_poli/models/poli.dart';
import 'package:design_poli/pages/home_page.dart';
import 'package:design_poli/services/dokter_service.dart';
import 'package:design_poli/services/kunjungan_service.dart';
import 'package:design_poli/services/pasien_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ionicons/ionicons.dart';

class KunjunganPoliForm extends StatefulWidget {
  final Poli poli;
  const KunjunganPoliForm({super.key, required this.poli});

  @override
  State<KunjunganPoliForm> createState() => _KunjunganPoliFormState();
}

class _KunjunganPoliFormState extends State<KunjunganPoliForm> {
  final _formKey = GlobalKey<FormState>();

  final _tanggalController = TextEditingController();
  final _jamController = TextEditingController();

  List<Pasien> _pasienList = [];
  List<Dokter> _dokterList = [];

  String? _role;
  String? _currentUserName;
  int? _pasienId;
  int? _poliId;
  int? _dokterId;

  bool _loadingDokter = false;

  @override
  void initState() {
    super.initState();

    _tanggalController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _jamController.text = DateFormat('HH:mm').format(DateTime.now());

    _poliId = widget.poli.id;
    _loadMasterData();
  }

  Future<void> _loadMasterData() async {
    final role = await UserInfo().getRole();
    final userId = await UserInfo().getUserID();
    final userName = await UserInfo().getUsername();

    setState(() {
      _role = role;
      _currentUserName = userName;
      if (_role == 'pasien') {
        _pasienId = int.tryParse(userId ?? '');
      }
      if (_role == 'dokter') {
        _dokterId = int.tryParse(userId ?? '');
      }
    });

    if (_role != 'pasien') {
      final pasien = await PasienService().listData();
      setState(() {
        _pasienList = pasien;
      });
    }

    if (_role != 'dokter') {
      _fetchDokter();
    }
  }

  Future<void> _fetchDokter() async {
    if (_poliId == null ||
        _tanggalController.text.isEmpty ||
        _jamController.text.isEmpty) {
      setState(() {
        _dokterList = [];
        _dokterId = null;
      });
      return;
    }

    setState(() {
      _loadingDokter = true;
      _dokterList = [];
      _dokterId = null;
    });

    try {
      final dokter = await DokterService().getAvailable(
        poliId: _poliId!,
        tanggal: _tanggalController.text,
        jam: _jamController.text,
      );

      setState(() {
        _dokterList = dokter;
      });
    } catch (e) {
      setState(() {
        _dokterList = [];
      });
    } finally {
      setState(() {
        _loadingDokter = false;
      });
    }
  }

  Future<void> createKunjungan() async {
    if (!_formKey.currentState!.validate()) return;

    final kunjungan = Kunjungan(
      pasienId: _pasienId!,
      poliId: _poliId!,
      dokterId: _dokterId!,
      tanggal: _tanggalController.text,
      jam: _jamController.text,
      nomor_antrian: '0',
      status: 'antrian',
    );
    try {
      await KunjunganService().simpan(kunjungan);
      Navigator.pop(context);
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const HomePage(initialIndex: 1),
        ),
        (route) => false,
      );
    } on Exception {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pasien Sudah melakukan Kunjungan pada hari ini'),
        ),
      );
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
              widget.poli.nama_poli,
              style: TextStyle(
                color: Theme.of(context).primaryColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            /// PASIEN
            if (_role == 'pasien')
              TextFormField(
                initialValue: _currentUserName,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Pasien',
                  icon: Icon(Ionicons.person_outline),
                ),
              )
            else
              DropdownButtonFormField<int>(
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Pasien',
                  icon: Icon(Ionicons.person_outline),
                ),
                items: _pasienList
                    .map(
                      (p) => DropdownMenuItem(
                        value: p.id,
                        child: Text('${p.nama} - ${p.no_rm}'),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _pasienId = v),
                validator: (v) => v == null ? 'Pasien wajib dipilih' : null,
              ),
            const SizedBox(height: 16),

            /// DOKTER
            if (_role == 'dokter')
              TextFormField(
                initialValue: _currentUserName,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Dokter',
                  icon: Icon(Ionicons.medkit_outline),
                ),
              )
            else
              DropdownButtonFormField<int>(
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Dokter',
                  icon: Icon(Ionicons.medkit_outline),
                ),
                items: _dokterList
                    .map(
                      (d) => DropdownMenuItem(value: d.id, child: Text(d.nama)),
                    )
                    .toList(),
                onChanged: _dokterList.isEmpty
                    ? null
                    : (v) => setState(() => _dokterId = v),
                validator: (v) => v == null ? 'Dokter wajib dipilih' : null,
              ),
            if (_loadingDokter)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Mencari dokter aktif...',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            const SizedBox(height: 16),

            /// JAM
            TextFormField(
              controller: _jamController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Jam',
                icon: Icon(Icons.access_time),
              ),
            ),
            const SizedBox(height: 16),

            /// TANGGAL
            TextFormField(
              controller: _tanggalController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Tanggal',
                icon: Icon(Icons.today),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        title: const Text("Buat Kunjungan"),
                        content: const Text(
                          "Yakin pasien ingin melakukan kunjungan?",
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
                            child: Text("Kembali"),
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
                            onPressed: createKunjungan,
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
