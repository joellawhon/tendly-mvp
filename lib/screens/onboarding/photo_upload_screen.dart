import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cloud_functions/cloud_functions.dart';
import '../../services/firebase_service.dart';
import '../dashboard/dashboard_screen.dart';
import '../garden/my_garden_screen.dart';
import '../search/plant_search_screen.dart';
import '../receipt/receipt_scan_screen.dart';

class PhotoUploadScreen extends StatefulWidget {
  const PhotoUploadScreen({super.key});

  @override
  State<PhotoUploadScreen> createState() => _PhotoUploadScreenState();
}

class _PhotoUploadScreenState extends State<PhotoUploadScreen> {
  final _firebaseService = FirebaseService();
  final _imagePicker = ImagePicker();
  Uint8List? _webImageBytes;
  File? _selectedImage;
  bool _isProcessing = false;

  Future<void> _pickImage(ImageSource source) async {
    if (kIsWeb) {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['png', 'jpg', 'jpeg', 'heic'],
      );
      if (result != null && result.files.single.bytes != null) {
        setState(() {
          _webImageBytes = result.files.single.bytes;
        });
      }
    } else {
      final pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
      }
    }
  }

  Future<void> _identifyAndSavePlant() async {
  if (kIsWeb && _webImageBytes == null) return;
  if (!kIsWeb && _selectedImage == null) return;

    setState(() => _isProcessing = true);

    try {
      final userId = _firebaseService.currentUser!.uid;
      String imageUrl = '';
      // 1. Upload image to Firebase Storage
      if (kIsWeb) {
        imageUrl = await _firebaseService.uploadPlantImageWeb(
          userId,
          _webImageBytes!,
        );
      } else {
        imageUrl = await _firebaseService.uploadPlantImage(
          userId,
          _selectedImage!,
        );
      }

      // 2. Call Cloud Function to identify plant
      final callable = FirebaseFunctions.instance.httpsCallable('identifyPlant');
      final result = await callable.call({'imageUrl': imageUrl});

      final plantData = result.data as Map<String, dynamic>;

      // Show plant identification results in a dialog with option to add to garden
      if (mounted) {
        bool? addToGarden = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Plant Identified!'),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${plantData['commonName'] ?? 'Unknown Plant'}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text('Scientific Name: ${plantData['scientificName'] ?? 'Unknown'}'),
                  Text('Confidence: ${plantData['confidence'] ?? 'N/A'}%'),
                  const SizedBox(height: 16),
                  const Text(
                    'Would you like to add this plant to your garden?',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Skip'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: const Text('Add to Garden', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );

        // If user chooses to add to garden, save with additional metadata
        if (addToGarden == true) {
          await _showAddToGardenDialog(plantData, imageUrl);
        } else {
          // If user skips, offer to view garden or continue identifying
          if (mounted) {
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('What\'s next?'),
                content: const Text('Would you like to view your garden or identify another plant?'),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      // Stay on current screen to identify another plant
                    },
                    child: const Text('Identify Another'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MyGardenScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: const Text('View Garden', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            );
          }
        }
      }

      // 3. Show success message instead of auto-navigation
      // 4. Let user choose where to navigate
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  Future<void> _showAddToGardenDialog(Map<String, dynamic> plantData, String imageUrl) async {
    final TextEditingController plantNameController = TextEditingController(
      text: plantData['commonName'] ?? 'My Plant',
    );
    final TextEditingController locationController = TextEditingController();
    final TextEditingController notesController = TextEditingController();
    
    String selectedCareLevel = 'Medium';
    bool remindWatering = true;
    
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add to Your Garden'),
          content: SizedBox(
            width: 300,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: plantNameController,
                    decoration: const InputDecoration(
                      labelText: 'Plant Name',
                      hintText: 'Give your plant a name',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: locationController,
                    decoration: const InputDecoration(
                      labelText: 'Location',
                      hintText: 'e.g., Living Room, Backyard',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedCareLevel,
                    decoration: const InputDecoration(labelText: 'Care Level'),
                    items: ['Low', 'Medium', 'High'].map((level) {
                      return DropdownMenuItem(value: level, child: Text(level));
                    }).toList(),
                    onChanged: (value) => setState(() => selectedCareLevel = value!),
                  ),
                  const SizedBox(height: 12),
                  CheckboxListTile(
                    title: const Text('Enable watering reminders'),
                    value: remindWatering,
                    onChanged: (value) => setState(() => remindWatering = value!),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: notesController,
                    decoration: const InputDecoration(
                      labelText: 'Notes',
                      hintText: 'Any special care notes...',
                    ),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  final userId = _firebaseService.currentUser!.uid;
                  
                  // Save plant to user's garden with care preferences
                  await _firebaseService.addPlant({
                    'userId': userId,
                    'plantName': plantNameController.text.trim(),
                    'species': plantData['species'],
                    'commonName': plantData['commonName'],
                    'scientificName': plantData['scientificName'],
                    'photoUrl': imageUrl,
                    'location': locationController.text.trim(),
                    'careLevel': selectedCareLevel,
                    'enableWateringReminders': remindWatering,
                    'notes': notesController.text.trim(),
                    'identificationConfidence': plantData['confidence'],
                    'dateAdded': DateTime.now(),
                    'lastWatered': null,
                    'nextWateringDue': null, // Will be calculated based on plant type
                    'createdAt': DateTime.now(),
                  });
                  
                  Navigator.of(ctx).pop();
                  
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${plantNameController.text} added to your garden!'),
                        backgroundColor: Colors.green,
                        action: SnackBarAction(
                          label: 'View Garden',
                          textColor: Colors.white,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const MyGardenScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error adding plant: $e')),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text('Add to Garden', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Identify Plant'),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ReceiptScanScreen(),
                ),
              );
            },
            tooltip: 'Scan Receipt',
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PlantSearchScreen(),
                ),
              );
            },
            tooltip: 'Search Plants',
          ),
          IconButton(
            icon: const Icon(Icons.local_florist),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const MyGardenScreen(),
                ),
              );
            },
            tooltip: 'My Garden',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Image preview
              Expanded(
                child: (kIsWeb && _webImageBytes == null) || (!kIsWeb && _selectedImage == null)
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 80,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No image selected',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: kIsWeb
                            ? Image.memory(
                                _webImageBytes!,
                                fit: BoxFit.cover,
                              )
                            : Image.file(
                                _selectedImage!,
                                fit: BoxFit.cover,
                              ),
                      ),
              ),
              const SizedBox(height: 24),
              
              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isProcessing
                          ? null
                          : () => _pickImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Camera'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isProcessing
                          ? null
                          : () => _pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Gallery'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Identify button
              ElevatedButton(
                onPressed: ((kIsWeb ? _webImageBytes == null : _selectedImage == null) || _isProcessing)
                    ? null
                    : _identifyAndSavePlant,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: _isProcessing
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Identify Plant',
                        style: TextStyle(fontSize: 18),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
