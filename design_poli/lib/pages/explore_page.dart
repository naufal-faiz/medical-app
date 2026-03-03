import 'package:design_poli/helpers/user_info.dart';
import 'package:design_poli/widgets/cards/antrian_card.dart';
import 'package:design_poli/widgets/cards/carousel_card.dart';
import 'package:design_poli/widgets/poli_list.dart';
import 'package:design_poli/widgets/widget_item.dart';
import 'package:flutter/material.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  Key _poliListKey = UniqueKey();
  String? _role;

  Future<void> _handleRefresh() async {
    setState(() {
      _poliListKey = UniqueKey();
    });
    await Future.delayed(const Duration(milliseconds: 300));
  }

  Future<void> _getUserRole() async {
    String? userRole = await UserInfo().getRole();
    setState(() {
      _role = userRole;
    });
  }

  @override
  void initState() {
    super.initState();
    _getUserRole();
  }

  @override
  Widget build(BuildContext context) {
    if (_role == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(14),
        children: [
          // Carousel Card
          const CarouselCard(),
          const SizedBox(height: 20),
          if (_role == "admin") ...[
            const Text(
              "Menu",
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
            ),
            const SizedBox(height: 15),
            // Widget Item
            const WidgetItem(),
            const SizedBox(height: 15),
          ],
          const Text(
            "Buat Kunjungan",
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
          ),
          const SizedBox(height: 15),
          // List Poli
          PoliList(key: _poliListKey),
          if (_role == "dokter") ...[
            const SizedBox(height: 15),
            const Text(
              "Perlu Diperiksa",
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
            ),
            const SizedBox(height: 15),
            const AntrianCard(status: "antrian"),
          ],
        ],
      ),
    );
  }
}
