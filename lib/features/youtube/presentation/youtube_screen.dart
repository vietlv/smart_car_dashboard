import 'package:flutter/material.dart';
import 'package:smart_car_dashboard/app/app_scope.dart';
import 'package:smart_car_dashboard/core/errors/launch_result.dart';
import 'package:smart_car_dashboard/core/theme/app_theme.dart';
import 'package:smart_car_dashboard/shared/widgets/big_button.dart';
import 'package:smart_car_dashboard/shared/widgets/dash_card.dart';
import 'package:smart_car_dashboard/shared/widgets/launch_feedback.dart';
import 'package:smart_car_dashboard/shared/widgets/parking_dialog.dart';

/// Launcher for the official YouTube app. Locked while the vehicle is in Driving Mode.
class YouTubeScreen extends StatefulWidget {
  const YouTubeScreen({super.key});

  @override
  State<YouTubeScreen> createState() => _YouTubeScreenState();
}

class _YouTubeScreenState extends State<YouTubeScreen> {
  final TextEditingController _search = TextEditingController();
  final TextEditingController _video = TextEditingController();
  final TextEditingController _playlist = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    _video.dispose();
    _playlist.dispose();
    super.dispose();
  }

  Future<void> _run(Future<LaunchResult> Function() action) async {
    final yt = context.deps.youtube;
    final result = await action();
    if (!mounted) return;
    showLaunchResult(context, result, onInstall: yt.openPlayStore);
  }

  @override
  Widget build(BuildContext context) {
    final s = Responsive.scale(context);
    final deps = context.deps;
    final yt = deps.youtube;

    return Padding(
      padding: EdgeInsets.all(16 * s),
      child: ListenableBuilder(
        listenable: Listenable.merge([deps.drivingMode, yt]),
        builder: (context, _) {
          final parking = deps.drivingMode.isParking;
          return DashCard(
            title: context.tr('yt_title'),
            icon: Icons.smart_display_rounded,
            trailing: parking
                ? TextButton.icon(
                    onPressed: deps.drivingMode.backToDriving,
                    icon: const Icon(Icons.directions_car_rounded),
                    label: Text(context.tr('park_back_driving')),
                  )
                : null,
            child: parking ? _unlocked(context, s) : _locked(context, s),
          );
        },
      ),
    );
  }

  Widget _locked(BuildContext context, double s) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_rounded, size: 72 * s, color: AppTheme.warn),
          SizedBox(height: 12 * s),
          Text(context.tr('yt_locked'),
              style: TextStyle(fontSize: 24 * s, fontWeight: FontWeight.w600)),
          SizedBox(height: 8 * s),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 560 * s),
            child: Text(context.tr('yt_locked_desc'),
                textAlign: TextAlign.center, style: TextStyle(fontSize: 16 * s)),
          ),
          SizedBox(height: 20 * s),
          BigButton(
            icon: Icons.local_parking_rounded,
            label: context.tr('yt_enable_parking'),
            onPressed: () => requestParkingMode(context),
          ),
        ],
      ),
    );
  }

  Widget _unlocked(BuildContext context, double s) {
    final yt = context.deps.youtube;
    Widget field(TextEditingController c, String hintKey, IconData icon,
        String buttonKey, Future<LaunchResult> Function(String) action) {
      return Row(
        children: [
          Expanded(
            child: TextField(
              controller: c,
              style: TextStyle(fontSize: 17 * s),
              decoration: InputDecoration(
                hintText: context.tr(hintKey),
                prefixIcon: Icon(icon),
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (v) => _run(() => action(v)),
            ),
          ),
          SizedBox(width: 10 * s),
          BigButton(
            icon: Icons.play_arrow_rounded,
            label: context.tr(buttonKey),
            primary: false,
            onPressed: () => _run(() => action(c.text)),
          ),
        ],
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (yt.hasChecked && !yt.isInstalled)
            Padding(
              padding: EdgeInsets.only(bottom: 12 * s),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: AppTheme.warn),
                  const SizedBox(width: 8),
                  Expanded(child: Text(context.tr('yt_not_installed'))),
                  TextButton(
                    onPressed: yt.openPlayStore,
                    child: Text(context.tr('maps_install')),
                  ),
                ],
              ),
            ),
          BigButton(
            icon: Icons.play_circle_fill_rounded,
            label: context.tr('yt_open'),
            onPressed: () => _run(yt.open),
          ),
          SizedBox(height: 14 * s),
          field(_search, 'yt_search_hint', Icons.search_rounded, 'yt_search', yt.search),
          SizedBox(height: 14 * s),
          field(_video, 'yt_video_hint', Icons.link_rounded, 'yt_video', yt.openVideo),
          SizedBox(height: 14 * s),
          field(_playlist, 'yt_playlist_hint', Icons.playlist_play_rounded,
              'yt_playlist', yt.openPlaylist),
          SizedBox(height: 16 * s),
          Text(context.tr('yt_note'), style: TextStyle(fontSize: 13 * s)),
        ],
      ),
    );
  }
}
