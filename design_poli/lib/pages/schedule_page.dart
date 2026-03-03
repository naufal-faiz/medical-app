import 'package:design_poli/widgets/jadwal_grid.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  int _activeIndex = 0;

  String get _currentHari {
    const days = {
      0: "Senin",
      1: "Selasa",
      2: "Rabu",
      3: "Kamis",
      4: "Jumat",
      5: "Sabtu",
    };
    return days[_activeIndex] ?? "Senin";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CupertinoSlidingSegmentedControl(
            backgroundColor: Theme.of(
              context,
            ).colorScheme.primaryContainer.withValues(alpha: 0.8),
            padding: const EdgeInsets.all(5),
            groupValue: _activeIndex,
            thumbColor: Theme.of(context).primaryColor.withValues(alpha: 0.8),
            children: {
              0: Text(
                "Senin",
                style: TextStyle(
                  color: _activeIndex == 0 ? Colors.white : null,
                ),
              ),
              1: Text(
                "Selasa",
                style: TextStyle(
                  color: _activeIndex == 1 ? Colors.white : null,
                ),
              ),
              2: Text(
                "Rabu",
                style: TextStyle(
                  color: _activeIndex == 2 ? Colors.white : null,
                ),
              ),
              3: Text(
                "Kamis",
                style: TextStyle(
                  color: _activeIndex == 3 ? Colors.white : null,
                ),
              ),
              4: Text(
                "Jumat",
                style: TextStyle(
                  color: _activeIndex == 4 ? Colors.white : null,
                ),
              ),
              5: Text(
                "Sabtu",
                style: TextStyle(
                  color: _activeIndex == 5 ? Colors.white : null,
                ),
              ),
            },
            onValueChanged: (value) {
              setState(() {
                _activeIndex = value!;
              });
            },
          ),
          const SizedBox(height: 20),
          JadwalGrid(hari: _currentHari),
        ],
      ),
    );
  }
}
