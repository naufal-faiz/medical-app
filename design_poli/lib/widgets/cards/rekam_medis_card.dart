import 'package:design_poli/models/pasien.dart';
import 'package:design_poli/models/rekam_medis.dart';
import 'package:design_poli/services/rekam_medis_service.dart';
import 'package:design_poli/utils/build_section.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ionicons/ionicons.dart';

class RekamMedisCard extends StatefulWidget {
  final Pasien pasien;
  const RekamMedisCard({super.key, required this.pasien});

  @override
  State<RekamMedisCard> createState() => _RekamMedisCardState();
}

class _RekamMedisCardState extends State<RekamMedisCard> {
  late Future<List<RekamMedis>> _rmList;

  @override
  void initState() {
    super.initState();
    _rmList = RekamMedisService().getByPasien(widget.pasien.id.toString());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<RekamMedis>>(
      future: _rmList,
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
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final rm = snapshot.data![index];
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
                              DateFormat(
                                'dd-MM-yyyy',
                              ).format(DateTime.parse(rm.tanggal)),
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
                                  Ionicons.chatbubble_outline,
                                  size: 13,
                                  color: Colors.blue,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 6.0),
                                child: Text(
                                  rm.keluhan,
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
                                  Ionicons.medkit_outline,
                                  size: 12,
                                  color: Colors.red[300],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 6),
                                child: Text(
                                  rm.diagnosa,
                                  style: TextStyle(color: Colors.red[300]),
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
                            Ionicons.medical,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            showModalBottomSheet(
                              context: context,
                              backgroundColor: Colors.white,
                              isScrollControlled: true,
                              showDragHandle: true,
                              builder: (context) {
                                return DraggableScrollableSheet(
                                  initialChildSize: 0.4,
                                  minChildSize: 0.2,
                                  maxChildSize: 1,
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
                                              title: "Rekam Medis Pasien",
                                              children: [
                                                DetailCard(
                                                  icon:
                                                      Ionicons.calendar_outline,
                                                  label: "Tanggal",
                                                  value:
                                                      DateFormat(
                                                        'dd-MM-yyyy',
                                                      ).format(
                                                        DateTime.parse(
                                                          rm.tanggal,
                                                        ),
                                                      ),
                                                ),
                                                DetailCard(
                                                  icon: Ionicons
                                                      .chatbubble_outline,
                                                  label: "Keluhan",
                                                  value: rm.keluhan,
                                                ),
                                                DetailCard(
                                                  icon: Ionicons.medkit_outline,
                                                  label: "Diagnosa",
                                                  value: rm.diagnosa,
                                                ),
                                                DetailCard(
                                                  icon: Ionicons
                                                      .git_network_outline,
                                                  label: "Tindakan",
                                                  value: rm.tindakan,
                                                ),
                                                DetailCard(
                                                  icon:
                                                      Ionicons.bandage_outline,
                                                  label: "Resep",
                                                  value: rm.resep,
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
