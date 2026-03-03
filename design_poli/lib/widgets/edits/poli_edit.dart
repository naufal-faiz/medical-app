import 'package:design_poli/models/poli.dart';
import 'package:design_poli/services/poli_service.dart';
import 'package:flutter/material.dart';

enum Status { aktif, nonaktif }

class PoliEdit extends StatefulWidget {
  final Poli poli;
  const PoliEdit({super.key, required this.poli});

  @override
  State<PoliEdit> createState() => _PoliEditState();
}

class _PoliEditState extends State<PoliEdit> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  Status _selectedStatus = Status.aktif;

  @override
  void initState() {
    super.initState();
    _loadPoliData();
  }

  Future<void> _loadPoliData() async {
    await PoliService().getById(widget.poli.id.toString());
    _nameController.text = widget.poli.nama_poli;
    _selectedStatus = widget.poli.status == "aktif"
        ? Status.aktif
        : Status.nonaktif;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void updatePoli() async {
    if (_formKey.currentState!.validate()) {
      final updatedPoli = Poli(
        nama_poli: _nameController.text,
        status: _selectedStatus == Status.aktif ? "aktif" : "nonaktif",
      );

      await PoliService().ubah(updatedPoli, widget.poli.id.toString()).then((
        value,
      ) {
        Navigator.pop(context);
        Navigator.pop(context, true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Container(
            margin: EdgeInsets.all(16),
            padding: EdgeInsets.all(24),
            height: 150,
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
                  "Data Poli",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: "Nama Poli",
                    icon: Icon(Icons.home_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Nama Poli tidak boleh kosong';
                    }
                    return null;
                  },
                  maxLength: 40,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        title: const Text("Perbarui Data Poli"),
                        content: const Text("Yakin dengan nama baru poli?"),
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
                            onPressed: updatePoli,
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
                // onPressed: updatePoli,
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
          ),
        ],
      ),
    );
  }
}
