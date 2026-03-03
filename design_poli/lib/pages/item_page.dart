import 'package:design_poli/helpers/user_info.dart';
import 'package:design_poli/models/dokter.dart';
import 'package:design_poli/models/jadwal_dokter.dart';
import 'package:design_poli/models/kunjungan.dart';
import 'package:design_poli/models/pasien.dart';
import 'package:design_poli/models/poli.dart';
import 'package:design_poli/services/jadwal_dokter_service.dart';
import 'package:design_poli/widgets/cards/dokter_card.dart';
import 'package:design_poli/widgets/cards/jadwal_card.dart';
import 'package:design_poli/widgets/cards/kunjungan_card.dart';
import 'package:design_poli/widgets/cards/pasien_card.dart';
import 'package:design_poli/widgets/cards/poli_card.dart';
import 'package:design_poli/widgets/cards/rekam_medis_card.dart';
import 'package:design_poli/widgets/edits/dokter_edit.dart';
import 'package:design_poli/widgets/edits/pasien_edit.dart';
import 'package:design_poli/widgets/edits/poli_edit.dart';
import 'package:design_poli/widgets/forms/dokter_form.dart';
import 'package:design_poli/widgets/forms/jadwal_form.dart';
import 'package:design_poli/widgets/forms/kunjungan_poli_form.dart';
import 'package:design_poli/widgets/forms/pasien_form.dart';
import 'package:design_poli/widgets/forms/poli_form.dart';
import 'package:design_poli/widgets/forms/rekam_medis_form.dart';
import 'package:design_poli/services/dokter_service.dart';
import 'package:design_poli/services/pasien_service.dart';
import 'package:design_poli/services/poli_service.dart';
import 'package:design_poli/widgets/pasien_detail.dart';
import 'package:flutter/material.dart';

class ItemPage extends StatefulWidget {
  final String title;
  final Pasien? pasien;
  final Poli? poli;
  final Dokter? dokter;
  final Kunjungan? kunjungan;
  const ItemPage({
    super.key,
    required this.title,
    this.pasien,
    this.poli,
    this.dokter,
    this.kunjungan,
  });

  @override
  State<ItemPage> createState() => _ItemPageState();
}

class _ItemPageState extends State<ItemPage> {
  Key _refreshKey = UniqueKey();
  List searchList = [];
  TextEditingController _searchController = TextEditingController();
  String? _selectedHari;
  List<Dokter>? _dokterSearchResults;
  List<Pasien>? _pasienSearchResults;
  List<Poli>? _poliSearchResults;
  List<JadwalDokter>? _jadwalSearchResults;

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

