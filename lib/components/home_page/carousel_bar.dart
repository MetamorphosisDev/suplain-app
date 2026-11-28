import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:suplain_application/styles/style.dart';

class CarouselBar extends StatefulWidget {
  const CarouselBar({super.key});

  @override
  State<CarouselBar> createState() => _CarouselBarState();
}

class _CarouselBarState extends State<CarouselBar> {
  int currentIndex = 0;

  final List<String> images = [
    'https://res.cloudinary.com/epka1kuf/image/upload/v1795804552/suplain-banner-03-grow-your-business.png',
    'https://res.cloudinary.com/epka1kuf/image/upload/v1795804554/suplain-banner-02-connect-with-trusted-suppliers.png',
    'https://res.cloudinary.com/epka1kuf/image/upload/v1795804556/suplain-banner-01-discover-quality-materials.png',
    'https://res.cloudinary.com/epka1kuf/image/upload/v1795804781/suplain-banner-04-connect-with-trusted-suppliers-green-v2.png',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CarouselSlider(
          items: images.map((image) {
            return Padding(
              padding: const EdgeInsetsGeometry.symmetric(horizontal: 6),
              child: ClipRRect(
                borderRadius: BorderRadiusGeometry.circular(20),
                child: Image.network(
                  image,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            );
          }).toList(),
          options: CarouselOptions(
            height: 180,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 3),
            viewportFraction: 1,
            enlargeCenterPage: false,
            onPageChanged: (index, reason) {
              setState(() {
                currentIndex = index;
              });
            },
          ),
        ),

        const SizedBox(height: 14),

        // Indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(images.length, (index) {
            return Padding(
              padding: EdgeInsetsGeometry.symmetric(horizontal: 4),
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: currentIndex == index
                      ? AppStyle.textPrimary.withValues(alpha: 0.8)
                      : Colors.grey.shade300,
                  shape: BoxShape.circle,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
