import 'package:flutter/material.dart';
import 'package:smart_car_dashboard/core/theme/app_theme.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = Responsive.scale(context);
    return Material(
      color: color.withAlpha(41),
      borderRadius: BorderRadius.circular(24 * s),
      child: InkWell(
        borderRadius: BorderRadius.circular(24 * s),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14 * s, vertical: 10 * s),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20 * s, color: color),
              SizedBox(width: 8 * s),
              Text(
                label,
                style: TextStyle(
                  fontSize: 15 * s,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
