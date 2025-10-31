import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../services/firebase_service.dart';
import 'yard_builder_screen.dart';

class YardSetupScreen extends StatefulWidget {
  final String userId;
  
  const YardSetupScreen({super.key, required this.userId});

  @override
  State<YardSetupScreen> createState() => _YardSetupScreenState();
}

class _YardSetupScreenState extends State<YardSetupScreen> {
  final _firebaseService = FirebaseService();
  final _addressController = TextEditingController();
  final _imagePicker = ImagePicker();
  
  String? _yardImageUrl;
  String _yardType = 'default';
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customize Your Yard'),
        backgroundColor: Colors.green.shade600,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            const Text(
              'Set Up Your Garden Space',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Choose how you want to visualize your garden layout',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            // Yard Type Selection
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Choose Your Yard Layout',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Default illustration option
                    RadioListTile<String>(
                      title: const Text('Default Garden Layout'),
                      subtitle: const Text('Use our beautiful illustrated garden template'),
                      value: 'default',
                      groupValue: _yardType,
                      onChanged: (value) {
                        setState(() {
                          _yardType = value!;
                          _yardImageUrl = null;
                        });
                      },
                    ),
                    
                    // Satellite image option
                    RadioListTile<String>(
                      title: const Text('Satellite Image (Coming Soon)'),
                      subtitle: const Text('Use a satellite image of your actual property'),
                      value: 'satellite',
                      groupValue: _yardType,
                      onChanged: null, // Disabled for now
                    ),
                    
                    // Custom image upload option
                    RadioListTile<String>(
                      title: const Text('Upload Your Own Image'),
                      subtitle: const Text('Use a photo or drawing of your yard'),
                      value: 'custom',
                      groupValue: _yardType,
                      onChanged: (value) {
                        setState(() {
                          _yardType = value!;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),

            // Address input (for future satellite feature)
            if (_yardType == 'satellite') ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Property Address',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _addressController,
                        decoration: const InputDecoration(
                          hintText: 'Enter your property address',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.location_on),
                        ),
                        enabled: false, // Disabled for now
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Satellite imagery feature coming soon!',
                        style: TextStyle(
                          color: Colors.orange,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Custom image upload
            if (_yardType == 'custom') ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Upload Yard Image',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      if (_yardImageUrl != null) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            _yardImageUrl!,
                            height: 200,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _isLoading ? null : () => _pickImage(ImageSource.camera),
                              icon: const Icon(Icons.camera_alt),
                              label: const Text('Take Photo'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _isLoading ? null : () => _pickImage(ImageSource.gallery),
                              icon: const Icon(Icons.photo_library),
                              label: const Text('Choose Image'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Preview/Builder section - Show interactive builder for default layout
            if (_yardType == 'default') ...[
              const SizedBox(height: 16),
              const Text(
                'Interactive Yard Builder',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Drag and drop elements to design your yard layout',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 16),
              // Embed the yard builder
              Container(
                height: 700,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: YardBuilderScreen(
                    userId: widget.userId,
                    layoutType: _yardType,
                  ),
                ),
              ),
            ] else ...[
              // Show preview for other types
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Preview',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        height: 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: _buildPreview(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 32),

            // Save button
            ElevatedButton(
              onPressed: _isLoading ? null : _saveYardSetup,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade600,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Save Yard Setup',
                      style: TextStyle(fontSize: 18),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview() {
    switch (_yardType) {
      case 'custom':
        if (_yardImageUrl != null) {
          return Image.network(
            _yardImageUrl!,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          );
        }
        return const Center(
          child: Text(
            'Upload an image to see preview',
            style: TextStyle(color: Colors.grey),
          ),
        );
      case 'satellite':
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.satellite_alt, size: 48, color: Colors.grey),
              SizedBox(height: 8),
              Text(
                'Satellite view coming soon',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        );
      default:
        return Container(
          width: double.infinity,
          height: double.infinity,
          child: CustomPaint(
            painter: YardMapPainter(),
          ),
        );
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      setState(() => _isLoading = true);
      
      final pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      if (pickedFile != null) {
        // Upload to Firebase Storage
        final imageUrl = await _firebaseService.uploadYardImage(
          widget.userId,
          File(pickedFile.path),
        );
        
        setState(() {
          _yardImageUrl = imageUrl;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error uploading image: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveYardSetup() async {
    try {
      setState(() => _isLoading = true);
      
      await _firebaseService.saveYardSetup(
        widget.userId,
        {
          'type': _yardType,
          'imageUrl': _yardImageUrl,
          'address': _addressController.text.trim(),
          'updatedAt': DateTime.now(),
        },
      );
      
      Navigator.pop(context, true); // Return true to indicate setup was saved
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving yard setup: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }
}

// Import the YardMapPainter from the existing widget
class YardMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    
    // Background - grass green
    paint.color = const Color(0xFF7CB342);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
    
    // House (top right)
    paint.color = const Color(0xFF8D6E63);
    final houseRect = Rect.fromLTWH(
      size.width * 0.6, 
      size.height * 0.05, 
      size.width * 0.35, 
      size.height * 0.4
    );
    canvas.drawRect(houseRect, paint);
    
    // House roof
    paint.color = const Color(0xFF5D4037);
    final roofPath = Path();
    roofPath.moveTo(size.width * 0.58, size.height * 0.05);
    roofPath.lineTo(size.width * 0.775, size.height * 0.01);
    roofPath.lineTo(size.width * 0.97, size.height * 0.05);
    roofPath.close();
    canvas.drawPath(roofPath, paint);
    
    // Patio/deck (bottom right)
    paint.color = const Color(0xFFBCAAA4);
    final patioRect = Rect.fromLTWH(
      size.width * 0.6, 
      size.height * 0.6, 
      size.width * 0.35, 
      size.height * 0.35
    );
    canvas.drawRect(patioRect, paint);
    
    // Garden beds
    paint.color = const Color(0xFF8BC34A);
    
    // Left garden bed
    final leftBed = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.05, size.height * 0.1, size.width * 0.25, size.height * 0.3),
      const Radius.circular(10),
    );
    canvas.drawRRect(leftBed, paint);
    
    // Bottom garden bed
    final bottomBed = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.1, size.height * 0.65, size.width * 0.4, size.height * 0.25),
      const Radius.circular(10),
    );
    canvas.drawRRect(bottomBed, paint);
    
    // Center circular area
    paint.color = const Color(0xFF689F38);
    final centerCircle = Offset(size.width * 0.4, size.height * 0.45);
    canvas.drawCircle(centerCircle, size.width * 0.08, paint);
    
    // Pathways
    paint.color = const Color(0xFFD7CCC8);
    paint.strokeWidth = size.width * 0.03;
    paint.style = PaintingStyle.stroke;
    
    // Main path from entrance to house
    final mainPath = Path();
    mainPath.moveTo(size.width * 0.02, size.height * 0.5);
    mainPath.quadraticBezierTo(
      size.width * 0.3, size.height * 0.45,
      size.width * 0.6, size.height * 0.25,
    );
    canvas.drawPath(mainPath, paint);
    
    // Path to patio
    final patioPath = Path();
    patioPath.moveTo(size.width * 0.5, size.height * 0.45);
    patioPath.lineTo(size.width * 0.6, size.height * 0.7);
    canvas.drawPath(patioPath, paint);
    
    // Trees (simple circles)
    paint.style = PaintingStyle.fill;
    paint.color = const Color(0xFF2E7D32);
    
    // Corner trees
    canvas.drawCircle(Offset(size.width * 0.1, size.height * 0.85), size.width * 0.04, paint);
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.15), size.width * 0.04, paint);
    
    // Fence
    paint.color = const Color(0xFF6D4C41);
    paint.strokeWidth = 2;
    paint.style = PaintingStyle.stroke;
    
    // Top fence
    canvas.drawLine(
      Offset(0, size.height * 0.05),
      Offset(size.width * 0.58, size.height * 0.05),
      paint,
    );
    
    // Left fence
    canvas.drawLine(
      Offset(size.width * 0.02, 0),
      Offset(size.width * 0.02, size.height),
      paint,
    );
    
    // Bottom fence
    canvas.drawLine(
      Offset(0, size.height * 0.95),
      Offset(size.width, size.height * 0.95),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}