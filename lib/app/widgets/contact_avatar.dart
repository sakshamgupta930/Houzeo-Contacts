import 'package:flutter/material.dart';

class ContactAvatar extends StatelessWidget {
  final String name;
  final double radius;
  final String? heroTag;
  final double fontSize;

  const ContactAvatar({
    super.key,
    required this.name,
    this.radius = 20,
    this.heroTag,
    this.fontSize = 16,
  });

  static Color getAvatarColor(String name) {
    final List<Color> colors = [
      const Color(0xFFE8F0FE), // Light Blue
      const Color(0xFFFCE8E6), // Light Red
      const Color(0xFFE6F4EA), // Light Green
      const Color(0xFFFEF7E0), // Light Yellow
      const Color(0xFFF3E8FD), // Light Purple
      const Color(0xFFE4F7FB), // Light Cyan
      const Color(0xFFFFEFE2), // Light Orange
    ];
    if (name.isEmpty) return colors[0];
    final int hash = name.codeUnits.fold(0, (prev, element) => prev + element);
    return colors[hash % colors.length];
  }

  static Color getTextColor(Color avatarColor) {
    final double luminance = avatarColor.computeLuminance();
    return luminance > 0.5 ? const Color(0xFF1A73E8) : Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = getAvatarColor(name);
    final textColor = getTextColor(bgColor);
    final String initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    final avatar = CircleAvatar(
      radius: radius,
      backgroundColor: bgColor,
      child: Text(
        initial,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: fontSize,
        ),
      ),
    );

    if (heroTag != null) {
      return Hero(
        tag: heroTag!,
        child: Material(
          type: MaterialType.transparency,
          child: avatar,
        ),
      );
    }

    return avatar;
  }
}
