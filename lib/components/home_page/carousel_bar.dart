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

  final CarouselSliderController carouselController =
      CarouselSliderController();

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
        // Carousel
        CarouselSlider(
          carouselController: carouselController,
          items: images.map((image) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(
                  image,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;

                    return Container(
                      color: Colors.grey.shade100,
                      alignment: Alignment.center,
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppStyle.textPrimary,
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey.shade100,
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: Colors.grey.shade400,
                        size: 30,
                      ),
                    );
                  },
                ),
              ),
            );
          }).toList(),
          options: CarouselOptions(
            height: 180,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 4),
            autoPlayAnimationDuration: const Duration(milliseconds: 900),
            autoPlayCurve: Curves.easeInOutCubic,
            pauseAutoPlayOnTouch: true,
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

        // Animated Indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(images.length, (index) {
            final bool isActive = currentIndex == index;

            return GestureDetector(
              onTap: () {
                carouselController.animateToPage(
                  index,
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeInOutCubic,
                );
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeInOutCubic,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: isActive ? 24 : 7,
                height: 6,
                decoration: BoxDecoration(
                  color: isActive ? AppStyle.textPrimary : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
