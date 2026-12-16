import 'package:flutter/material.dart';

class DateIdeaModel {
  const DateIdeaModel({
    required this.title, required this.subtitle, required this.category,
    required this.icon, required this.color, required this.description,
  });
  final String title;
  final String subtitle;
  final String category;
  final IconData icon;
  final Color color;
  final String description;

  static const samples = <DateIdeaModel>[
    DateIdeaModel(title: 'Pottery for two', subtitle: 'Workshop · 2 hrs · Sample price', category: 'Workshops', icon: Icons.palette_rounded, color: Color(0xFFD9A07A), description: 'Try a beginner-friendly pottery class and make something together.'),
    DateIdeaModel(title: 'Open-mic night', subtitle: 'Live music · Evening', category: 'Music', icon: Icons.mic_rounded, color: Color(0xFF6C63D9), description: 'Find a relaxed open mic where you can listen, talk and discover local artists.'),
    DateIdeaModel(title: 'Sunset walk and chai', subtitle: 'Outdoor · Free', category: 'Outdoors', icon: Icons.wb_twilight_rounded, color: Color(0xFF6BA58B), description: 'Take a public walking route and stop for chai along the way.'),
    DateIdeaModel(title: 'Bookshop crawl', subtitle: 'Books · 90 mins', category: 'Books', icon: Icons.menu_book_rounded, color: Color(0xFF8B83C8), description: 'Pick a book for each other at two nearby bookshops.'),
  ];
  static const categories = ['All', 'Music', 'Workshops', 'Outdoors', 'Books'];
}
