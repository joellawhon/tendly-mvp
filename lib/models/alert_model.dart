import 'package:cloud_firestore/cloud_firestore.dart';

class AlertModel {
  final String alertId;
  final String type;
  final String message;
  final String actionType;
  final bool read;
  final DateTime timestamp;

  AlertModel({
    required this.alertId,
    required this.type,
    required this.message,
    required this.actionType,
    required this.read,
    required this.timestamp,
  });

  factory AlertModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AlertModel(
      alertId: doc.id,
      type: data['type'] ?? '',
      message: data['message'] ?? '',
      actionType: data['actionType'] ?? '',
      read: data['read'] ?? false,
      timestamp: (data['timestamp'] as Timestamp).toDate(),
    );
  }
}