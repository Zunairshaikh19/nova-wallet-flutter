import 'package:flutter/material.dart';

/// Central colour palette for Nova Wallet.
abstract final class AppColors {
  static const background = Color(0xFF0E0F1A);
  static const surface = Color(0xFF181A2A);
  static const surfaceHigh = Color(0xFF22253A);
  static const primary = Color(0xFF7C5CFF);
  static const secondary = Color(0xFF2ED3B7);
  static const accent = Color(0xFFFFB547);
  static const danger = Color(0xFFFF5C7A);
  static const textPrimary = Color(0xFFF4F4FB);
  static const textSecondary = Color(0xFF8E91AB);

  static const cardGradients = <List<Color>>[
    [Color(0xFF7C5CFF), Color(0xFF4B2FD6)],
    [Color(0xFF2ED3B7), Color(0xFF128F8A)],
    [Color(0xFFFF8A65), Color(0xFFE0457B)],
    [Color(0xFF3A3F5C), Color(0xFF1C1F33)],
  ];

  static const categoryColors = <Color>[
    Color(0xFF7C5CFF),
    Color(0xFF2ED3B7),
    Color(0xFFFFB547),
    Color(0xFFFF5C7A),
    Color(0xFF4FA3FF),
    Color(0xFFB37CFF),
  ];
}
