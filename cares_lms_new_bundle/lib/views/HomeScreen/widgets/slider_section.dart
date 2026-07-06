import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';

class SliderSection extends StatelessWidget {
  const SliderSection({super.key});

  @override
  Widget build(BuildContext context) {
    return CarouselSlider(
      options: CarouselOptions(
        height: 180,
        autoPlay: true,
        enlargeCenterPage: true,
        viewportFraction: 0.9,
      ),
      items: [1, 2, 3].map((i) {
        return Container(
          width: MediaQuery.of(context).size.width,
          margin: const EdgeInsets.symmetric(horizontal: 5.0),
          decoration: BoxDecoration(
            color: Colors.indigo,
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(colors: [Colors.indigo, Colors.indigoAccent]),
          ),
          child: Center(
            child: Text('Special Offer $i', style: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        );
      }).toList(),
    );
  }
}
