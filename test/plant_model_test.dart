import 'package:flutter_test/flutter_test.dart';
import 'package:smart_garden_coach/models/plant_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Tests to validate PlantModel implementation against requirements
void main() {
  group('PlantModel Requirements Validation', () {
    test('should have all required properties according to requirements', () {
      // Create a mock Firestore document
      final mockData = {
        'userId': 'test-user-123',
        'species': 'Rosa rubiginosa',
        'commonName': 'Sweet Briar Rose',
        'photoUrl': 'https://example.com/photo.jpg',
        'location': 'Front Garden',
        'identificationConfidence': 0.85,
        'createdAt': Timestamp.fromDate(DateTime.now()),
      };

      // Create mock DocumentSnapshot
      final mockDoc = MockDocumentSnapshot('plant-123', mockData);
      
      // Test PlantModel creation from Firestore
      final plant = PlantModel.fromFirestore(mockDoc);
      
      // Validate all required properties exist
      expect(plant.plantId, equals('plant-123'),
          reason: 'PlantModel should have plantId property');
      expect(plant.userId, equals('test-user-123'),
          reason: 'PlantModel should have userId property');
      expect(plant.species, equals('Rosa rubiginosa'),
          reason: 'PlantModel should have species property');
      expect(plant.commonName, equals('Sweet Briar Rose'),
          reason: 'PlantModel should have commonName property');
      expect(plant.photoUrl, equals('https://example.com/photo.jpg'),
          reason: 'PlantModel should have photoUrl property');
      expect(plant.location, equals('Front Garden'),
          reason: 'PlantModel should have location property');
      expect(plant.confidence, equals(0.85),
          reason: 'PlantModel should have confidence property');
      expect(plant.createdAt, isA<DateTime>(),
          reason: 'PlantModel should have createdAt property');
    });

    test('should handle missing or null data gracefully', () {
      // Test with minimal data
      final mockData = <String, dynamic>{
        'createdAt': Timestamp.fromDate(DateTime.now()),
      };
      
      final mockDoc = MockDocumentSnapshot('plant-456', mockData);
      final plant = PlantModel.fromFirestore(mockDoc);
      
      // Should handle missing fields with defaults
      expect(plant.plantId, equals('plant-456'));
      expect(plant.userId, equals(''));
      expect(plant.species, equals(''));
      expect(plant.commonName, equals(''));
      expect(plant.photoUrl, equals(''));
      expect(plant.location, equals(''));
      expect(plant.confidence, equals(0.0));
      expect(plant.createdAt, isA<DateTime>());
    });

    test('should properly convert confidence from number types', () {
      // Test with int confidence
      final mockDataInt = {
        'identificationConfidence': 1,
        'createdAt': Timestamp.fromDate(DateTime.now()),
      };
      
      final mockDocInt = MockDocumentSnapshot('plant-int', mockDataInt);
      final plantInt = PlantModel.fromFirestore(mockDocInt);
      expect(plantInt.confidence, equals(1.0));
      
      // Test with double confidence
      final mockDataDouble = {
        'identificationConfidence': 0.75,
        'createdAt': Timestamp.fromDate(DateTime.now()),
      };
      
      final mockDocDouble = MockDocumentSnapshot('plant-double', mockDataDouble);
      final plantDouble = PlantModel.fromFirestore(mockDocDouble);
      expect(plantDouble.confidence, equals(0.75));
    });
  });

  group('PlantModel Business Logic Validation', () {
    test('should maintain data integrity', () {
      final plant = PlantModel(
        plantId: 'test-plant',
        userId: 'test-user',
        species: 'Test Species',
        commonName: 'Test Plant',
        photoUrl: 'https://test.com/photo.jpg',
        location: 'Test Location',
        confidence: 0.9,
        createdAt: DateTime.now(),
      );

      expect(plant.plantId, isNotEmpty);
      expect(plant.userId, isNotEmpty);
      expect(plant.confidence, inInclusiveRange(0.0, 1.0));
      expect(plant.createdAt, isNotNull);
    });
  });
}

/// Mock DocumentSnapshot for testing
class MockDocumentSnapshot implements DocumentSnapshot<Map<String, dynamic>> {
  final String _id;
  final Map<String, dynamic> _data;

  MockDocumentSnapshot(this._id, this._data);

  @override
  String get id => _id;

  @override
  Map<String, dynamic>? data() => _data;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}