
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';

import '../models/place_model.dart';
import '../providers/places_provider.dart';
import 'package:mamzen/features/services/screens/services_map_screen.dart';

class DirectoryScreen extends ConsumerStatefulWidget {
  const DirectoryScreen({super.key});

  @override
  ConsumerState<DirectoryScreen> createState() =>
      _DirectoryScreenState();
}

class _DirectoryScreenState extends ConsumerState<DirectoryScreen> {

  // Recherche
  String searchQuery = '';

  // Filtres
  String selectedCategory = 'Tous';
  String selectedGovernorate = 'Tous';

  bool openOnly = false;

  // GPS
  Position? currentPosition;
  bool isLoadingLocation = false;

  // Les 24 gouvernorats
  final List<String> governorates = [
    'Tous',
    'Tunis',
    'Ariana',
    'Ben Arous',
    'Manouba',
    'Nabeul',
    'Zaghouan',
    'Bizerte',
    'Béja',
    'Jendouba',
    'Le Kef',
    'Siliana',
    'Sousse',
    'Monastir',
    'Mahdia',
    'Sfax',
    'Kairouan',
    'Kasserine',
    'Sidi Bouzid',
    'Gabès',
    'Médenine',
    'Tataouine',
    'Gafsa',
    'Tozeur',
    'Kébili',
  ];

  // CALCUL DISTANCE
  double? calculateDistance(PlaceModel place) {
    if (currentPosition == null) return null;

    if (place.latitude == 0 || place.longitude == 0) {
      return null;
    }

    return Geolocator.distanceBetween(
      currentPosition!.latitude,
      currentPosition!.longitude,
      place.latitude,
      place.longitude,
    );
  }

  // FORMATER DISTANCE
  String formatDistance(double? distance) {
    if (distance == null) {
      return 'Distance indisponible';
    }

    if (distance < 1000) {
      return '${distance.round()} m';
    }

    return '${(distance / 1000).toStringAsFixed(1)} km';
  }

