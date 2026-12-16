import 'package:flutter/material.dart';

class GiftModel {
  const GiftModel({
    required this.name, required this.price, required this.category,
    required this.icon, required this.color, required this.merchant,
  });
  final String name;
  final String price;
  final String category;
  final IconData icon;
  final Color color;
  final String merchant;

  static const samples = <GiftModel>[
    GiftModel(name: 'Rose bouquet', price: '₹899', category: 'Flowers', icon: Icons.local_florist_rounded, color: Color(0xFFF08A9B), merchant: 'Sample Florist'),
    GiftModel(name: 'Chocolate box', price: '₹649', category: 'Sweets', icon: Icons.cake_rounded, color: Color(0xFFA06A50), merchant: 'Cocoa House'),
    GiftModel(name: 'Paperback set', price: '₹799', category: 'Books', icon: Icons.menu_book_rounded, color: Color(0xFF8FB0D6), merchant: 'Page & Pour'),
    GiftModel(name: 'Custom frame', price: '₹1,199', category: 'Keepsakes', icon: Icons.photo_rounded, color: Color(0xFFE6C770), merchant: 'Made For You'),
  ];
  static const categories = ['All', 'Flowers', 'Sweets', 'Books', 'Keepsakes'];
}
