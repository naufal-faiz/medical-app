import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';

class CarouselCard extends StatefulWidget {
  const CarouselCard({super.key});

  @override
  State<CarouselCard> createState() => _CarouselCardState();
}

class _CarouselCardState extends State<CarouselCard> {
  @override
  Widget build(BuildContext context) {
    final imageItems = [
      AssetImage("assets/images/Banner_1.png"),
      AssetImage("assets/images/Banner_2.png"),
      AssetImage("assets/images/Banner_3.png"),
    ];

    return CarouselSlider(
      options: CarouselOptions(
        autoPlay: true,
        onPageChanged: (index, reason) => setState(() {}),
        height: 200,
        viewportFraction: 1,
        autoPlayCurve: Curves.fastOutSlowIn,
        autoPlayAnimationDuration: const Duration(milliseconds: 800),
        autoPlayInterval: const Duration(seconds: 6),
        enlargeCenterPage: true,
      ),
      items: List.generate(imageItems.length, (index) {
        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(20),
            // hide image: DecorationImage(image: imageItems[index], fit: BoxFit.cover),
          ),
        );
      }),
    );
  }
}
