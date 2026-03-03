import 'package:design_poli/pages/item_page.dart';
import 'package:flutter/material.dart';

class WidgetItem extends StatelessWidget {
  const WidgetItem({super.key});

  @override
  Widget build(BuildContext context) {
    List<CustomIcon> customIcons = [
      CustomIcon(icon: "assets/images/poli.png", name: "Poli"),
      CustomIcon(icon: "assets/images/pasien.png", name: "Pasien"),
      CustomIcon(icon: "assets/images/dokter.png", name: "Dokter"),
      CustomIcon(icon: "assets/images/jadwal.png", name: "Jadwal"),
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(customIcons.length, (index) {
        return Column(
          children: [
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ItemPage(title: customIcons[index].name),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(90),
              child: Container(
                width: 60,
                height: 60,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(
                    context,
                  ).colorScheme.primaryContainer.withValues(alpha: 0.8),
                ),
                child: Image.asset(customIcons[index].icon),
              ),
            ),
            SizedBox(height: 6),
            Text(customIcons[index].name),
          ],
        );
      }),
    );
  }
}

class CustomIcon {
  final String icon;
  final String name;

  CustomIcon({required this.icon, required this.name});
}
