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
    this.productUrl,
    this.currency = 'INR',
  });

  final int id;
  final String name;
  final String price;
  final String category;
  final IconData icon;
  final Color color;
  final String merchant;
  final String description;
  final String? imageUrl;
  final String? productUrl;
  final String currency;

  factory GiftModel.fromJson(Map<String, dynamic> json) {
    final category = (json['category'] ?? 'Gifts').toString();
    final style = _styleFor(category);
    final amount = json['price'];
    final currency = (json['currency'] ?? 'INR').toString();
    final formattedPrice = amount == null
        ? 'Price on merchant site'
        : '${currency == 'INR' ? '₹' : currency + ' '}${amount is num ? amount.toStringAsFixed(amount % 1 == 0 ? 0 : 2) : amount}';
    return GiftModel(
      id: (json['id'] as num).toInt(),
      name: (json['title'] ?? 'Gift').toString(),
      price: formattedPrice,
      category: category,
      icon: style.$1,
      color: style.$2,
      merchant: (json['merchant_name'] ?? 'Partner merchant').toString(),
      description: (json['description'] ?? '').toString(),
      imageUrl: json['image_url']?.toString(),
      productUrl: json['product_url']?.toString(),
      currency: currency,
    );
  }

  static (IconData, Color) _styleFor(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('flower')) return (Icons.local_florist_rounded, const Color(0xFFF08A9B));
    if (lower.contains('sweet') || lower.contains('chocolate')) return (Icons.cake_rounded, const Color(0xFFA06A50));
    if (lower.contains('book')) return (Icons.menu_book_rounded, const Color(0xFF8FB0D6));
    if (lower.contains('keep') || lower.contains('frame')) return (Icons.photo_rounded, const Color(0xFFE6C770));
    return (Icons.card_giftcard_rounded, const Color(0xFFB58ACB));
  }

  static const categories = ['All', 'Flowers', 'Sweets', 'Books', 'Keepsakes'];
}
