
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/nursery_log_model.dart';

class NurseryRepository {
  final FirebaseFirestore _firestore;

  NurseryRepository({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  // Collection Firestore
  CollectionReference<Map<String, dynamic>> get _logsCollection =>
      _firestore.collection('nursery_logs');

  // Ajouter une activité
  Future<void> addLog(NurseryLogModel log) async {
    final data = log.toMap();

    // Firestore définit lui-même la date exacte d'enregistrement
    data['createdAt'] = FieldValue.serverTimestamp();

    await _logsCollection.add(data);
  }

  // Récupérer les activités d'un enfant en temps réel
  Stream<List<NurseryLogModel>> getLogsForChild(String childId) {
    return _logsCollection
        .where('childId', isEqualTo: childId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return NurseryLogModel.fromMap(
          doc.id,
          doc.data(),
        );
      }).toList();
    });
  }
}
