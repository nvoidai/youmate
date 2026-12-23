import 'package:flutter/material.dart';

class DateIdeaModel {
  const DateIdeaModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.icon,
    required this.color,
    required this.description,
    this.durationMinutes,
    this.priceLevel,
    this.indoor,
  });

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final IconData icon;
  final Color color;
  final String description;
  final int? durationMinutes;
  final String? priceLevel;
  final bool? indoor;

  factory DateIdeaModel.fromJson(Map<String, dynamic> json) {
    final category = (json['category'] ?? 'Other').toString();
    final iconKey = (json['icon_key'] ?? '').toString().toLowerCase();
    final visual = switch (iconKey) {
      'mic' || 'music' => (Icons.mic_rounded, const Color(0xFF6C63D9)),
      'palette' || 'gallery' => (Icons.palette_rounded, const Color(0xFFD9A07A)),
      'sunset' || 'park' => (Icons.wb_twilight_rounded, const Color(0xFF6BA58B)),
      'book' => (Icons.menu_book_rounded, const Color(0xFF8B83C8)),
      'coffee' => (Icons.local_cafe_rounded, const Color(0xFFA06A50)),
      _ => (Icons.auto_awesome_rounded, const Color(0xFF8B83C8)),
    };
    final duration = (json['duration_minutes'] as num?)?.toInt();
    final price = (json['price_level'] ?? 'varies').toString();
    final subtitleParts = <String>[category];
    if (duration != null) subtitleParts.add('$duration mins');
    if (price == 'free') {
      subtitleParts.add('Free');
    } else if (price != 'varies') {
      subtitleParts.add(price);
    }
    final subtitle = subtitleParts.join(' · ');
    return DateIdeaModel(
      id: (json['idea_id'] ?? json['id'] ?? '').toString(),
      title: (json['name'] ?? '').toString(),
      subtitle: subtitle,
      category: category,
      icon: visual.$1,
      color: visual.$2,
      description: (json['description'] ?? '').toString(),
      durationMinutes: duration,
      priceLevel: price,
      indoor: json['indoor'] as bool?,
    );
  }

  static const categories = ['All', 'Music', 'Workshops', 'Outdoors', 'Books'];
}
