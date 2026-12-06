import 'package:flutter/material.dart';
import 'package:smart_car_dashboard/app/app_scope.dart';
import 'package:smart_car_dashboard/core/theme/app_theme.dart';
import 'package:smart_car_dashboard/features/maps/presentation/maps_screen.dart';
import 'package:smart_car_dashboard/shared/widgets/dash_card.dart';
import 'package:smart_car_dashboard/shared/widgets/launch_feedback.dart';

/// Favorite places (opened in Google Maps) and favorite tracks (played locally).
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Responsive.scale(context);
    final deps = context.deps;
    return Padding(
      padding: EdgeInsets.all(16 * s),
      child: Row(
        children: [
          Expanded(
            child: DashCard(
              title: context.tr('fav_places'),
              icon: Icons.place_rounded,
              child: ListenableBuilder(
                listenable: deps.destinations,
                builder: (context, _) => PlaceList(
                  places: deps.destinations.favorites,
                  emptyKey: 'maps_empty_fav',
                  onRemove: deps.destinations.removeFavorite,
                  onNavigate: (p) async {
                    final r = await deps.maps.navigate(p);
                    if (!context.mounted) return;
                    showLaunchResult(context, r, onInstall: deps.maps.openPlayStore);
                  },
                ),
              ),
            ),
          ),
          SizedBox(width: 14 * s),
          Expanded(
            child: DashCard(
              title: context.tr('fav_music'),
              icon: Icons.favorite_rounded,
              child: ListenableBuilder(
                listenable: deps.audioRepo,
                builder: (context, _) {
                  final favs = deps.audioRepo.favorites;
                  if (favs.isEmpty) {
                    return Center(child: Text(context.tr('music_empty')));
                  }
                  return ListView.builder(
                    itemCount: favs.length,
                    itemBuilder: (context, i) => ListTile(
                      leading: const Icon(Icons.music_note_rounded),
                      title: Text(favs[i].title,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      onTap: () => deps.audioController.playTracks(favs, i),
                      trailing: IconButton(
                        icon: const Icon(Icons.favorite_rounded),
                        onPressed: () => deps.audioRepo.toggleFavorite(favs[i].path),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
