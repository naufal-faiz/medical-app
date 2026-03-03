import 'package:design_poli/models/dokter.dart';
import 'package:design_poli/models/pasien.dart';
import 'package:design_poli/models/poli.dart';
import 'package:design_poli/services/dokter_service.dart';
import 'package:design_poli/services/poli_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:ionicons/ionicons.dart';

class DokterEdit extends StatefulWidget {
  final Dokter dokter;
  const DokterEdit({super.key, required this.dokter});

  @override
  State<DokterEdit> createState() => _DokterEditState();
}

class _DokterEditState extends State<DokterEdit> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _sipController = TextEditingController();
  final TextEditingController _noHpController = TextEditingController();
  final TextEditingController _tanggalLahirController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  List<Poli> _poliList = [];
  int? _selectedPoliId;

  Status _selectedStatus = Status.aktif;
  Gender _selectedGender = Gender.pria;

  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _loadDokterData();
  }

  Future<void> _loadDokterData() async {
    List<Poli> poliData = await PoliService().listData();

    await DokterService().getById(widget.dokter.id.toString());
    if (mounted) {
      setState(() {
        _nameController.text = widget.dokter.nama;
        _sipController.text = widget.dokter.sip;
        _noHpController.text = widget.dokter.no_hp;
        _tanggalLahirController.text = DateFormat(
          'yyyy-MM-dd',
        ).format(DateTime.parse(widget.dokter.tanggal_lahir));

        _poliList = poliData;
        _selectedPoliId = widget.dokter.poli_id;
        _passwordController.text = widget.dokter.password;

        _selectedStatus = widget.dokter.status == "aktif"
            ? Status.aktif
            : Status.nonAktif;

        _selectedGender = widget.dokter.jenis_kelamin == "L"
            ? Gender.pria
            : Gender.wanita;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _sipController.dispose();
    _noHpController.dispose();
    _tanggalLahirController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void updateDokter() async {
    if (_formKey.currentState!.validate()) {
      final updatedDokter = Dokter(
        nama: _nameController.text,
        sip: _sipController.text,
        no_hp: _noHpController.text,
        tanggal_lahir: _tanggalLahirController.text,
        jenis_kelamin: _selectedGender == Gender.pria ? "L" : "P",
        poli_id: _selectedPoliId!,
        password: _passwordController.text,
        status: _selectedStatus == Status.aktif ? "aktif" : "nonaktif",
      );

      await DokterService()
          .ubah(updatedDokter, widget.dokter.id.toString())
          .then((value) {
            Navigator.pop(context);
            Navigator.pop(context, true);
          });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _tanggalLahirController.text = DateFormat('dd-MM-yyyy').format(picked);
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
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Data Dokter",
              style: TextStyle(
                color: Theme.of(context).primaryColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: "Nama Dokter",
                icon: Icon(
                  Icons.person_outline,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Nama Dokter tidak boleh kosong';
                }
                return null;
              },
              maxLength: 40,
            ),
            TextFormField(
              controller: _sipController,
              decoration: InputDecoration(
                labelText: "SIP",
                icon: Icon(
                  Ionicons.id_card_outline,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'SIP tidak boleh kosong';
                }
                return null;
              },
              maxLength: 16,
            ),
            TextFormField(
              controller: _noHpController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: "Telepon",
                icon: Icon(
                  Ionicons.call_outline,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'No HP tidak boleh kosong';
                }
                return null;
              },
              onChanged: (value) {
                if (value.isNotEmpty && !value.startsWith("0")) {
                  _noHpController.text = "0$value";
                  _noHpController.selection = TextSelection.fromPosition(
                    TextPosition(offset: _noHpController.text.length),
                  );
                }
              },
              maxLength: 15,
            ),
            TextFormField(
              controller: _tanggalLahirController,
              decoration: InputDecoration(
                labelText: "Tanggal Lahir",
                icon: Icon(
                  Ionicons.calendar_outline,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              readOnly: true,
              onTap: () => _selectDate(context),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Tanggal Lahir tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            Text(
              'Jenis Kelamin',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
            RadioGroup(
              groupValue: _selectedGender,
              onChanged: (value) => setState(() {
                _selectedGender = value!;
              }),
              child: Column(
                children: [
                  ListTile(
                    title: Text(
                      'Laki-Laki',
                      style: TextStyle(color: Theme.of(context).primaryColor),
                    ),
                    leading: Radio(value: Gender.pria),
                  ),
                  ListTile(
                    title: Text(
                      'Perempuan',
                      style: TextStyle(color: Theme.of(context).primaryColor),
                    ),
                    leading: Radio(value: Gender.wanita),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Data Pekerjaan",
              style: TextStyle(
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              initialValue: _selectedPoliId,
              decoration: InputDecoration(
                labelText: 'Poli',
                icon: Icon(
                  Ionicons.home_outline,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              items: _poliList.map((Poli poli) {
                return DropdownMenuItem<int>(
                  value: poli.id,
                  child: Text(
                    poli.nama_poli,
                    style: TextStyle(color: Theme.of(context).primaryColor),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedPoliId = value;
                });
              },
              validator: (value) {
                if (value == null) {
                  return 'Poli harus dipilih';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _passwordController,
              decoration: InputDecoration(
                labelText: 'Password',
                icon: Icon(
                  Ionicons.lock_closed_outline,
                  color: Theme.of(context).primaryColor,
                ),
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                  icon: Icon(
                    _obscurePassword
                        ? Ionicons.eye_off_outline
                        : Ionicons.eye_outline,
                        color: Theme.of(context).primaryColor,
                  ),
                ),
              ),
              obscureText: _obscurePassword,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Password tidak boleh kosong';
                }
                return null;
              },
              maxLength: 100,
            ),

            const SizedBox(height: 16.0),
            DropdownButtonFormField<Status>(
              initialValue: _selectedStatus,
              decoration: InputDecoration(
                labelText: 'Status',
                icon: Icon(
                  Ionicons.checkmark_circle_outline,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              items: [
                DropdownMenuItem(
                  value: Status.aktif,
                  child: Text(
                    "Aktif",
                    style: TextStyle(color: Theme.of(context).primaryColor),
                  ),
                ),
                DropdownMenuItem(
                  value: Status.nonAktif,
                  child: Text(
                    "Non Aktif",
                    style: TextStyle(color: Theme.of(context).primaryColor),
                  ),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedStatus = value!;
                });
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
                        title: const Text("Perbarui Data Dokter"),
                        content: const Text("Yakin dengan nama baru dokter?"),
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
                            onPressed: updateDokter,
                            child: Text(
                              "Perbarui",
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
