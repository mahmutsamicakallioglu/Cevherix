import 'package:flutter/material.dart';

enum GemType {
  ruby,
  sapphire,
  emerald,
  amber,
  amethyst,
}

extension GemTypeInfo on GemType {
  String get label {
    switch (this) {
      case GemType.ruby:
        return 'Yakut';
      case GemType.sapphire:
        return 'Safir';
      case GemType.emerald:
        return 'Zümrüt';
      case GemType.amber:
        return 'Kehribar';
      case GemType.amethyst:
        return 'Ametist';
    }
  }

  Color get color {
    switch (this) {
      case GemType.ruby:
        return const Color(0xFFE53935);
      case GemType.sapphire:
        return const Color(0xFF1E88E5);
      case GemType.emerald:
        return const Color(0xFF43A047);
      case GemType.amber:
        return const Color(0xFFFB8C00);
      case GemType.amethyst:
        return const Color(0xFF8E24AA);
    }
  }

  Color get lightColor {
    switch (this) {
      case GemType.ruby:
        return const Color(0xFFFFCDD2);
      case GemType.sapphire:
        return const Color(0xFFBBDEFB);
      case GemType.emerald:
        return const Color(0xFFC8E6C9);
      case GemType.amber:
        return const Color(0xFFFFE0B2);
      case GemType.amethyst:
        return const Color(0xFFE1BEE7);
    }
  }

  IconData get icon {
    switch (this) {
      case GemType.ruby:
        return Icons.favorite;
      case GemType.sapphire:
        return Icons.diamond;
      case GemType.emerald:
        return Icons.hexagon;
      case GemType.amber:
        return Icons.star;
      case GemType.amethyst:
        return Icons.auto_awesome;
    }
  }
}