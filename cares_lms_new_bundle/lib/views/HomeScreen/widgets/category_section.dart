import 'package:flutter/material.dart';

class CategorySection extends StatelessWidget {
  const CategorySection({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> categories = [
      {"name": "Design", "icon": Icons.palette, "color": Colors.orange},
      {"name": "Coding", "icon": Icons.code, "color": Colors.blue},
      {"name": "Business", "icon": Icons.business_center, "color": Colors.green},
      {"name": "AI", "icon": Icons.psychology, "color": Colors.purple},
    ];

    return Column(
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Categories", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text("See All", style: TextStyle(color: Colors.indigo)),
          ],
        ),
        const SizedBox(height: 15),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 20),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: categories[index]['color'].withOpacity(0.1),
                      child: Icon(categories[index]['icon'], color: categories[index]['color']),
                    ),
                    const SizedBox(height: 5),
                    Text(categories[index]['name'], style: const TextStyle(fontSize: 12)),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
