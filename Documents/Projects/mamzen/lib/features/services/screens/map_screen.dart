
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../providers/places_provider.dart';

class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placesAsync = ref.watch(placesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carte des services'),
        centerTitle: true,
      ),

      body: placesAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),

        error: (error, stackTrace) => Center(
          child: Text('Erreur : $error'),
        ),

        data: (places) {
          // Ignorer les établissements sans coordonnées valides
          final validPlaces = places.where((place) {
            return place.latitude != 0 &&
                place.longitude != 0;
          }).toList();

          return FlutterMap(
            options: const MapOptions(
              initialCenter: LatLng(34.0, 9.0),
              initialZoom: 6,
            ),

            children: [
              // Affichage de la carte OpenStreetMap
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.mamzen',
              ),

              // Affichage des marqueurs
              MarkerLayer(
                markers: validPlaces.map((place) {
                  return Marker(
                    point: LatLng(
                      place.latitude,
                      place.longitude,
                    ),
                    width: 45,
                    height: 45,

                    child: GestureDetector(
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          builder: (context) {
                            return SafeArea(
                              child: ListTile(
                                leading: const Icon(
                                  Icons.local_hospital,
                                  color: Colors.pink,
                                ),
                                title: Text(place.name),
                                subtitle: Text(
                                  '${place.category}\n'
                                  '${place.address}\n'
                                  '${place.phone}',
                                ),
                                isThreeLine: true,
                              ),
                            );
                          },
                        );
                      },

                      child: const Icon(
                        Icons.location_pin,
                        color: Colors.pink,
                        size: 42,
                      ),
                    ),
                  );
                }).toList(),
              ),

              // Attribution obligatoire à OpenStreetMap
              const RichAttributionWidget(
                attributions: [
                  TextSourceAttribution(
                    'OpenStreetMap contributors',
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
