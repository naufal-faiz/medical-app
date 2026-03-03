import 'package:design_poli/models/pasien.dart';
import 'package:design_poli/pages/item_page.dart';
import 'package:design_poli/services/pasien_service.dart';
import 'package:design_poli/utils/build_section.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ionicons/ionicons.dart';

class PasienCard extends StatefulWidget {
  final List<Pasien>? searchResults;
  const PasienCard({super.key, this.searchResults});

  @override
  State<PasienCard> createState() => _PasienCardState();
}

class _PasienCardState extends State<PasienCard> {
  late Future<List<Pasien>> _pasienList;

  @override
  void initState() {
    super.initState();
    _pasienList = PasienService().listData();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Pasien>>(
      future: _pasienList,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text(snapshot.error.toString()));
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("Data Tidak Tersedia"));
        }
        var data = snapshot.data!;
        if (widget.searchResults != null) {
          data = widget.searchResults!;
        }
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: data.length,
          itemBuilder: (context, index) {
            final pasien = data[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: Container(
                width: double.maxFinite,
                height: 115,
                padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primaryContainer.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 3.0),
                            child: Text(
                              pasien.nama,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(
                                    context,
                                  ).primaryColor.withAlpha(20),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Icon(
                                  Ionicons.call,
                                  size: 13,
                                  color: Colors.blue,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 6.0),
                                child: Text(
                                  pasien.no_hp,
                                  style: TextStyle(
                                    color: Colors.blue,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(
                                    context,
                                  ).primaryColor.withAlpha(20),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Icon(
                                  Ionicons.home,
                                  size: 12,
                                  color: Colors.red,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  pasien.alamat,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 6,
                            horizontal: 8,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            pasien.jenis_kelamin == "L"
                                ? Ionicons.male_outline
                                : Ionicons.female_outline,
                            color: pasien.jenis_kelamin == "L"
                                ? Colors.blue
                                : Colors.pink,
                            size: 28,
                          ),
                        ),
                        TextButton(
                          onPressed: () async {
                            final result = await showModalBottomSheet(
                              context: context,
                              backgroundColor: Colors.white,
                              isScrollControlled: true,
                              showDragHandle: true,
                              builder: (context) {
                                return DraggableScrollableSheet(
                                  initialChildSize: 0.4,
                                  minChildSize: 0.2,
                                  maxChildSize: 0.76,
                                  expand: false,
                                  builder: (context, scrollController) {
                                    return Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(20),
                                      height: 350,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: DetailSection(
                                              controller: scrollController,
                                              title: "Data Pasien",
                                              children: [
                                                DetailCard(
                                                  icon: Ionicons
                                                      .clipboard_outline,
                                                  label: "Nomor Rekam Medis",
                                                  value: pasien.no_rm ?? "",
                                                ),
                                                DetailCard(
                                                  icon: Ionicons.person_outline,
                                                  label: "Nama",
                                                  value: pasien.nama,
                                                ),
                                                DetailCard(
                                                  icon: Ionicons.card_outline,
                                                  label:
                                                      "Nomor Induk Kependudukan",
                                                  value: pasien.nik,
                                                ),
                                                DetailCard(
                                                  icon:
                                                      Ionicons.calendar_outline,
                                                  label: "Tanggal Lahir",
                                                  value:
                                                      DateFormat(
                                                        'dd-MM-yyyy',
                                                      ).format(
                                                        DateTime.parse(
                                                          pasien.tanggal_lahir,
                                                        ),
                                                      ),
                                                ),
                                                DetailCard(
                                                  icon:
                                                      pasien.jenis_kelamin ==
                                                          "L"
                                                      ? Ionicons.male_outline
                                                      : Ionicons.female_outline,
                                                  label: "Jenis Kelamin",
                                                  value:
                                                      pasien.jenis_kelamin ==
                                                          "L"
                                                      ? "Laki-laki"
                                                      : "Perempuan",
                                                ),
                                                DetailCard(
                                                  icon: Ionicons.call_outline,
                                                  label: "Telepon",
                                                  value: pasien.no_hp,
                                                ),
                                                DetailCard(
                                                  icon: Ionicons.home_outline,
                                                  label: "Alamat",
                                                  value: pasien.alamat,
                                                ),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        top: 8.0,
                                                      ),
                                                  child: Row(
                                                    children: [
                                                      Expanded(
                                                        child: ElevatedButton(
                                                          onPressed: () {
                                                            Navigator.push(
                                                              context,
                                                              MaterialPageRoute(
                                                                builder:
                                                                    (
                                                                      context,
                                                                    ) => ItemPage(
                                                                      title:
                                                                          "Riwayat Rekam Medis",
                                                                      pasien:
                                                                          pasien,
                                                                    ),
                                                              ),
                                                            );
                                                          },
                                                          style: ElevatedButton.styleFrom(
                                                            padding:
                                                                EdgeInsets.all(
                                                                  12,
                                                                ),
                                                            shape: RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    10,
                                                                  ),
                                                            ),
                                                            backgroundColor:
                                                                Theme.of(
                                                                      context,
                                                                    )
                                                                    .colorScheme
                                                                    .primaryContainer
                                                                    .withValues(
                                                                      alpha:
                                                                          0.8,
                                                                    ),
                                                          ),
                                                          child: Text(
                                                            "Lihat Rekam Medis",
                                                          ),
                                                        ),
                                                      ),
                                                      const SizedBox(width: 4),
                                                      ElevatedButton(
                                                        onPressed: () async {
                                                          final result = await Navigator.push(
                                                            context,
                                                            MaterialPageRoute(
                                                              builder:
                                                                  (
                                                                    context,
                                                                  ) => ItemPage(
                                                                    title:
                                                                        "Perbarui Data Pasien",
                                                                    pasien:
                                                                        pasien,
                                                                  ),
                                                            ),
                                                          );
                                                          if (result == true) {
                                                            Navigator.pop(
                                                              context,
                                                              true,
                                                            );
                                                          }
                                                        },
                                                        style: ElevatedButton.styleFrom(
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  10,
                                                                ),
                                                          ),
                                                          minimumSize:
                                                              Size.zero,
                                                          padding:
                                                              const EdgeInsets.all(
                                                                12,
                                                              ),
                                                          backgroundColor:
                                                              Colors.blue[300],
                                                        ),
                                                        child: Icon(
                                                          Ionicons
                                                              .pencil_outline,
                                                          size: 20,
                                                          color: Colors.white,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 4),
                                                      ElevatedButton(
                                                        onPressed: () async {
                                                          final result = await showDialog(
                                                            context: context,
                                                            builder: (context) {
                                                              return AlertDialog(
                                                                title: const Text(
                                                                  "Hapus Pasien",
                                                                ),
                                                                content: const Text(
                                                                  "Menghapus data pasien akan menghapus data yang terhubung dengannya! Yakin ingin menghapus?",
                                                                ),
                                                                titleTextStyle: TextStyle(
                                                                  color: Theme.of(
                                                                    context,
                                                                  ).primaryColor,
                                                                  fontSize: 24,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                ),
                                                                contentTextStyle:
                                                                    TextStyle(
                                                                      color: Theme.of(
                                                                        context,
                                                                      ).primaryColor,
                                                                    ),
                                                                actions: [
                                                                  TextButton(
                                                                    style: ElevatedButton.styleFrom(
                                                                      backgroundColor:
                                                                          Colors
                                                                              .green[300],
                                                                      padding: const EdgeInsets.symmetric(
                                                                        horizontal:
                                                                            14,
                                                                        vertical:
                                                                            8,
                                                                      ),
                                                                      minimumSize:
                                                                          Size.zero,
                                                                      shape: RoundedRectangleBorder(
                                                                        borderRadius:
                                                                            BorderRadius.circular(
                                                                              10,
                                                                            ),
                                                                      ),
                                                                    ),
                                                                    onPressed: () {
                                                                      Navigator.pop(
                                                                        context,
                                                                      );
                                                                    },
                                                                    child: Text(
                                                                      "Kembali",
                                                                      style: TextStyle(
                                                                        color: Colors
                                                                            .white,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  TextButton(
                                                                    style: ElevatedButton.styleFrom(
                                                                      backgroundColor:
                                                                          Colors
                                                                              .red[300],
                                                                      padding: const EdgeInsets.symmetric(
                                                                        horizontal:
                                                                            14,
                                                                        vertical:
                                                                            8,
                                                                      ),
                                                                      minimumSize:
                                                                          Size.zero,
                                                                      shape: RoundedRectangleBorder(
                                                                        borderRadius:
                                                                            BorderRadius.circular(
                                                                              10,
                                                                            ),
                                                                      ),
                                                                    ),
                                                                    onPressed: () async {
                                                                      await PasienService()
                                                                          .hapus(
                                                                            pasien,
                                                                          );
                                                                      if (context
                                                                          .mounted) {
                                                                        Navigator.pop(
                                                                          context,
                                                                          true,
                                                                        );
                                                                      }
                                                                    },
                                                                    child: Text(
                                                                      "Hapus",
                                                                      style: TextStyle(
                                                                        color: Colors
                                                                            .white,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ],
                                                              );
                                                            },
                                                          );
                                                          if (result == true &&
                                                              context.mounted) {
                                                            Navigator.pop(
                                                              context,
                                                              true,
                                                            );
                                                          }
                                                        },
                                                        style: ElevatedButton.styleFrom(
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  10,
                                                                ),
                                                          ),
                                                          minimumSize:
                                                              Size.zero,
                                                          padding:
                                                              const EdgeInsets.all(
                                                                12,
                                                              ),
                                                          backgroundColor:
                                                              Colors.red[300],
                                                        ),
                                                        child: Icon(
                                                          Ionicons
                                                              .trash_outline,
                                                          size: 20,
                                                          color: Colors.white,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
                            );
                            if (result == true) {
                              setState(() {
                                _pasienList = PasienService().listData();
                              });
                            }
                          },
                          child: Text("Lihat Detail >"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
