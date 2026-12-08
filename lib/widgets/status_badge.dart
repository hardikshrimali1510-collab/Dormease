import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final String text;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.text,
    required this.backgroundColor,
    required this.textColor,
    this.icon,
  });

  factory StatusBadge.forStatus(String statusText) {
    final s = statusText.toLowerCase();
    if (s.contains('approved') || s.contains('verified') || s.contains('confirmed') || s.contains('resolved') || s.contains('active') || s.contains('available')) {
      return StatusBadge(
        text: statusText,
        backgroundColor: Colors.green.shade50,
        textColor: Colors.green.shade800,
        icon: Icons.check_circle_outline,
      );
    } else if (s.contains('pending') || s.contains('verification') || s.contains('in progress') || s.contains('submitted') || s.contains('assigned')) {
      return StatusBadge(
        text: statusText,
        backgroundColor: Colors.amber.shade50,
        textColor: Colors.amber.shade900,
        icon: Icons.hourglass_empty_rounded,
      );
    } else if (s.contains('rejected') || s.contains('failed') || s.contains('cancelled') || s.contains('full')) {
      return StatusBadge(
        text: statusText,
        backgroundColor: Colors.red.shade50,
        textColor: Colors.red.shade800,
        icon: Icons.cancel_outlined,
      );
    } else {
      return StatusBadge(
        text: statusText,
        backgroundColor: Colors.blue.shade50,
        textColor: Colors.blue.shade800,
        icon: Icons.info_outline,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: textColor.withValues(alpha: 0.3), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              color: textColor,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