  // APPELER UN ETABLISSEMENT

Future<void> callPlace(String phone) async {
  debugPrint("Numéro reçu : $phone");

  if (phone.trim().isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Aucun numéro disponible pour cet établissement"),
      ),
    );
    return;
  }

  final cleanPhone = phone.replaceAll(
    RegExp(r'[^0-9+]'),
    '',
  );

  final uri = Uri.parse('tel:$cleanPhone');

  try {
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    debugPrint("Résultat ouverture téléphone : $launched");

    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Impossible d'ouvrir le composeur téléphonique"),
        ),
      );
    }
  } catch (e) {
    debugPrint("Erreur appel : $e");

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur : $e")),
      );
    }
  }
}

  // OUVRIR GOOGLE MAPS
  Future<void> openMap(
    double latitude,
    double longitude,
  ) async {
    final Uri uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude',
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      debugPrint('Impossible d’ouvrir Google Maps');
    }
  }

  // RECUPERER POSITION GPS
  Future<void> getCurrentLocation() async {
    try {
      setState(() {
        isLoadingLocation = true;
      });

      bool serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception('Veuillez activer le GPS');
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Autorisation GPS refusée');
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      if (!mounted) return;

      setState(() {
        currentPosition = position;
        isLoadingLocation = false;
      });

    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingLocation = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    getCurrentLocation();
  }

  @override
  Widget build(BuildContext context) {
    final placesAsync = ref.watch(placesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Annuaire des services'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.map),
            tooltip: 'Voir la carte',
            onPressed: () {
              final places =
                  ref.read(placesProvider).asData?.value ?? [];

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ServicesMapScreen(
                    places: places,
                    currentPosition: currentPosition,
                  ),
                ),
              );
            },
          ),
        ],
      ),

      body: placesAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),

        error: (error, stackTrace) => Center(
          child: Text('Erreur : $error'),
        ),

        data: (places) {

          // FILTRAGE DES ETABLISSEMENTS
          final filteredPlaces = places.where((place) {

            final matchesSearch = place.name
                .toLowerCase()
                .contains(searchQuery.toLowerCase());

            final matchesCategory =
                selectedCategory == 'Tous' ||
                place.category.toLowerCase() ==
                    selectedCategory.toLowerCase();

            final matchesGovernorate =
                selectedGovernorate == 'Tous' ||
                place.governorate.toLowerCase() ==
                    selectedGovernorate.toLowerCase();

            final matchesOpen = !openOnly || place.isOpen;

            return matchesSearch &&
                matchesCategory &&
                matchesGovernorate &&
                matchesOpen;

          }).toList();

          // TRI PAR DISTANCE
          if (currentPosition != null) {
            filteredPlaces.sort((a, b) {
              final distanceA = calculateDistance(a);
              final distanceB = calculateDistance(b);

              if (distanceA == null && distanceB == null) {
                return 0;
              }

              if (distanceA == null) return 1;
              if (distanceB == null) return -1;

              return distanceA.compareTo(distanceB);
            });
          }

          return Column(
            children: [

              // RECHERCHE
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Rechercher un établissement...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });
                  },
                ),
              ),

              // FILTRE PAR GOUVERNORAT
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                ),
                child: DropdownButtonFormField<String>(
initialValue: selectedGovernorate,                  decoration: const InputDecoration(
                    labelText: 'Choisir un gouvernorat',
                    prefixIcon: Icon(Icons.location_city),
                    border: OutlineInputBorder(),
                  ),
                  isExpanded: true,
                  items: governorates.map((governorate) {
                    return DropdownMenuItem<String>(
                      value: governorate,
                      child: Text(governorate),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value == null) return;

                    setState(() {
                      selectedGovernorate = value;
                    });
                  },
                ),
              ),

              const SizedBox(height: 12),

              // CHARGEMENT GPS
              if (isLoadingLocation)
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: CircularProgressIndicator(),
                ),

              // FILTRES PAR CATEGORIE
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    'Tous',
                    'Pharmacie',
                    'Médecin',
                    'Clinique',
                    'Laboratoire',
                  ].map((category) {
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
              ),

              // FILTRE OUVERTS
              SwitchListTile(
                title: const Text('Ouverts uniquement'),
                value: openOnly,
                onChanged: (value) {
                  setState(() {
                    openOnly = value;
                  });
                },
              ),

              // NOMBRE DE RESULTATS
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${filteredPlaces.length} établissement(s) trouvé(s)',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              // LISTE
              Expanded(
                child: filteredPlaces.isEmpty
                    ? const Center(
                        child: Text('Aucun établissement trouvé'),
                      )
                    : ListView.builder(
                        itemCount: filteredPlaces.length,
                        itemBuilder: (context, index) {
                          final place = filteredPlaces[index];

                          final distance =
                              calculateDistance(place);

                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: ListTile(
                              leading: const CircleAvatar(
                                child: Icon(Icons.local_hospital),
                              ),

                              title: Text(place.name),

                              subtitle: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(place.category),
                                  Text(place.address),

                                  if (place.governorate.isNotEmpty)
                                    Text(
                                      'Gouvernorat : ${place.governorate}',
                                    ),

                                  const SizedBox(height: 4),

                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on,
                                        size: 16,
                                        color: Colors.pink,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        formatDistance(distance),
                                        style: const TextStyle(
                                          color: Colors.pink,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              isThreeLine: true,

                              trailing: PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'call') {
                                    callPlace(place.phone);
                                  }

                                  if (value == 'map') {
                                    openMap(
                                      place.latitude,
                                      place.longitude,
                                    );
                                  }
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'call',
                                    child: Row(
                                      children: [
                                        Icon(Icons.phone),
                                        SizedBox(width: 8),
                                        Text('Appeler'),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'map',
                                    child: Row(
                                      children: [
                                        Icon(Icons.map),
                                        SizedBox(width: 8),
                                        Text('Itinéraire'),
                                      ],
                                    ),
                                  ),
                                ],
                                child: const Icon(Icons.more_vert),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
