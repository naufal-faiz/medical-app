import 'package:design_poli/helpers/user_info.dart';
import 'package:design_poli/models/poli.dart';
import 'package:design_poli/services/poli_service.dart';
import 'package:design_poli/widgets/cards/antrian_card.dart';
import 'package:design_poli/widgets/cards/kunjungan_card.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class KunjunganPage extends StatefulWidget {
  const KunjunganPage({super.key});

  @override
  State<KunjunganPage> createState() => _KunjunganPageState();
}

class _KunjunganPageState extends State<KunjunganPage> {
  TextEditingController _searchController = TextEditingController();
  TextEditingController _dateController = TextEditingController();

  String _searchQuery = "";
  int? _selectedPoli;
  String? _selectedDate;
  List<Poli> _poliList = [];

  void onSearch(String value) {
    setState(() {
      _searchQuery = value;
    });
  }

  String? _role;

  Future<void> _getUserRole() async {
    String? userRole = await UserInfo().getRole();
    if (mounted) {
      setState(() {
        _role = userRole;
      });
    }
  }

  Future<void> _getPolis() async {
    final polis = await PoliService().listData();
    if (mounted) {
      setState(() {
        _poliList = polis;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _getUserRole();
    _getPolis();
  }

  int _activeIndex = 0;

  String get _currentStatus {
    if (_activeIndex == 0) return 'antrian';
    if (_activeIndex == 1) return 'pemeriksaan';
    return 'selesai';
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      if (mounted) {
        setState(() {
          _selectedDate =
              "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
          _dateController.text = _selectedDate!;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_role == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CupertinoSlidingSegmentedControl(
            backgroundColor: Theme.of(
              context,
            ).colorScheme.primaryContainer.withValues(alpha: 0.8),
            padding: const EdgeInsets.all(5),
            groupValue: _activeIndex,
            thumbColor: Theme.of(context).primaryColor.withValues(alpha: 0.8),
            children: {
              0: Text(
                "Antrian",
                style: TextStyle(
                  color: _activeIndex == 0 ? Colors.white : null,
                ),
              ),
              1: Text(
                "Pemeriksaan",
                style: TextStyle(
                  color: _activeIndex == 1 ? Colors.white : null,
                ),
              ),
              2: Text(
                "Selesai",
                style: TextStyle(
                  color: _activeIndex == 2 ? Colors.white : null,
                ),
              ),
            },
            onValueChanged: (value) {
              setState(() {
                _activeIndex = value!;
              });
            },
          ),
          const SizedBox(height: 20),
          // Search Field (Hanya untuk Admin dan Dokter)
          if (_role == "admin" || _role == "dokter") ...[
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Cari Nama Pasien atau Dokter...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onChanged: onSearch,
            ),
          ],
          const SizedBox(height: 10),

          // Filter Row (Poli & Tanggal)
          Row(
            children: [
              // Filter Poli (Hanya jika bukan dokter)
              if (_role != 'dokter') ...[
                Expanded(
                  child: DropdownButtonFormField<int>(
                    isExpanded: true,
                    value: _selectedPoli,
                    decoration: InputDecoration(
                      labelText: "Poli",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      suffixIcon: _selectedPoli != null
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                setState(() => _selectedPoli = null);
                              },
                            )
                          : null,
                    ),
                    items: [
                      const DropdownMenuItem<int>(
                        value: null,
                        child: Text("Semua Poli"),
                      ),
                      ..._poliList.map(
                        (poli) => DropdownMenuItem<int>(
                          value: poli.id,
                          child: Text(
                            poli.nama_poli,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedPoli = value;
                      });
                    },
                  ),
                ),
              ],

              if (_role != 'dokter' && _currentStatus == 'selesai')
                const SizedBox(width: 10),

              // Filter Tanggal (Hanya jika status selesai)
              if (_currentStatus == 'selesai') ...[
                Expanded(
                  child: TextField(
                    controller: _dateController,
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: "Tanggal",
                      suffixIcon: _selectedDate != null
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                setState(() {
                                  _selectedDate = null;
                                  _dateController.clear();
                                });
                              },
                            )
                          : const Icon(Icons.calendar_today),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                    onTap: () => _selectDate(context),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),

          _role == "dokter"
              ? AntrianCard(
                  status: _currentStatus,
                  searchQuery: _searchQuery,
                  poliId: _selectedPoli,
                  date: _currentStatus == 'selesai' ? _selectedDate : null,
                )
              : KunjunganCard(
                  status: _currentStatus,
                  searchQuery: _searchQuery,
                  poliId: _selectedPoli,
                  date: _currentStatus == 'selesai' ? _selectedDate : null,
                ),
        ],
      ),
    );
  }
}
