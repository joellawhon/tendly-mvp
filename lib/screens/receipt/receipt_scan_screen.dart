import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/receipt_scanning_service.dart';
import '../../services/firebase_service.dart';
import '../garden/my_garden_screen.dart';

class ReceiptScanScreen extends StatefulWidget {
  const ReceiptScanScreen({super.key});

  @override
  State<ReceiptScanScreen> createState() => _ReceiptScanScreenState();
}

class _ReceiptScanScreenState extends State<ReceiptScanScreen> {
  File? _receiptImage;
  List<String> _extractedPlants = [];
  List<String> _selectedPlants = [];
  bool _isScanning = false;
  bool _isAddingToGarden = false;
  final ImagePicker _picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Receipt'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Instructions
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.receipt, color: Colors.green.shade700),
                        const SizedBox(width: 8),
                        const Text(
                          'How it works',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '1. Take a photo of your plant store receipt\n'
                      '2. We\'ll scan for plant names automatically\n'
                      '3. Select which plants to add to your garden\n'
                      '4. Get personalized care guidance for each plant',
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Camera/Gallery buttons
            if (_receiptImage == null) ...[
              ElevatedButton.icon(
                onPressed: () => _takePicture(ImageSource.camera),
                icon: const Icon(Icons.camera_alt),
                label: const Text('Take Photo of Receipt'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => _takePicture(ImageSource.gallery),
                icon: const Icon(Icons.photo_library),
                label: const Text('Choose from Gallery'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.green.shade700,
                  side: BorderSide(color: Colors.green.shade700),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],

            // Receipt image preview
            if (_receiptImage != null) ...[
              Card(
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        _receiptImage!,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _isScanning ? null : _scanReceipt,
                              icon: _isScanning 
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  )
                                : const Icon(Icons.document_scanner),
                              label: Text(_isScanning ? 'Scanning...' : 'Scan for Plants'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green.shade700,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          OutlinedButton.icon(
                            onPressed: _retakePhoto,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retake'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.green.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Extracted plants
            if (_extractedPlants.isNotEmpty) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.local_florist, color: Colors.green.shade700),
                          const SizedBox(width: 8),
                          const Text(
                            'Plants found on receipt',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Select the plants you want to add to your garden:',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      ...(_extractedPlants.map((plant) => CheckboxListTile(
                        title: Text(plant),
                        subtitle: const Text('Tap to add to your garden'),
                        value: _selectedPlants.contains(plant),
                        onChanged: (bool? selected) {
                          setState(() {
                            if (selected == true) {
                              _selectedPlants.add(plant);
                            } else {
                              _selectedPlants.remove(plant);
                            }
                          });
                        },
                        activeColor: Colors.green.shade700,
                      ))),
                      const SizedBox(height: 16),
                      if (_selectedPlants.isNotEmpty)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isAddingToGarden ? null : _addSelectedPlantsToGarden,
                            icon: _isAddingToGarden
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : const Icon(Icons.add_circle),
                            label: Text(_isAddingToGarden 
                              ? 'Adding to Garden...' 
                              : 'Add ${_selectedPlants.length} Plant${_selectedPlants.length > 1 ? 's' : ''} to Garden'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green.shade700,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],

            // No plants found message
            if (_receiptImage != null && _extractedPlants.isEmpty && !_isScanning) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 48,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No plants found',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'We couldn\'t find any plant names on this receipt. '
                        'Try taking a clearer photo or use our plant search feature instead.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: _retakePhoto,
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Try Again'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.green.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 20),

            // Tips card
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb, color: Colors.blue.shade700),
                        const SizedBox(width: 8),
                        Text(
                          'Tips for better scanning',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '• Ensure good lighting and avoid shadows\n'
                      '• Keep the receipt flat and fully visible\n'
                      '• Make sure text is clear and readable\n'
                      '• Works best with detailed plant store receipts',
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _takePicture(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _receiptImage = File(image.path);
          _extractedPlants.clear();
          _selectedPlants.clear();
        });
      }
    } catch (e) {
      _showErrorSnackBar('Failed to take picture: $e');
    }
  }

  Future<void> _scanReceipt() async {
    if (_receiptImage == null) return;

    setState(() {
      _isScanning = true;
      _extractedPlants.clear();
      _selectedPlants.clear();
    });

    try {
      List<String> plants = await ReceiptScanningService.scanReceiptForPlants(_receiptImage!.path);
      
      setState(() {
        _extractedPlants = plants;
        _isScanning = false;
      });

      if (plants.isEmpty) {
        _showInfoSnackBar('No plants found on this receipt. Try a clearer photo or check our plant search feature.');
      } else {
        _showSuccessSnackBar('Found ${plants.length} plant${plants.length > 1 ? 's' : ''} on your receipt!');
      }
    } catch (e) {
      setState(() {
        _isScanning = false;
      });
      _showErrorSnackBar('Failed to scan receipt: $e');
    }
  }

  Future<void> _addSelectedPlantsToGarden() async {
    if (_selectedPlants.isEmpty) return;

    setState(() {
      _isAddingToGarden = true;
    });

    try {
      FirebaseService firebaseService = FirebaseService();
      
      for (String plantName in _selectedPlants) {
        // Create plant data
        Map<String, dynamic> plantData = {
          'name': plantName,
          'identificationMethod': 'receipt_scan',
          'dateAdded': DateTime.now().toIso8601String(),
          'lastWatered': null,
          'notes': 'Added from store receipt',
          'imageUrl': null,
          'careInstructions': 'Getting personalized care guidance...',
        };

        // Add to garden
        await firebaseService.addPlant(plantData);
        
        // Get AI care guidance
        try {
          Map<String, dynamic> careGuidanceResult = await firebaseService.generateCareGuidance(
            plantSpecies: plantName,
            userLocation: 'Unknown location', // We don't have location from receipt
          );
          String careGuidance = careGuidanceResult['guidance'] ?? 'Basic care instructions';
          
          // Update with care guidance
          await firebaseService.updatePlantCareInstructions(plantName, careGuidance);
        } catch (e) {
          print('Failed to get care guidance for $plantName: $e');
        }
      }

      setState(() {
        _isAddingToGarden = false;
      });

      _showSuccessSnackBar('Added ${_selectedPlants.length} plant${_selectedPlants.length > 1 ? 's' : ''} to your garden!');

      // Navigate to garden
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MyGardenScreen()),
      );
    } catch (e) {
      setState(() {
        _isAddingToGarden = false;
      });
      _showErrorSnackBar('Failed to add plants to garden: $e');
    }
  }

  void _retakePhoto() {
    setState(() {
      _receiptImage = null;
      _extractedPlants.clear();
      _selectedPlants.clear();
    });
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showInfoSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.blue,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  void dispose() {
    ReceiptScanningService.dispose();
    super.dispose();
  }
}