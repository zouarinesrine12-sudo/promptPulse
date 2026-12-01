
import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/place_model.dart';

class ServicesMapScreen extends StatefulWidget {
  final List<PlaceModel> places;
  final Position? currentPosition;

  const ServicesMapScreen({
    super.key,
    required this.places,
    required this.currentPosition,
  });

  @override
  State<ServicesMapScreen> createState() =>
      _ServicesMapScreenState();
}

class _ServicesMapScreenState extends State<ServicesMapScreen> {

  // =====================================
  // VARIABLES
  // =====================================

  String selectedCategory = 'Tous';

  final MapController mapController = MapController();

  // =====================================
  // 1. ICONES SELON LA CATEGORIE
  // =====================================

  IconData getPlaceIcon(String category) {
    switch (category.toLowerCase()) {
      case 'pharmacie':
        return Icons.local_pharmacy;

      case 'médecin':
      case 'medecin':
        return Icons.medical_services;

      case 'clinique':
        return Icons.local_hospital;

      default:
        return Icons.location_on;
    }
  }

  // =====================================
  // 2. COULEURS SELON LA CATEGORIE
  // =====================================

  Color getPlaceColor(String category) {
    switch (category.toLowerCase()) {
      case 'pharmacie':
        return Colors.pink;

      case 'médecin':
      case 'medecin':
        return Colors.teal;

      case 'clinique':
        return Colors.blue;

      default:
        return Colors.grey;
    }
  }

  // =====================================
  // 3. FILTRES PAR CATEGORIE
  // =====================================

  Widget buildCategoryFilters() {
    final categories = [
      'Tous',
      'Pharmacie',
      'Médecin',
      'Clinique',
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: categories.map((category) {
          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 5,
            ),
            child: ChoiceChip(
              label: Text(category),
              selected: selectedCategory == category,
              onSelected: (selected) {
                setState(() {
                  selectedCategory = category;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  // =====================================
  // 4. CALCULER LA DISTANCE
  // =====================================

  double? calculateDistance(PlaceModel place) {
    if (widget.currentPosition == null) {
      return null;
    }

    if (place.latitude == 0 || place.longitude == 0) {
      return null;
    }

    return Geolocator.distanceBetween(
      widget.currentPosition!.latitude,
      widget.currentPosition!.longitude,
      place.latitude,
      place.longitude,
    );
  }

  // =====================================
  // 5. FORMATER LA DISTANCE
  // =====================================

  String formatDistance(double? distance) {
    if (distance == null) {
      return 'Distance indisponible';
    }

    if (distance < 1000) {
      return '${distance.round()} m';
    }

    return '${(distance / 1000).toStringAsFixed(1)} km';
  }

  // =====================================
  // 6. APPELER UN ETABLISSEMENT
  // =====================================

  Future<void> callPlace(String phone) async {
    if (phone.trim().isEmpty) {
      return;
    }

    final uri = Uri(
      scheme: 'tel',
      path: phone,
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de lancer l’appel'),
        ),
      );
    }
  }

  // =====================================
  // 7. OUVRIR GOOGLE MAPS
  // =====================================

  Future<void> openDirections(
    double latitude,
    double longitude,
  ) async {
    if (latitude == 0 || longitude == 0) {
      return;
    }

    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude',
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d’ouvrir Google Maps'),
        ),
      );
    }
  }

  // =====================================
  // 8. RECENTRER LA CARTE SUR L'UTILISATEUR
  // =====================================

  void centerOnUser() {
    if (widget.currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Position GPS indisponible'),
        ),
      );
      return;
    }

    final userPosition = LatLng(
      widget.currentPosition!.latitude,
      widget.currentPosition!.longitude,
    );

    mapController.move(userPosition, 15);
  }

  // =====================================
  // 9. AFFICHER LA FICHE D'UN ETABLISSEMENT
  // =====================================

