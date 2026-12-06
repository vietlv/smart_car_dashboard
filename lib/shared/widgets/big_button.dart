import 'package:flutter/material.dart';
import 'package:smart_car_dashboard/core/theme/app_theme.dart';

/// Large touch target for in-car use (min height ~60 dp at scale 1.0).
class BigButton extends StatelessWidget {
  const BigButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.primary = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final s = Responsive.scale(context);
    final size = Size(0, 60 * s);
    final text = TextStyle(fontSize: 17 * s, fontWeight: FontWeight.w600);
    final iconW = Icon(icon, size: 26 * s);
    final labelW = Flexible(
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [iconW, SizedBox(width: 8 * s), labelW],
    );
    return primary
        ? FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(minimumSize: size, textStyle: text),
            child: child,
          )
        : OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(minimumSize: size, textStyle: text),
            child: child,
          );
  }
}
