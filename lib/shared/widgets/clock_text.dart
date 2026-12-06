import 'dart:async';

import 'package:flutter/material.dart';
import 'package:smart_car_dashboard/app/app_scope.dart';
import 'package:smart_car_dashboard/core/theme/app_theme.dart';
import 'package:smart_car_dashboard/core/utils/formatters.dart';

/// Clock + date. Only this widget rebuilds every second.
class ClockText extends StatefulWidget {
  const ClockText({super.key});

  @override
  State<ClockText> createState() => _ClockTextState();
}

class _ClockTextState extends State<ClockText> {
  late DateTime _now = DateTime.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Responsive.scale(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          formatClock(_now),
          style: TextStyle(fontSize: 44 * s, fontWeight: FontWeight.w300, height: 1.0),
        ),
        Text(
          formatDate(_now, context.settings.language),
          style: TextStyle(fontSize: 15 * s),
        ),
      ],
    );
  }
}