  void showPlaceDetails(PlaceModel place) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Nom
              Text(
                place.name,
                style: Theme.of(context).textTheme.titleLarge,
              ),

              const SizedBox(height: 12),

              // Catégorie
              Row(
                children: [
                  Icon(
                    getPlaceIcon(place.category),
                    color: getPlaceColor(place.category),
                  ),
                  const SizedBox(width: 8),
                  Text(place.category),
                ],
              ),

              const SizedBox(height: 8),

              // Adresse
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.location_on),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(place.address),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Téléphone
              Row(
                children: [
                  const Icon(Icons.phone),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      place.phone.isEmpty
                          ? 'Téléphone indisponible'
                          : place.phone,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Distance
              Row(
                children: [
                  const Icon(
                    Icons.near_me,
                    color: Colors.pink,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatDistance(calculateDistance(place)),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Bouton Appeler
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: place.phone.trim().isEmpty
                      ? null
                      : () {
                          callPlace(place.phone);
                        },
                  icon: const Icon(Icons.phone),
                  label: const Text('Appeler'),
                ),
              ),

              const SizedBox(height: 10),

              // Bouton Itinéraire
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed:
                      place.latitude == 0 || place.longitude == 0
                          ? null
                          : () {
                              openDirections(
                                place.latitude,
                                place.longitude,
                              );
                            },
                  icon: const Icon(Icons.directions),
                  label: const Text('Itinéraire'),
                ),
              ),

              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  // =====================================
  // 10. AFFICHAGE PRINCIPAL
  // =====================================

  @override
  Widget build(BuildContext context) {

    // Position centrale de la carte
    final center = widget.currentPosition != null
        ? LatLng(
            widget.currentPosition!.latitude,
            widget.currentPosition!.longitude,
          )
        : const LatLng(35.8256, 10.63699);

    // Filtrage des établissements
    final filteredPlaces = widget.places.where((place) {
      if (selectedCategory == 'Tous') {
        return true;
      }

      return place.category.toLowerCase() ==
          selectedCategory.toLowerCase();
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carte des services'),
        centerTitle: true,
      ),

      body: Column(
        children: [

          // FILTRES
          Padding(
            padding: const EdgeInsets.all(12),
            child: buildCategoryFilters(),
          ),

          // CARTE
          Expanded(
            child: FlutterMap(
              mapController: mapController,

              options: MapOptions(
                initialCenter: center,
                initialZoom: 13,
              ),

              children: [

                // Fond OpenStreetMap
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.mamzen.app',
                ),

                // POSITION GPS UTILISATEUR
                if (widget.currentPosition != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: center,
                        width: 45,
                        height: 45,
                        child: const Icon(
                          Icons.my_location,
                          color: Colors.blue,
                          size: 35,
                        ),
                      ),
                    ],
                  ),

                // MARQUEURS DES ETABLISSEMENTS
                MarkerLayer(
                  markers: filteredPlaces
                      .where((place) =>
                          place.latitude != 0 &&
                          place.longitude != 0)
                      .map((place) {

                    return Marker(
                      point: LatLng(
                        place.latitude,
                        place.longitude,
                      ),
                      width: 45,
                      height: 45,

                      child: GestureDetector(
                        onTap: () {
                          showPlaceDetails(place);
                        },

                        child: Icon(
                          getPlaceIcon(place.category),
                          color: getPlaceColor(place.category),
                          size: 40,
                        ),
                      ),
                    );
                  }).toList(),
                ),

                // ATTRIBUTION OPENSTREETMAP
                RichAttributionWidget(
                  attributions: [
                    TextSourceAttribution(
                      '© OpenStreetMap contributors',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),

      // BOUTON RECENTRER GPS
      floatingActionButton: FloatingActionButton(
        onPressed: centerOnUser,
        tooltip: 'Revenir à ma position',
        child: const Icon(Icons.my_location),
      ),
    );
  }
}
