import 'package:design_poli/models/jadwal_dokter.dart';
import 'package:design_poli/services/jadwal_dokter_service.dart';
import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

class JadwalGrid extends StatefulWidget {
  final String hari;
  const JadwalGrid({super.key, required this.hari});

  @override
  State<JadwalGrid> createState() => _JadwalGridState();
}

class _JadwalGridState extends State<JadwalGrid> {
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
        var data = snapshot.data as List<JadwalDokter>;
        data = data.where((element) => element.hari == widget.hari).toList();
        if (data.isEmpty) {
          return const Center(child: Text("Tidak ada jadwal"));
        }
        return GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.26,
          ),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: data.length,
          itemBuilder: (context, index) {
            final jadwal = data[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10.0, left: 5, right: 5),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      jadwal.nama_poli ?? "",
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3.0),
                      child: Text(
                        jadwal.nama_dokter ?? "",
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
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
                            color: Theme.of(context).primaryColor.withAlpha(20),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            Ionicons.alarm_outline,
                            size: 14,
                            color: jadwal.status_saat_ini == "tidak praktek"
                                ? Colors.red
                                : Colors.green,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: Text(
                            "${_formatTime(jadwal.jam_mulai)} - ${_formatTime(jadwal.jam_selesai)}",
                            style: TextStyle(
                              color: jadwal.status_saat_ini == "tidak praktek"
                                  ? Colors.red
                                  : Colors.green,
                            ),
                            overflow: TextOverflow.ellipsis,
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
                            color: Theme.of(context).primaryColor.withAlpha(20),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            Ionicons.home,
                            size: 14,
                            color: jadwal.status_saat_ini == "tidak praktek"
                                ? Colors.red
                                : Colors.blue,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: Text(
                            jadwal.status_saat_ini == "tidak praktek"
                                ? "Tidak Praktek"
                                : "Praktek",
                            style: TextStyle(
                              color: jadwal.status_saat_ini == "tidak praktek"
                                  ? Colors.red
                                  : Colors.blue,
                            ),
                            overflow: TextOverflow.ellipsis,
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
