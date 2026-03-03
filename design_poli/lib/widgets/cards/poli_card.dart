import 'package:design_poli/models/poli.dart';
import 'package:design_poli/pages/item_page.dart';
import 'package:design_poli/services/poli_service.dart';
import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

class PoliCard extends StatefulWidget {
  final List<Poli>? searchResults;
  const PoliCard({super.key, this.searchResults});

  @override
  State<PoliCard> createState() => _PoliCardState();
}

class _PoliCardState extends State<PoliCard> {
  late Future<List<Poli>> _poliData;

  @override
  void initState() {
    super.initState();
    _poliData = PoliService().listData();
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
        if (widget.searchResults != null) {
          data = widget.searchResults!;
        }
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: data.length,
          itemBuilder: (context, index) {
            final poli = data[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: Container(
                width: double.maxFinite,
                height: 110,
                padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primaryContainer.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      poli.nama_poli,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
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
                            color: Theme.of(context).primaryColor.withAlpha(20),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            Ionicons.home,
                            color: poli.status == "aktif"
                                ? Colors.blue
                                : Colors.red,
                            size: 12,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: Text(
                            poli.status == "aktif" ? "Buka" : "Tutup",
                            style: TextStyle(
                              color: poli.status == "aktif"
                                  ? Colors.blue
                                  : Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ItemPage(
                                  title: "Perbarui Data Poli",
                                  poli: poli,
                                ),
                              ),
                            );
                            if (result == true) {
                              setState(() {
                                _poliData = PoliService().listData();
                              });
                            }
                          },
                          icon: const Icon(
                            Ionicons.pencil,
                            size: 14,
                            color: Colors.white,
                          ),
                          label: const Text(
                            "Edit",
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue[300],
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        ElevatedButton.icon(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  title: const Text("Hapus Poli"),
                                  content: const Text(
                                    "Menghapus poli akan menghapus data yang terhubung dengannya! Yakin ingin menghapus?",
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
                                        await PoliService().hapus(poli);
                                        setState(() {
                                          _poliData = PoliService().listData();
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
                          icon: const Icon(
                            Ionicons.trash,
                            size: 14,
                            color: Colors.white,
                          ),
                          label: const Text(
                            "Hapus",
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red[300],
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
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
