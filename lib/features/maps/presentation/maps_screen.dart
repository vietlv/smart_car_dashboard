import 'package:flutter/material.dart';
import 'package:smart_car_dashboard/app/app_scope.dart';
import 'package:smart_car_dashboard/core/errors/launch_result.dart';
import 'package:smart_car_dashboard/core/theme/app_theme.dart';
import 'package:smart_car_dashboard/features/maps/domain/nearby_category.dart';
import 'package:smart_car_dashboard/shared/widgets/big_button.dart';
import 'package:smart_car_dashboard/shared/widgets/dash_card.dart';
import 'package:smart_car_dashboard/shared/widgets/launch_feedback.dart';

/// Launcher for the official Google Maps app. There is no embedded map on purpose.
class MapsScreen extends StatefulWidget {
  const MapsScreen({super.key});

  @override
  State<MapsScreen> createState() => _MapsScreenState();
}

class _MapsScreenState extends State<MapsScreen> {
  final TextEditingController _destination = TextEditingController();

  @override
  void dispose() {
    _destination.dispose();
    super.dispose();
  }

  Future<void> _run(Future<LaunchResult> Function() action,
      {String? rememberDestination}) async {
    final deps = context.deps;
    final saveHistory = context.settings.saveDestinationHistory;
    final result = await action();
    if (result.isSuccess && saveHistory && rememberDestination != null) {
      await deps.destinations.addHistory(rememberDestination);
    }
    if (!mounted) return;
    showLaunchResult(context, result, onInstall: deps.maps.openPlayStore);
  }

