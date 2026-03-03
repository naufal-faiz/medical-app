import 'package:design_poli/helpers/user_info.dart';
import 'package:design_poli/models/poli.dart';
import 'package:design_poli/pages/item_page.dart';
import 'package:design_poli/services/dokter_service.dart';
import 'package:design_poli/services/poli_service.dart';
import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

class PoliList extends StatefulWidget {
  const PoliList({super.key});

  @override
  State<PoliList> createState() => _PoliListState();
}

class _PoliListState extends State<PoliList> {
  late Future<List<Poli>> _poliData;

  Future<List<Poli>> _getPolis() async {
    final role = await UserInfo().getRole();
    final polis = await PoliService().listData();

    if (role == 'dokter') {
      final userId = await UserInfo().getUserID();
      final dokters = await DokterService().listData();
      try {
        // Cari data dokter yang sedang login untuk mendapatkan poliId-nya
        final dokter = dokters.firstWhere((d) => d.id.toString() == userId);
        // Filter poli yang sesuai dengan poliId dokter
        return polis.where((p) => p.id == dokter.poli_id).toList();
      } catch (e) {
        return [];
      }
    }
    return polis;
  }

  @override
  void initState() {
    super.initState();
    _poliData = _getPolis();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Poli>>(
      future: _poliData,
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
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: data.length,
          itemBuilder: (context, index) {
            final poli = data[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          poli.nama_poli,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 3,
                                horizontal: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black12,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Icon(
                                Ionicons.home,
                                size: 14,
                                color: poli.status == "aktif"
                                    ? Colors.blue
                                    : Colors.red,
                              ),
                            ),
                            const SizedBox(width: 6),
                            poli.status == "aktif"
                                ? const Text(
                                    "Buka",
                                    style: TextStyle(
                                      color: Colors.green,
                                      fontSize: 12,
                                    ),
                                  )
                                : const Text(
                                    "Tutup",
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  ),
                          ],
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: poli.status == "aktif"
                          ? () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ItemPage(
                                    title: "Buat Kunjungan",
                                    poli: poli,
                                  ),
                                ),
                              );
                            }
                          : () {},
                      style: poli.status == "aktif"
                          ? ElevatedButton.styleFrom(
                              backgroundColor: Colors.green[300],
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                            )
                          : ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              backgroundColor: Colors.grey,
                            ),
                      child: Text(
                        "Buat Kunjungan",
                        style: TextStyle(fontSize: 12, color: Colors.white),
                      ),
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
