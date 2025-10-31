import 'package:flutter/material.dart';
import '../models/plant_model.dart';
import '../services/firebase_service.dart';
import '../screens/garden/yard_setup_screen.dart';

class YardMapWidget extends StatefulWidget {
  final List<PlantModel> plants;
  final String userId;

  const YardMapWidget({
    Key? key,
    required this.plants,
    required this.userId,
  }) : super(key: key);

  @override
  State<YardMapWidget> createState() => _YardMapWidgetState();
}

class _YardMapWidgetState extends State<YardMapWidget> {
  final FirebaseService _firebaseService = FirebaseService();
  PlantModel? _selectedPlant;
  Map<String, Offset> _plantPositions = {};
  Map<String, dynamic>? _yardSetup;
  bool _isLoadingYard = true;

  @override
  void initState() {
    super.initState();
    _loadYardSetup();
    _loadPlantPositions();
  }

  void _loadYardSetup() async {
    try {
      final yardSetup = await _firebaseService.getYardSetup(widget.userId);
      setState(() {
        _yardSetup = yardSetup;
        _isLoadingYard = false;
      });
    } catch (e) {
      print('Error loading yard setup: $e');
      setState(() {
        _isLoadingYard = false;
      });
    }
  }

  void _loadPlantPositions() async {
    try {
      print('Loading plant positions for ${widget.plants.length} plants');
      Map<String, Offset> positions = {};
      for (PlantModel plant in widget.plants) {
        try {
          final position = await _firebaseService.getPlantPosition(plant.plantId);
          if (position != null) {
            positions[plant.plantId] = position;
            print('Loaded position for ${plant.commonName}: $position');
          }
        } catch (e) {
          print('Error loading position for plant ${plant.plantId}: $e');
        }
      }
      setState(() {
        _plantPositions = positions;
      });
      print('Total positions loaded: ${_plantPositions.length}');
    } catch (e) {
      print('Error loading plant positions: $e');
    }
  }

  void _onPlantSelected(PlantModel plant) {
    setState(() {
      _selectedPlant = plant;
    });
    print('Plant selected: ${plant.commonName}');
  }

  void _onTapDown(TapDownDetails details, BoxConstraints constraints) {
    if (_selectedPlant == null) {
      print('No plant selected for placement');
      return;
    }

    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final Offset localPosition = renderBox.globalToLocal(details.globalPosition);
    
    final double relativeX = localPosition.dx / constraints.maxWidth;
    final double relativeY = localPosition.dy / constraints.maxHeight;
    
    // Ensure position is within bounds
    if (relativeX >= 0 && relativeX <= 1 && relativeY >= 0 && relativeY <= 1) {
      final position = Offset(relativeX, relativeY);
      final plantToPlace = _selectedPlant!; // Store reference before clearing selection
      
      print('Placing ${plantToPlace.commonName} at position: $position');
      
      // Update state immediately for responsive UI
      setState(() {
        _plantPositions[plantToPlace.plantId] = position;
        _selectedPlant = null;
      });
      
      // Save to Firebase asynchronously
      _firebaseService.updatePlantPosition(plantToPlace.plantId, position);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Plant Selection Bar
        if (widget.plants.isNotEmpty)
          Container(
            height: 80,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: widget.plants.length,
              itemBuilder: (context, index) {
                final plant = widget.plants[index];
                final isSelected = _selectedPlant?.plantId == plant.plantId;
                
                return GestureDetector(
                  onTap: () => _onPlantSelected(plant),
                  child: Container(
                    width: 80,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.green.shade100 : Colors.grey.shade100,
                      border: Border.all(
                        color: isSelected ? Colors.green : Colors.grey.shade300,
                        width: isSelected ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.local_florist,
                          color: isSelected ? Colors.green : Colors.grey,
                          size: 24,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          plant.commonName,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? Colors.green.shade700 : Colors.grey.shade600,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

        // Yard Map Area
        Expanded(
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: _isLoadingYard
                ? const Center(child: CircularProgressIndicator())
                : LayoutBuilder(
                    builder: (context, constraints) {
                      return GestureDetector(
                        onTapDown: (details) => _onTapDown(details, constraints),
                        child: CustomPaint(
                          painter: YardMapPainter(_buildYardBackground()),
                          child: Stack(
                            children: [
                              // Plant markers
                              ..._buildPlantMarkers(constraints),
                              
                              // Instructions overlay
                              if (_selectedPlant != null)
                                Positioned(
                                  top: 10,
                                  left: 10,
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade50,
                                      border: Border.all(color: Colors.blue.shade200),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'Tap anywhere to place ${_selectedPlant!.commonName}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.blue.shade700,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),

        // Yard Customization Button
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: ElevatedButton.icon(
            onPressed: _showYardCustomization,
            icon: const Icon(Icons.settings),
            label: const Text('Customize Yard'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade600,
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildYardBackground() {
    if (_yardSetup == null || _yardSetup!['type'] == 'default') {
      return Container(color: Colors.green.shade50);
    } else if (_yardSetup!['type'] == 'custom' && _yardSetup!['imageUrl'] != null) {
      return Image.network(
        _yardSetup!['imageUrl'],
        fit: BoxFit.cover,
      );
    }
    return Container(color: Colors.green.shade50);
  }

  List<Widget> _buildPlantMarkers(BoxConstraints constraints) {
    return widget.plants.map((plant) {
      final position = _plantPositions[plant.plantId];
      if (position == null) return const SizedBox.shrink();
      
      return Positioned(
        left: position.dx * constraints.maxWidth - 20,
        top: position.dy * constraints.maxHeight - 20,
        child: GestureDetector(
          onTap: () {
            _showPlantInfo(plant);
          },
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.green.shade600,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.local_florist,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      );
    }).toList();
  }

  void _showPlantInfo(PlantModel plant) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(plant.commonName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Species: ${plant.species}'),
            const SizedBox(height: 8),
            Text('Location: ${plant.location}'),
            const SizedBox(height: 8),
            Text('Confidence: ${(plant.confidence * 100).toStringAsFixed(1)}%'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _plantPositions.remove(plant.plantId);
              });
              _firebaseService.updatePlantPosition(plant.plantId, null);
              Navigator.of(context).pop();
            },
            child: const Text('Remove from Yard'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showYardCustomization() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => YardSetupScreen(userId: widget.userId),
      ),
    ).then((_) {
      _loadYardSetup();
    });
  }
}

class YardMapPainter extends CustomPainter {
  final Widget background;

  YardMapPainter(this.background);

  @override
  void paint(Canvas canvas, Size size) {
    // Draw a simple yard background
    final paint = Paint()
      ..color = Colors.green.shade100
      ..style = PaintingStyle.fill;

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);

    // Draw yard sections
    final borderPaint = Paint()
      ..color = Colors.green.shade300
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Draw garden bed areas
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(20, 20, size.width - 40, size.height - 40),
        const Radius.circular(8),
      ),
      borderPaint,
    );

    // Draw walking paths
    final pathPaint = Paint()
      ..color = Colors.brown.shade200
      ..style = PaintingStyle.fill;

    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.4, 0, size.width * 0.2, size.height),
      pathPaint,
    );
    
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.4, size.width, size.height * 0.2),
      pathPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}