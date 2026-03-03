import 'package:design_poli/models/dokter.dart';
import 'package:design_poli/models/poli.dart';
import 'package:design_poli/pages/item_page.dart';
import 'package:design_poli/services/dokter_service.dart';
import 'package:design_poli/services/poli_service.dart';
import 'package:design_poli/utils/build_section.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ionicons/ionicons.dart';

class DokterCard extends StatefulWidget {
  final List<Dokter>? searchResults;
  const DokterCard({super.key, this.searchResults});

  @override
  State<DokterCard> createState() => _DokterCardState();
}

class _DokterCardState extends State<DokterCard> {
  late Future<List<dynamic>> _dataFuture;

  @override
  void initState() {
    super.initState();
    _dataFuture = Future.wait([
      DokterService().listData(),
      PoliService().listData(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: _dataFuture,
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
        var dokterList = snapshot.data![0] as List<Dokter>;
        if (widget.searchResults != null) {
          dokterList = widget.searchResults!;
        }
        final poliList = snapshot.data![1] as List<Poli>;
        if (dokterList.isEmpty) {
          return const Center(child: Text("Data Tidak Tersedia"));
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: dokterList.length,
          itemBuilder: (context, index) {
            final dokter = dokterList[index];
            final poliData = poliList.where((p) => p.id == dokter.poli_id);
            final String namaPoli = poliData.isNotEmpty
                ? poliData.first.nama_poli
                : "-";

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
                              dokter.nama,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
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
                                  dokter.no_hp,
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
                                  Ionicons.git_network,
                                  size: 12,
                                  color: dokter.status == "aktif"
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 6),
                                child: Text(
                                  dokter.status == "aktif"
                                      ? "Aktif Praktik"
                                      : "Tidak Aktif Praktik",
                                  style: TextStyle(
                                    color: dokter.status == "aktif"
                                        ? Colors.green
                                        : Colors.red,
                                  ),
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
                            dokter.jenis_kelamin == "L"
                                ? Ionicons.male_outline
                                : Ionicons.female_outline,
                            color: dokter.jenis_kelamin == "L"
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
                                  maxChildSize: 0.7,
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
                                              title: "Data Dokter",
                                              children: [
                                                DetailCard(
                                                  icon:
                                                      Ionicons.id_card_outline,
                                                  label: "Surat Izin Praktik",
                                                  value: dokter.sip,
                                                ),
                                                DetailCard(
                                                  icon: Ionicons.person_outline,
                                                  label: "Nama",
                                                  value: dokter.nama,
                                                ),
                                                DetailCard(
                                                  icon: Ionicons.home_outline,
                                                  label: "Poli Spesialis",
                                                  value: namaPoli,
                                                ),
                                                DetailCard(
                                                  icon:
                                                      dokter.jenis_kelamin ==
                                                          "L"
                                                      ? Ionicons.male_outline
                                                      : Ionicons.female_outline,
                                                  label: "Jenis Kelamin",
                                                  value:
                                                      dokter.jenis_kelamin ==
                                                          "L"
                                                      ? "Laki-laki"
                                                      : "Perempuan",
                                                ),
                                                DetailCard(
                                                  icon: Ionicons.call_outline,
                                                  label: "Telepon",
                                                  value: dokter.no_hp,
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
                                                          dokter.tanggal_lahir,
                                                        ),
                                                      ),
                                                ),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        bottom: 8.0,
                                                      ),
                                                  child: Row(
                                                    children: [
                                                      Expanded(
                                                        child: ElevatedButton(
                                                          onPressed: () async {
                                                            final result = await Navigator.push(
                                                              context,
                                                              MaterialPageRoute(
                                                                builder:
                                                                    (
                                                                      context,
                                                                    ) => ItemPage(
                                                                      title:
                                                                          "Perbarui Data Dokter",
                                                                      dokter:
                                                                          dokter,
                                                                    ),
                                                              ),
                                                            );
                                                            if (result ==
                                                                true) {
                                                              Navigator.pop(
                                                                context,
                                                                true,
                                                              );
                                                            }
                                                          },
                                                          style: ElevatedButton.styleFrom(
                                                            padding:
                                                                const EdgeInsets.all(
                                                                  12,
                                                                ),
                                                            shape: RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    10,
                                                                  ),
                                                            ),
                                                            backgroundColor:
                                                                Colors
                                                                    .blue[300],
                                                          ),
                                                          child: Text(
                                                            "Edit Data Dokter",
                                                            style: TextStyle(
                                                              color:
                                                                  Colors.white,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      const SizedBox(width: 6),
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
                                                                      await DokterService()
                                                                          .hapus(
                                                                            dokter,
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
                                                          padding:
                                                              const EdgeInsets.all(
                                                                12,
                                                              ),
                                                          minimumSize:
                                                              Size.zero,
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  10,
                                                                ),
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
                                _dataFuture = Future.wait([
                                  DokterService().listData(),
                                  PoliService().listData(),
                                ]);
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
