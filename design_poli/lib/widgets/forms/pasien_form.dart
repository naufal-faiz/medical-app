import 'package:design_poli/models/pasien.dart';
import 'package:design_poli/services/pasien_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:ionicons/ionicons.dart';

class PasienForm extends StatefulWidget {
  const PasienForm({super.key});

  @override
  State<PasienForm> createState() => _PasienFormState();
}

class _PasienFormState extends State<PasienForm> {
  final _formKey = GlobalKey<FormState>();

  final _namaController = TextEditingController();
  final _nikController = TextEditingController();
  final _noHpController = TextEditingController(text: "0");
  final _tanggalLahirController = TextEditingController();
  final _alamatController = TextEditingController();
  final _passwordController = TextEditingController();
  Gender _selectedGender = Gender.pria;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _namaController.dispose();
    _nikController.dispose();
    _noHpController.dispose();
    _alamatController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void createPasien() async {
    if (_formKey.currentState!.validate()) {
      final newPasien = Pasien(
        nama: _namaController.text,
        nik: _nikController.text,
        no_hp: _noHpController.text,
        tanggal_lahir: _tanggalLahirController.text,
        jenis_kelamin: _selectedGender == Gender.pria ? "L" : "P",
        alamat: _alamatController.text,
        password: _passwordController.text,
      );

      await PasienService().simpan(newPasien).then((value) {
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
        _tanggalLahirController.text = DateFormat('yyyy-MM-dd').format(picked);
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
              "Data Pasien",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              decoration: InputDecoration(
                labelText: "Nama",
                icon: Icon(
                  Ionicons.person_outline,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              controller: _namaController,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Nama tidak boleh kosong';
                }
                return null;
              },
              maxLength: 40,
            ),
            TextFormField(
              controller: _nikController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: "Nomor Induk Kependudukan",
                icon: Icon(
                  Ionicons.card_outline,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'NIK tidak boleh kosong';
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
            const SizedBox(height: 20),
            Text(
              "Jenis Kelamin",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 8),
            RadioGroup(
              groupValue: _selectedGender,
              onChanged: (value) => setState(() {
                _selectedGender = value!;
              }),
              child: Column(
                children: [
                  ListTile(
                    title: Text(
                      "Laki-Laki",
                      style: TextStyle(color: Theme.of(context).primaryColor),
                    ),
                    leading: Radio(value: Gender.pria),
                  ),
                  ListTile(
                    title: Text(
                      "Perempuan",
                      style: TextStyle(color: Theme.of(context).primaryColor),
                    ),
                    leading: Radio(value: Gender.wanita),
                  ),
                ],
              ),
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
            TextFormField(
              controller: _alamatController,
              decoration: InputDecoration(
                labelText: "Alamat",
                icon: Icon(
                  Ionicons.location_outline,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Alamat tidak boleh kosong';
                }
                return null;
              },
              maxLength: 100,
            ),
            TextFormField(
              controller: _passwordController,
              decoration: InputDecoration(
                labelText: "Password",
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
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        title: const Text("Tambah Pasien"),
                        content: const Text(
                          "Yakin dengan penambahan data pasien?",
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
                            onPressed: createPasien,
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
