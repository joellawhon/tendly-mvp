import 'package:cloud_firestore/cloud_firestore.dart';

class PlantModel {
  final String plantId;
  final String userId;
  final String species;
  final String commonName;
  final String photoUrl;
  final String location;
  final double confidence;
  final DateTime createdAt;

  PlantModel({
    required this.plantId,
    required this.userId,
    required this.species,
    required this.commonName,
    required this.photoUrl,
    required this.location,
    required this.confidence,
    required this.createdAt,
  });

  factory PlantModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PlantModel(
      plantId: doc.id,
      userId: data['userId'] ?? '',
      species: data['species'] ?? '',
      commonName: data['commonName'] ?? '',
      photoUrl: data['photoUrl'] ?? '',
      location: data['location'] ?? '',
      confidence: (data['identificationConfidence'] ?? 0).toDouble(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }
}