  @override
  Widget build(BuildContext context) {
    final s = Responsive.scale(context);
    final deps = context.deps;
    final maps = deps.maps;
    final lang = context.settings.language;

    return Padding(
      padding: EdgeInsets.all(16 * s),
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: DashCard(
              title: context.tr('maps_title'),
              icon: Icons.map_rounded,
              child: ListenableBuilder(
                listenable: maps,
                builder: (context, _) => SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _AvailabilityBanner(
                        checked: maps.hasChecked,
                        installed: maps.isInstalled,
                        installedKey: 'maps_installed',
                        missingKey: 'maps_not_installed',
                        onInstall: maps.openPlayStore,
                      ),
                      SizedBox(height: 12 * s),
                      TextField(
                        controller: _destination,
                        textInputAction: TextInputAction.search,
                        style: TextStyle(fontSize: 18 * s),
                        decoration: InputDecoration(
                          hintText: context.tr('maps_destination_hint'),
                          prefixIcon: const Icon(Icons.place_rounded),
                          border: const OutlineInputBorder(),
                        ),
                        onSubmitted: (v) =>
                            _run(() => maps.search(v), rememberDestination: v),
                      ),
                      SizedBox(height: 12 * s),
                      Row(
                        children: [
                          Expanded(
                            child: BigButton(
                              icon: Icons.search_rounded,
                              label: context.tr('maps_search'),
                              primary: false,
                              onPressed: () => _run(
                                () => maps.search(_destination.text),
                                rememberDestination: _destination.text,
                              ),
                            ),
                          ),
                          SizedBox(width: 10 * s),
                          Expanded(
                            child: BigButton(
                              icon: Icons.directions_rounded,
                              label: context.tr('maps_directions'),
                              primary: false,
                              onPressed: () => _run(
                                () => maps.directions(_destination.text),
                                rememberDestination: _destination.text,
                              ),
                            ),
                          ),
                          SizedBox(width: 10 * s),
                          Expanded(
                            child: BigButton(
                              icon: Icons.navigation_rounded,
                              label: context.tr('maps_navigate'),
                              onPressed: () => _run(
                                () => maps.navigate(_destination.text),
                                rememberDestination: _destination.text,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12 * s),
                      Row(
                        children: [
                          Expanded(
                            child: BigButton(
                              icon: Icons.open_in_new_rounded,
                              label: context.tr('maps_open'),
                              onPressed: () => _run(maps.openMaps),
                            ),
                          ),
                          SizedBox(width: 10 * s),
                          Expanded(
                            child: BigButton(
                              icon: Icons.my_location_rounded,
                              label: context.tr('maps_open_here'),
                              primary: false,
                              onPressed: () => _run(maps.openAtCurrentLocation),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16 * s),
                      Text(context.tr('maps_nearby'),
                          style: TextStyle(
                              fontSize: 16 * s, fontWeight: FontWeight.w600)),
                      SizedBox(height: 8 * s),
                      Wrap(
                        spacing: 10 * s,
                        runSpacing: 10 * s,
                        children: [
                          for (final c in NearbyCategory.values)
                            ActionChip(
                              avatar: Icon(_iconFor(c), size: 22 * s),
                              label: Text(context.tr(c.labelKey),
                                  style: TextStyle(fontSize: 16 * s)),
                              padding: EdgeInsets.all(10 * s),
                              onPressed: () =>
                                  _run(() => maps.searchNearby(c, lang)),
                            ),
                        ],
                      ),
                      SizedBox(height: 12 * s),
                      Text(
                        context.tr('maps_hint_external'),
                        style: TextStyle(fontSize: 13 * s),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 14 * s),
          Expanded(
            flex: 4,
            child: ListenableBuilder(
              listenable: deps.destinations,
              builder: (context, _) {
                final repo = deps.destinations;
                return Column(
                  children: [
                    Expanded(
                      child: DashCard(
                        title: context.tr('maps_favorites'),
                        icon: Icons.favorite_rounded,
                        trailing: IconButton(
                          tooltip: context.tr('maps_add_favorite'),
                          icon: const Icon(Icons.bookmark_add_rounded),
                          onPressed: () => repo.addFavorite(_destination.text),
                        ),
                        child: PlaceList(
                          places: repo.favorites,
                          emptyKey: 'maps_empty_fav',
                          onNavigate: (p) =>
                              _run(() => maps.navigate(p), rememberDestination: p),
                          onRemove: repo.removeFavorite,
                        ),
                      ),
                    ),
                    SizedBox(height: 14 * s),
                    Expanded(
                      child: DashCard(
                        title: context.tr('maps_history'),
                        icon: Icons.history_rounded,
                        trailing: context.settings.saveDestinationHistory
                            ? IconButton(
                                tooltip: context.tr('delete'),
                                icon: const Icon(Icons.delete_sweep_rounded),
                                onPressed: repo.clearHistory,
                              )
                            : null,
                        child: context.settings.saveDestinationHistory
                            ? PlaceList(
                                places: repo.history,
                                emptyKey: 'maps_empty_hist',
                                onNavigate: (p) => _run(() => maps.navigate(p),
                                    rememberDestination: p),
                              )
                            : Center(
                                child: Text(context.tr('maps_history_off'),
                                    textAlign: TextAlign.center),
                              ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  static IconData _iconFor(NearbyCategory c) => switch (c) {
        NearbyCategory.fuel => Icons.local_gas_station_rounded,
        NearbyCategory.restaurant => Icons.restaurant_rounded,
        NearbyCategory.parking => Icons.local_parking_rounded,
        NearbyCategory.evCharging => Icons.ev_station_rounded,
      };
}

class _AvailabilityBanner extends StatelessWidget {
  const _AvailabilityBanner({
    required this.checked,
    required this.installed,
    required this.installedKey,
    required this.missingKey,
    required this.onInstall,
  });

  final bool checked;
  final bool installed;
  final String installedKey;
  final String missingKey;
  final VoidCallback onInstall;

  @override
  Widget build(BuildContext context) {
    if (!checked) return const SizedBox.shrink();
    final color = installed ? AppTheme.good : AppTheme.warn;
    return Row(
      children: [
        Icon(installed ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
            color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(context.tr(installed ? installedKey : missingKey),
              style: TextStyle(color: color, fontWeight: FontWeight.w600)),
        ),
        if (!installed)
          TextButton(onPressed: onInstall, child: Text(context.tr('maps_install'))),
      ],
    );
  }
}

/// Reusable list of place names with a navigate action and optional remove.
class PlaceList extends StatelessWidget {
  const PlaceList({
    super.key,
    required this.places,
    required this.emptyKey,
    required this.onNavigate,
    this.onRemove,
  });

  final List<String> places;
  final String emptyKey;
  final ValueChanged<String> onNavigate;
  final ValueChanged<String>? onRemove;

  @override
  Widget build(BuildContext context) {
    if (places.isEmpty) {
      return Center(child: Text(context.tr(emptyKey), textAlign: TextAlign.center));
    }
    return ListView.builder(
      itemCount: places.length,
      itemBuilder: (context, i) {
        final p = places[i];
        return ListTile(
          leading: const Icon(Icons.place_outlined),
          title: Text(p, maxLines: 1, overflow: TextOverflow.ellipsis),
          onTap: () => onNavigate(p),
          trailing: onRemove == null
              ? const Icon(Icons.navigation_rounded)
              : IconButton(
                  tooltip: context.tr('delete'),
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => onRemove!(p),
                ),
        );
      },
    );
  }
}