  void _onSearch(String value) async {
    if (widget.title == "Jadwal") {
      _fetchJadwal();
      return;
    }

    if (value.isEmpty) {
      setState(() {
        _dokterSearchResults = null;
        _pasienSearchResults = null;
        _poliSearchResults = null;
        _jadwalSearchResults = null;
      });
      return;
    }

    try {
      if (widget.title == "Dokter") {
        final results = await DokterService().getByNama(value);
        if (mounted) {
          setState(() {
            _dokterSearchResults = results;
          });
        }
      } else if (widget.title == "Pasien") {
        final results = await PasienService().getByNama(value);
        if (mounted) {
          setState(() {
            _pasienSearchResults = results;
          });
        }
      } else if (widget.title == "Poli") {
        final results = await PoliService().getByNama(value);
        if (mounted) {
          setState(() {
            _poliSearchResults = results;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          if (widget.title == "Dokter") _dokterSearchResults = [];
          if (widget.title == "Pasien") _pasienSearchResults = [];
          if (widget.title == "Poli") _poliSearchResults = [];
          if (widget.title == "Jadwal") _jadwalSearchResults = [];
        });
      }
    }
  }

  void _fetchJadwal() async {
    try {
      final results = await JadwalDokterService().getJadwal(
        hari: _selectedHari,
        query: _searchController.text,
      );
      if (mounted) setState(() => _jadwalSearchResults = results);
    } catch (e) {
      if (mounted) {
        setState(() {
          _jadwalSearchResults = [];
        });
      }
    }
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
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: appBarText(widget.title),
        actions: [
          if (widget.title == "Poli" ||
              widget.title == "Pasien" ||
              widget.title == "Dokter" ||
              widget.title == "Jadwal")
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ItemPage(title: "Tambah ${widget.title}"),
                  ),
                );
                if (result == true) {
                  setState(() {
                    _refreshKey = UniqueKey();
                  });
                }
              },
            ),
        ],
      ),
      body: ListView(
        key: _refreshKey,
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.title == "Poli" ||
              widget.title == "Pasien" ||
              widget.title == "Dokter" ||
              widget.title == "Jadwal") ...[
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Cari ${widget.title}...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onChanged: _onSearch,
            ),
            const SizedBox(height: 10),
          ],
          if (widget.title == "Jadwal") ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          hint: const Text("Semua Hari"),
                          value: _selectedHari,
                          items:
                              [
                                'Senin',
                                'Selasa',
                                'Rabu',
                                'Kamis',
                                'Jumat',
                                'Sabtu',
                                'Minggu',
                              ].map((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                          onChanged: (newValue) {
                            setState(() => _selectedHari = newValue);
                            _fetchJadwal();
                          },
                        ),
                      ),
                    ),
                  ),
                  if (_selectedHari != null)
                    IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        setState(() => _selectedHari = null);
                        _fetchJadwal();
                      },
                    ),
                ],
              ),
            ),
          ],
          if (widget.title == "Kunjungan Dibatalkan") ...[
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

                if (_role != 'dokter') const SizedBox(width: 10),

                // Filter Tanggal (Hanya jika status selesai)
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
            ),
            const SizedBox(height: 20),
          ],
          _buildBody(),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (widget.title) {
      case "Poli":
        return PoliCard(searchResults: _poliSearchResults);
      case "Pasien":
        return PasienCard(searchResults: _pasienSearchResults);
      case "Dokter":
        return DokterCard(searchResults: _dokterSearchResults);
      case "Jadwal":
        return JadwalCard(searchResults: _jadwalSearchResults);

      // REKAM MEDIS PASIEN,);
      case "Riwayat Rekam Medis":
        if (widget.pasien != null) {
          return RekamMedisCard(pasien: widget.pasien!);
        }
        return const Center(child: Text("Data Pasien Tidak Ditemukan"));

      // REKAM MEDIS DOKTER
      case "Detail Pasien":
        return PasienDetail(
          pasien: widget.pasien!,
          kunjungan: widget.kunjungan!,
        );
      case "Pemeriksaan":
        return RekamMedisForm(
          pasien: widget.pasien!,
          kunjungan: widget.kunjungan!,
        );

      // ADD PAGE
      case "Tambah Poli":
        return const PoliForm();
      case "Tambah Pasien":
        return const PasienForm();
      case "Tambah Dokter":
        return const DokterForm();
      case "Tambah Jadwal":
        return const JadwalForm();
      case "Buat Kunjungan":
        if (widget.poli != null) {
          return KunjunganPoliForm(poli: widget.poli!);
        }
        return const Center(child: Text("Data Poli Tidak Ditemukan"));

      case "Kunjungan Dibatalkan":
        return KunjunganCard(
          status: "dibatalkan",
          searchQuery: _searchQuery,
          poliId: _selectedPoli,
          date: _selectedDate,
        );

      // EDIT PAGE
      case "Perbarui Data Poli":
        return PoliEdit(poli: widget.poli!);
      case "Perbarui Data Pasien":
        return PasienEdit(pasien: widget.pasien!);
      case "Perbarui Data Dokter":
        return DokterEdit(dokter: widget.dokter!);

      // COMING SOON
      case "Coming Soon":
      case "Pengaturan Aplikasi":
      case "Keamanan & Privasi":
      case "Pusat Bantuan":
        return const Center(child: Text("Fitur ini akan segera hadir!"));

      default:
        return const Center(child: Text("Coming Soon"));
    }
  }
}

Widget appBarText(String text) =>
    Text(text, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18));
