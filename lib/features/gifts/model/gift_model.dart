import 'package:flutter/material.dart';

class GiftModel {
  const GiftModel({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.icon,
    required this.color,
    required this.merchant,
    this.description = '',
    this.imageUrl,
  });

  final String id;
  final String name;
  final String price;
  final String category;
  final IconData icon;
  final Color color;
  final String merchant;
  final String description;
  final String? imageUrl;

  factory GiftModel.fromJson(Map<String, dynamic> json) {
    final category = (json['category'] ?? 'Other').toString();
    final palette = switch (category.toLowerCase()) {
      'flowers' => (Icons.local_florist_rounded, const Color(0xFFF08A9B)),
      'sweets' => (Icons.cake_rounded, const Color(0xFFA06A50)),
      'books' => (Icons.menu_book_rounded, const Color(0xFF8FB0D6)),
      'keepsakes' => (Icons.photo_rounded, const Color(0xFFE6C770)),
      _ => (Icons.card_giftcard_rounded, const Color(0xFF9B8AC8)),
    };
    final minor = (json['price_minor'] as num?)?.toInt() ?? 0;
    final currency = (json['currency'] ?? 'INR').toString().toUpperCase();
    final amount = (minor / 100).toStringAsFixed(0);
    return GiftModel(
      id: (json['gift_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      price: currency == 'INR' ? '₹$amount' : '$currency $amount',
      category: category,
      icon: palette.$1,
      color: palette.$2,
      merchant: (json['merchant_name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      imageUrl: json['image_url']?.toString(),
    );
  }

  static const categories = ['All', 'Flowers', 'Sweets', 'Books', 'Keepsakes'];
}
