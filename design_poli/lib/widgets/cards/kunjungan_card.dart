import 'package:design_poli/helpers/user_info.dart';
import 'package:design_poli/models/kunjungan.dart';
import 'package:design_poli/services/kunjungan_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ionicons/ionicons.dart';

class KunjunganCard extends StatefulWidget {
  final String? status;
  final String? searchQuery;
  final int? poliId;
  final String? date;

  const KunjunganCard({
    super.key,
    this.status,
    this.searchQuery,
    this.poliId,
    this.date,
  });

  @override
  State<KunjunganCard> createState() => _KunjunganCardState();
}

class _KunjunganCardState extends State<KunjunganCard> {
  late Future<List<dynamic>> _dataFuture;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    _dataFuture = Future.wait([
      KunjunganService().listData(),
      UserInfo().getUserID(),
      UserInfo().getRole(),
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
  void didUpdateWidget(covariant KunjunganCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Trigger rebuild jika parameter filter berubah (setState di parent akan memicu build ini)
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
        final userId = snapshot.data![1];
        final userRole = snapshot.data![2];
        if (widget.status != null) {
          if (userRole == "admin") {
            kunjunganList = kunjunganList
                .where((k) => k.status == widget.status)
                .toList();
          } else if (userRole == "pasien") {
            kunjunganList = kunjunganList
                .where(
                  (k) =>
                      k.status == widget.status &&
                      k.pasienId.toString() == userId,
                )
                .toList();
          } else {
            kunjunganList = kunjunganList
                .where(
                  (k) =>
                      k.status == widget.status &&
                      k.dokterId.toString() == userId,
                )
                .toList();
          }
        }

        // Filter berdasarkan Poli
        if (widget.poliId != null) {
          kunjunganList = kunjunganList
              .where((k) => k.poliId == widget.poliId)
              .toList();
        }

        // Filter berdasarkan Tanggal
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

        // Kita filter list final di sini agar bisa akses nama poli/dokter/pasien
        List<Widget> itemWidgets = [];

        for (var kunjungan in kunjunganList) {
          final dynamic kDynamic = kunjungan;
          final String namaPoli = kDynamic.toJson()['nama_poli'] ?? "-";
          final String namaDokter = kDynamic.toJson()['nama_dokter'] ?? "-";
          final String namaPasien = kDynamic.toJson()['nama_pasien'] ?? "-";

          // Filter Search Text (Client Side Logic)
          if (widget.searchQuery != null && widget.searchQuery!.isNotEmpty) {
            final query = widget.searchQuery!.toLowerCase();
            if (!namaPasien.toLowerCase().contains(query) &&
                !namaDokter.toLowerCase().contains(query)) {
              continue;
            }
          }

          itemWidgets.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                width: double.maxFinite,
                height: 150,
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 20,
                ),
                decoration: BoxDecoration(
                  color: kunjungan.status == 'dibatalkan'
                      ? Colors.red[100]
                      : Theme.of(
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
                              color: kunjungan.status == 'dibatalkan'
                                  ? Colors.red[400]
                                  : Theme.of(
                                      context,
                                    ).primaryColor.withValues(alpha: 0.5),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Icon(
                                  Ionicons.calendar,
                                  color: kunjungan.status == 'dibatalkan'
                                      ? Colors.white
                                      : Theme.of(context).primaryColor,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  DateFormat(
                                    "dd-MM-yyyy",
                                  ).format(DateTime.parse(kunjungan.tanggal)),
                                  style: TextStyle(
                                    color: kunjungan.status == 'dibatalkan'
                                        ? Colors.white
                                        : Theme.of(context).primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (kunjungan.status == "antrian") ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                TextButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red[300],
                                    minimumSize: Size.zero,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                      horizontal: 12,
                                    ),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  onPressed: () async {
                                    final result = await showDialog(
                                      context: context,
                                      builder: (context) {
                                        return AlertDialog(
                                          title: const Text("Hapus Pasien"),
                                          content: const Text(
                                            "Menghapus data pasien akan menghapus data yang terhubung dengannya! Yakin ingin menghapus?",
                                          ),
                                          titleTextStyle: TextStyle(
                                            color: Theme.of(
                                              context,
                                            ).primaryColor,
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          contentTextStyle: TextStyle(
                                            color: Theme.of(
                                              context,
                                            ).primaryColor,
                                          ),
                                          actions: [
                                            TextButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    Colors.green[300],
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 14,
                                                      vertical: 8,
                                                    ),
                                                minimumSize: Size.zero,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                              ),
                                              onPressed: () {
                                                Navigator.pop(context);
                                              },
                                              child: Text(
                                                "Kembali",
                                                style: TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            TextButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    Colors.red[300],
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 14,
                                                      vertical: 8,
                                                    ),
                                                minimumSize: Size.zero,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                              ),
                                              onPressed: () async {
                                                await KunjunganService().batal(
                                                  kunjungan,
                                                  kunjungan.id.toString(),
                                                );
                                                if (context.mounted) {
                                                  Navigator.pop(context, true);
                                                }
                                              },
                                              child: Text(
                                                "Hapus",
                                                style: TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                    if (result == true) {
                                      setState(() {
                                        _refreshData();
                                      });
                                    }
                                  },
                                  child: Text(
                                    "Batal",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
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
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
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
