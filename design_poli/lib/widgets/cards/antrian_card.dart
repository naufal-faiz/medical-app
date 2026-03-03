import 'package:design_poli/helpers/user_info.dart';
import 'package:design_poli/models/kunjungan.dart';
import 'package:design_poli/pages/item_page.dart';
import 'package:design_poli/services/kunjungan_service.dart';
import 'package:design_poli/services/pasien_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ionicons/ionicons.dart';

class AntrianCard extends StatefulWidget {
  final String? status;
  final String? searchQuery;
  final int? poliId;
  final String? date;

  const AntrianCard({
    super.key,
    this.status,
    this.searchQuery,
    this.poliId,
    this.date,
  });

  @override
  State<AntrianCard> createState() => _AntrianCardState();
}

class _AntrianCardState extends State<AntrianCard> {
  late Future<List<dynamic>> _dataFuture;

  @override
  void initState() {
    super.initState();
    _dataFuture = Future.wait([
      KunjunganService().listData(),
      UserInfo().getUserID(),
    ]);
  }

  String _formatTime(String time) {
    final parts = time.split(':');
    if (parts.length >= 2) {
      return "${parts[0]}:${parts[1]}";
    }
    return time;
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
        var kunjunganList = snapshot.data![0] as List<Kunjungan>;
        var userId = snapshot.data![1];
        if (widget.status != null) {
          kunjunganList = kunjunganList
              .where(
                (k) =>
                    k.status == widget.status &&
                    k.dokterId.toString() == userId,
              )
              .toList();
        }

        // Filter Poli
        if (widget.poliId != null) {
          kunjunganList = kunjunganList
              .where((k) => k.poliId == widget.poliId)
              .toList();
        }

        // Filter Tanggal
        if (widget.date != null && widget.date!.isNotEmpty) {
          kunjunganList = kunjunganList
              .where(
                (k) =>
                    k.tanggal.length >= 10 &&
                    k.tanggal.substring(0, 10) == widget.date,
              )
              .toList();
        }

        if (kunjunganList.isEmpty) {
          return const Center(child: Text("Belum ada kunjungan"));
        }

        List<Widget> itemWidgets = [];

        for (var kunjungan in kunjunganList) {
          // Menggunakan data yang sudah di-JOIN dari backend
          // Pastikan model Kunjungan sudah diupdate dengan field ini
          // Kami menggunakan dynamic casting sementara jika model belum diupdate di editor ini
          final dynamic kDynamic = kunjungan;
          final String namaPoli = kDynamic.toJson()['nama_poli'] ?? "-";
          final String namaDokter = kDynamic.toJson()['nama_dokter'] ?? "-";
          final String namaPasien = kDynamic.toJson()['nama_pasien'] ?? "-";

          // Filter Search Text (Client Side Logic - Pasien Name only for Dokter usually, but generic here)
          if (widget.searchQuery != null && widget.searchQuery!.isNotEmpty) {
            final query = widget.searchQuery!.toLowerCase();
            if (!namaPasien.toLowerCase().contains(query)) {
              continue;
            }
          }

          itemWidgets.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: kunjungan.status == "antrian"
                    ? () async {
                        // Fetch detail pasien HANYA saat diklik (Lazy Loading)
                        // Ini jauh lebih efisien daripada memuat semua pasien di awal
                        final pasien = await PasienService().getById(
                          kunjungan.pasienId.toString(),
                        );
                        final refresh = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ItemPage(
                              title: "Detail Pasien",
                              pasien: pasien,
                              kunjungan: kunjungan,
                            ),
                          ),
                        );
                        if (refresh == true) {
                          if (mounted) {
                            setState(() {
                              _dataFuture = Future.wait([
                                KunjunganService().listData(),
                                UserInfo().getUserID(),
                              ]);
                            });
                          }
                        }
                      }
                    : () {},
                child: Container(
                  width: double.maxFinite,
                  height: 150,
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 20,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.primaryContainer.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.max,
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
                                namaPasien,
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
                                    Ionicons.home,
                                    color: Colors.blue,
                                    size: 14,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    namaPoli,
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
                                    color: Colors.green,
                                    size: 14,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    namaDokter,
                                    style: TextStyle(
                                      color: Colors.green,
                                      fontSize: 12,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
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
                                    Icons.access_time,
                                    color: Colors.red,
                                    size: 14,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(left: 6),
                                  child: Text(
                                    _formatTime(kunjungan.jam),
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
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
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 3,
                                horizontal: 5,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: Theme.of(
                                  context,
                                ).primaryColor.withValues(alpha: 0.5),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Icon(
                                    Ionicons.calendar,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    DateFormat(
                                      "dd-MM-yyyy",
                                    ).format(DateTime.parse(kunjungan.tanggal)),
                                    style: TextStyle(
                                      color: Theme.of(context).primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          kunjungan.status == "antrian"
                              ? Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10.0,
                                  ),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      color: Colors.blue[300],
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                      horizontal: 12,
                                    ),
                                    child: Text(
                                      kunjungan.nomor_antrian,
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                )
                              : const SizedBox(),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        if (itemWidgets.isEmpty) {
          return const Center(child: Text("Data tidak ditemukan"));
        }

        return Column(children: itemWidgets);
      },
    );
  }
}
