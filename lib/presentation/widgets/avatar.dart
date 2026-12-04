import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/contact.dart';

class ContactAvatar extends StatelessWidget {
  const ContactAvatar({super.key, required this.contact, this.radius = 26});

  final Contact contact;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final color =
        AppColors.categoryColors[contact.colorIndex % AppColors.categoryColors.length];
    return CircleAvatar(
      radius: radius,
      backgroundColor: color.withValues(alpha: 0.2),
      child: Text(
        contact.initials,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: radius * 0.6,
        ),
      ),
    );
  }
}
