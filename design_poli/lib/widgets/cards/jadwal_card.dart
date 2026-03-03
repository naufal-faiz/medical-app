import 'package:design_poli/models/jadwal_dokter.dart';
import 'package:design_poli/services/jadwal_dokter_service.dart';
import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

class JadwalCard extends StatefulWidget {
  final List<JadwalDokter>? searchResults;
  const JadwalCard({super.key, this.searchResults});

  @override
  State<JadwalCard> createState() => _JadwalCardState();
}

class _JadwalCardState extends State<JadwalCard> {
  late Future<List<JadwalDokter>> _jadwalList;

  @override
  void initState() {
    super.initState();
    _jadwalList = JadwalDokterService().listData();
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
      future: _jadwalList,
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
        var jadwalList = snapshot.data!;
        if (widget.searchResults != null) {
          jadwalList = widget.searchResults!;
        }
        if (jadwalList.isEmpty) {
          return const Center(child: Text("Data Tidak Tersedia"));
        }
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: jadwalList.length,
          itemBuilder: (context, index) {
            final jadwal = jadwalList[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: Container(
                width: double.maxFinite,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primaryContainer.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                jadwal.nama_dokter,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(bottom: 3.0),
                                child: Text(
                                  jadwal.nama_poli,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: Colors.black54,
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
                                      Ionicons.today_outline,
                                      size: 14,
                                      color: Colors.blue,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 6.0),
                                    child: Text(
                                      jadwal.hari,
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
                                      Ionicons.alarm_outline,
                                      size: 14,
                                      color:
                                          jadwal.status_saat_ini ==
                                              "tidak praktek"
                                          ? Colors.red
                                          : Colors.green,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 6),
                                    child: Text(
                                      "${_formatTime(jadwal.jam_mulai)} - ${_formatTime(jadwal.jam_selesai)}",
                                      style: TextStyle(
                                        color:
                                            jadwal.status_saat_ini ==
                                                "tidak praktek"
                                            ? Colors.red
                                            : Colors.green,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(100),
                            color: Colors.white,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                jadwal.status_saat_ini == "tidak praktek"
                                    ? Ionicons.close_circle_outline
                                    : Ionicons.checkmark_circle_outline,
                                color: jadwal.status_saat_ini == "tidak praktek"
                                    ? Colors.red[300]
                                    : Colors.blue[300],
                                size: 12,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                jadwal.status_saat_ini,
                                style: TextStyle(
                                  color:
                                      jadwal.status_saat_ini == "tidak praktek"
                                      ? Colors.red[300]
                                      : Colors.blue[300],
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton(
                          onPressed: () async {
                            showDialog(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  title: const Text("Hapus jadwal"),
                                  content: const Text(
                                    "Yakin ingin menghapus data jadwal dokter?",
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
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green[300],
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 8,
                                        ),
                                        minimumSize: Size.zero,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                      ),
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                      child: Text(
                                        "Kembali",
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                    TextButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red[300],
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 8,
                                        ),
                                        minimumSize: Size.zero,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                      ),
                                      onPressed: () async {
                                        await JadwalDokterService().hapus(
                                          jadwal,
                                        );
                                        setState(() {
                                          _jadwalList = JadwalDokterService()
                                              .listData();
                                        });
                                        Navigator.pop(context);
                                      },
                                      child: Text(
                                        "Hapus",
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red[300],
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(Ionicons.trash_outline, size: 16),
                              const SizedBox(width: 6),
                              const Text("Hapus"),
                            ],
                          ),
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
