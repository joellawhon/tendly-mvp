import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:cloud_functions/cloud_functions.dart';

class FirebaseService {
  // Example usage in a Flutter widget:
  //
  // Future<void> identifyAndShowPlant(BuildContext context, String imageUrl) async {
  //   try {
  //     final result = await identifyPlant(imageUrl);
  //     showDialog(
  //       context: context,
  //       builder: (ctx) => AlertDialog(
  //         title: Text('Plant Identification'),
  //         content: Text(result.toString()),
  //         actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text('OK'))],
  //       ),
  //     );
  //   } catch (e) {
  //     showDialog(
  //       context: context,
  //       builder: (ctx) => AlertDialog(
  //         title: Text('Error'),
  //         content: Text(e.toString()),
  //         actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text('OK'))],
  //       ),
  //     );
  //   }
  // }
  // Identify plant using PlantNet Cloud Function
  Future<dynamic> identifyPlant(String imageUrl) async {
    final callable = FirebaseFunctions.instance.httpsCallable('identifyPlant');
    final result = await callable.call({'imageUrl': imageUrl});
    return result.data;
  }

  // Generate AI-powered care guidance
  Future<Map<String, dynamic>> generateCareGuidance({
    required String plantSpecies,
    String? scientificName,
    String? userLocation,
    String? careGoal,
    double? latitude,
    double? longitude,
  }) async {
    final callable = FirebaseFunctions.instance.httpsCallable('generateCareGuidance');
    final result = await callable.call({
      'plantSpecies': plantSpecies,
      'scientificName': scientificName,
      'userLocation': userLocation,
      'careGoal': careGoal,
      'latitude': latitude,
      'longitude': longitude,
    });
    return Map<String, dynamic>.from(result.data);
  }
  // Web Storage method
  Future<String> uploadPlantImageWeb(String userId, Uint8List imageBytes) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final ref = _storage.ref().child('plants/$userId/$timestamp.png');
    final uploadTask = await ref.putData(imageBytes, SettableMetadata(contentType: 'image/png'));
    return await uploadTask.ref.getDownloadURL();
  }
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Auth methods
  Stream<User?> authStateChanges() => _auth.authStateChanges();
  
  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signInAnonymously() async {
    return await _auth.signInAnonymously();
  }

  Future<UserCredential> signInWithEmailPassword(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<UserCredential> signUpWithEmailPassword(String email, String password) async {
    return await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Firestore methods
  Future<void> createUserProfile(String userId, Map<String, dynamic> data) async {
    await _firestore.collection('users').doc(userId).set(data);
  }

  Future<DocumentSnapshot> getUserProfile(String userId) async {
    return await _firestore.collection('users').doc(userId).get();
  }

  Stream<QuerySnapshot> getUserPlants(String userId) {
    print('Getting plants for user: $userId');
    final stream = _firestore
        .collection('plants')
        .where('userId', isEqualTo: userId)
        .snapshots();
    
    // Debug: Print plant count when data arrives
    stream.listen((snapshot) {
      print('Plants found for user $userId: ${snapshot.docs.length}');
      for (var doc in snapshot.docs) {
        print('Plant: ${doc.data()}');
      }
    });
    
    return stream;
  }

  Stream<QuerySnapshot> getUserAlerts(String userId) {
    return _firestore
        .collection('alerts')
        .where('userId', isEqualTo: userId)
        .where('read', isEqualTo: false)
        .orderBy('timestamp', descending: true)
        .limit(10)
        .snapshots();
  }

  Future<DocumentReference> addPlant(Map<String, dynamic> plantData) async {
    print('Adding plant: $plantData');
    final docRef = await _firestore.collection('plants').add(plantData);
    print('Plant added with ID: ${docRef.id}');
    
    // Record engagement metric
    await recordEngagementMetric('plant_added', plantData['name']);
    
    return docRef;
  }
  
  // Water a plant and record engagement
  Future<void> waterPlant(String plantId, String plantName) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    
    try {
      // Update plant's last watered date
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('plants')
          .doc(plantId)
          .update({
        'lastWatered': DateTime.now().toIso8601String(),
      });
      
      // Record engagement metric
      await recordEngagementMetric('plant_watered', plantName);
      
      print('Plant $plantName watered successfully');
    } catch (e) {
      print('Error watering plant: $e');
      rethrow;
    }
  }
  
  // Record engagement metrics for MVP tracking
  Future<void> recordEngagementMetric(String action, [String? details]) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    
    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('engagement_metrics')
          .add({
        'action': action,
        'details': details,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error recording engagement metric: $e');
    }
  }
  
  // Update plant care instructions
  Future<void> updatePlantCareInstructions(String plantName, String careInstructions) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    
    try {
      // Find the plant by name and update care instructions
      final plantsSnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('plants')
          .where('name', isEqualTo: plantName)
          .get();
      
      for (var plantDoc in plantsSnapshot.docs) {
        await plantDoc.reference.update({
          'careInstructions': careInstructions,
        });
      }
    } catch (e) {
      print('Error updating plant care instructions: $e');
    }
  }

  // Storage methods
  Future<String> uploadPlantImage(String userId, File imageFile) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final ref = _storage.ref().child('plants/$userId/$timestamp.jpg');
    
    final uploadTask = await ref.putFile(imageFile);
    return await uploadTask.ref.getDownloadURL();
  }

  // Plant position management for yard map
  Future<DocumentSnapshot> getPlantDetails(String plantId) async {
    return await _firestore.collection('plants').doc(plantId).get();
  }

  Future<void> updatePlantPosition(String plantId, Offset? position) async {
    final updateData = <String, dynamic>{};
    
    if (position != null) {
      updateData['mapPosition'] = {
        'x': position.dx,
        'y': position.dy,
      };
    } else {
      updateData['mapPosition'] = null;
    }
    
    await _firestore.collection('plants').doc(plantId).update(updateData);
  }

  Future<Offset?> getPlantPosition(String plantId) async {
    try {
      final doc = await _firestore.collection('plants').doc(plantId).get();
      final data = doc.data();
      
      if (data != null && data['mapPosition'] != null) {
        final position = data['mapPosition'] as Map<String, dynamic>;
        return Offset(
          (position['x'] as num).toDouble(),
          (position['y'] as num).toDouble(),
        );
      }
      return null;
    } catch (e) {
      print('Error getting plant position: $e');
      return null;
    }
  }

  // Yard setup management
  Future<String> uploadYardImage(String userId, File imageFile) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final ref = _storage.ref().child('yards/$userId/$timestamp.jpg');
    
    final uploadTask = await ref.putFile(imageFile);
    return await uploadTask.ref.getDownloadURL();
  }

  Future<void> saveYardSetup(String userId, Map<String, dynamic> yardSetup) async {
    await _firestore.collection('users').doc(userId).update({
      'yardSetup': yardSetup,
    });
  }

  Future<Map<String, dynamic>?> getYardSetup(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      return data['yardSetup'] as Map<String, dynamic>?;
    }
    return null;
  }
}
