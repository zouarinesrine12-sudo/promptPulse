
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/place_model.dart';

class PlacesRepository {
  // Connexion à Firestore
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Référence à la collection des établissements
  CollectionReference get _placesCollection =>
      _firestore.collection('places');

  // 1. Récupérer tous les établissements
  Stream<List<PlaceModel>> getPlaces() {
    return _placesCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return PlaceModel.fromMap(
          doc.id,
          doc.data() as Map<String, dynamic>,
        );
      }).toList();
    });
  }

  // 2. Ajouter un établissement
  Future<void> addPlace(PlaceModel place) async {
    await _placesCollection.doc(place.id).set(place.toMap());
  }

  // 3. Modifier un établissement
  Future<void> updatePlace(PlaceModel place) async {
    await _placesCollection.doc(place.id).update(place.toMap());
  }

  // 4. Supprimer un établissement
  Future<void> deletePlace(String id) async {
    await _placesCollection.doc(id).delete();
  }
}
