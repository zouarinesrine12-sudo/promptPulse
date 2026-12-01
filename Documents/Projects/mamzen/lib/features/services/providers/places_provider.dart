
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/places_repository.dart';
import '../models/place_model.dart';

// Fournit le repository
final placesRepositoryProvider = Provider<PlacesRepository>((ref) {
  return PlacesRepository();
});

// Fournit la liste des établissements
final placesProvider = StreamProvider<List<PlaceModel>>((ref) {
  final repository = ref.watch(placesRepositoryProvider);

  return repository.getPlaces();
});

