
import 'package:cloud_firestore/cloud_firestore.dart';

class NurseryLogModel {
  final String id;
  final String childId;
  final String type;
  final String description;
  final String createdBy;
  final DateTime createdAt;

  NurseryLogModel({
    required this.id,
    required this.childId,
    required this.type,
    this.description = '',
    required this.createdBy,
    required this.createdAt,
  });

  // Types d'activités possibles
  static const String meal = 'meal';
  static const String sleep = 'sleep';
  static const String diaper = 'diaper';
  static const String activity = 'activity';
  static const String incident = 'incident';

  // Convertir le modèle en Map pour Firestore
  Map<String, dynamic> toMap() {
    return {
      'childId': childId,
      'type': type,
      'description': description,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Créer un modèle à partir d'un document Firestore
  factory NurseryLogModel.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    final dateValue = map['createdAt'];

    DateTime date;

    if (dateValue is Timestamp) {
      date = dateValue.toDate();
    } else if (dateValue is DateTime) {
      date = dateValue;
    } else {
      date = DateTime.now();
    }

    return NurseryLogModel(
      id: id,
      childId: map['childId'] ?? '',
      type: map['type'] ?? '',
      description: map['description'] ?? '',
      createdBy: map['createdBy'] ?? '',
      createdAt: date,
    );
  }
}
