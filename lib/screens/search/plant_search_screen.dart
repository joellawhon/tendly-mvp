import 'package:flutter/material.dart';
import '../../services/firebase_service.dart';
import '../garden/my_garden_screen.dart';

class PlantSearchScreen extends StatefulWidget {
  const PlantSearchScreen({super.key});

  @override
  State<PlantSearchScreen> createState() => _PlantSearchScreenState();
}

class _PlantSearchScreenState extends State<PlantSearchScreen> {
  final _firebaseService = FirebaseService();
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  List<Map<String, dynamic>> _allPlants = [];
  bool _isLoading = false;

  // Sample plant database - in a real app, this would come from an API or database
  final List<Map<String, dynamic>> _plantDatabase = [
    {
      'commonName': 'Rose',
      'scientificName': 'Rosa rubiginosa',
      'careLevel': 'Medium',
      'description': 'Beautiful flowering plant with thorny stems',
      'wateringFrequency': 'Every 3-4 days',
      'sunlight': 'Full sun to partial shade',
      'category': 'Flowering',
    },
    {
      'commonName': 'Snake Plant',
      'scientificName': 'Sansevieria trifasciata',
      'careLevel': 'Low',
      'description': 'Low-maintenance succulent with tall, upright leaves',
      'wateringFrequency': 'Every 2-3 weeks',
      'sunlight': 'Low to bright indirect light',
      'category': 'Succulent',
    },
    {
      'commonName': 'Pothos',
      'scientificName': 'Epipremnum aureum',
      'careLevel': 'Low',
      'description': 'Trailing vine perfect for hanging baskets',
      'wateringFrequency': 'Weekly',
      'sunlight': 'Low to medium light',
      'category': 'Houseplant',
    },
    {
      'commonName': 'Fiddle Leaf Fig',
      'scientificName': 'Ficus lyrata',
      'careLevel': 'High',
      'description': 'Large, glossy leaves make this a statement plant',
      'wateringFrequency': 'Weekly',
      'sunlight': 'Bright indirect light',
      'category': 'Tree',
    },
    {
      'commonName': 'Monstera',
      'scientificName': 'Monstera deliciosa',
      'careLevel': 'Medium',
      'description': 'Tropical plant with distinctive split leaves',
      'wateringFrequency': 'Weekly',
      'sunlight': 'Bright indirect light',
      'category': 'Houseplant',
    },
    {
      'commonName': 'Peace Lily',
      'scientificName': 'Spathiphyllum wallisii',
      'careLevel': 'Medium',
      'description': 'Elegant white flowers and glossy green leaves',
      'wateringFrequency': 'Weekly',
      'sunlight': 'Medium to bright indirect light',
      'category': 'Flowering',
    },
    {
      'commonName': 'Rubber Plant',
      'scientificName': 'Ficus elastica',
      'careLevel': 'Low',
      'description': 'Glossy, thick leaves and easy care',
      'wateringFrequency': 'Every 7-10 days',
      'sunlight': 'Bright indirect light',
      'category': 'Tree',
    },
    {
      'commonName': 'Spider Plant',
      'scientificName': 'Chlorophytum comosum',
      'careLevel': 'Low',
      'description': 'Fast-growing with baby plantlets',
      'wateringFrequency': 'Weekly',
      'sunlight': 'Bright indirect light',
      'category': 'Houseplant',
    },
    {
      'commonName': 'ZZ Plant',
      'scientificName': 'Zamioculcas zamiifolia',
      'careLevel': 'Low',
      'description': 'Extremely drought-tolerant with waxy leaves',
      'wateringFrequency': 'Every 2-3 weeks',
      'sunlight': 'Low to bright indirect light',
      'category': 'Houseplant',
    },
    {
      'commonName': 'Basil',
      'scientificName': 'Ocimum basilicum',
      'careLevel': 'Medium',
      'description': 'Aromatic herb perfect for cooking',
      'wateringFrequency': 'Daily',
      'sunlight': 'Full sun',
      'category': 'Herb',
    },
    {
      'commonName': 'Lavender',
      'scientificName': 'Lavandula angustifolia',
      'careLevel': 'Low',
      'description': 'Fragrant purple flowers and silvery foliage',
      'wateringFrequency': 'Weekly',
      'sunlight': 'Full sun',
      'category': 'Herb',
    },
    {
      'commonName': 'Tomato',
      'scientificName': 'Solanum lycopersicum',
      'careLevel': 'High',
      'description': 'Popular edible fruit plant',
      'wateringFrequency': 'Daily',
      'sunlight': 'Full sun',
      'category': 'Vegetable',
    },
  ];

  @override
  void initState() {
    super.initState();
    _allPlants = List.from(_plantDatabase);
    _searchResults = List.from(_plantDatabase);
  }

  void _searchPlants(String query) {
    if (query.isEmpty) {
      setState(() {
        _searchResults = List.from(_allPlants);
      });
      return;
    }

    setState(() {
      _searchResults = _allPlants.where((plant) {
        final commonName = plant['commonName'].toString().toLowerCase();
        final scientificName = plant['scientificName'].toString().toLowerCase();
        final category = plant['category'].toString().toLowerCase();
        final searchLower = query.toLowerCase();
        
        return commonName.contains(searchLower) ||
               scientificName.contains(searchLower) ||
               category.contains(searchLower);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Plants'),
        backgroundColor: Colors.green.shade600,
        foregroundColor: Colors.white,
        actions: [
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
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: _searchPlants,
              decoration: InputDecoration(
                hintText: 'Search plants by name or category...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _searchPlants('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
          ),

          // Search results
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _searchResults.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No plants found',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey[600],
                              ),
                            ),
                            Text(
                              'Try a different search term',
                              style: TextStyle(
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _searchResults.length,
                        itemBuilder: (context, index) {
                          final plant = _searchResults[index];
                          return _PlantSearchCard(
                            plant: plant,
                            onAdd: () => _showAddToGardenDialog(plant),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddToGardenDialog(Map<String, dynamic> plantData) async {
    final TextEditingController plantNameController = TextEditingController(
      text: plantData['commonName'],
    );
    final TextEditingController locationController = TextEditingController();
    final TextEditingController notesController = TextEditingController();
    
    String selectedCareLevel = plantData['careLevel'] ?? 'Medium';
    bool remindWatering = true;
    
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Add ${plantData['commonName']} to Garden'),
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
                  
                  await _firebaseService.addPlant({
                    'userId': userId,
                    'plantName': plantNameController.text.trim(),
                    'species': plantData['commonName'],
                    'commonName': plantData['commonName'],
                    'scientificName': plantData['scientificName'],
                    'photoUrl': '', // No photo from search
                    'location': locationController.text.trim(),
                    'careLevel': selectedCareLevel,
                    'enableWateringReminders': remindWatering,
                    'notes': notesController.text.trim(),
                    'wateringFrequency': plantData['wateringFrequency'],
                    'sunlight': plantData['sunlight'],
                    'category': plantData['category'],
                    'description': plantData['description'],
                    'identificationConfidence': 100, // Manual selection = 100%
                    'addedVia': 'search',
                    'dateAdded': DateTime.now(),
                    'lastWatered': null,
                    'nextWateringDue': null,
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
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

class _PlantSearchCard extends StatelessWidget {
  final Map<String, dynamic> plant;
  final VoidCallback onAdd;

  const _PlantSearchCard({
    required this.plant,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plant['commonName'],
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        plant['scientificName'],
                        style: TextStyle(
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                _CareIndicator(level: plant['careLevel']),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              plant['description'],
              style: TextStyle(
                color: Colors.grey[700],
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _InfoChip(
                  icon: Icons.water_drop,
                  label: plant['wateringFrequency'],
                  color: Colors.blue,
                ),
                const SizedBox(width: 8),
                _InfoChip(
                  icon: Icons.wb_sunny,
                  label: plant['sunlight'],
                  color: Colors.orange,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Chip(
                  label: Text(plant['category']),
                  backgroundColor: Colors.green.shade50,
                  side: BorderSide(color: Colors.green.shade200),
                ),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CareIndicator extends StatelessWidget {
  final String level;

  const _CareIndicator({required this.level});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (level.toLowerCase()) {
      case 'low':
        color = Colors.green;
        break;
      case 'high':
        color = Colors.red;
        break;
      default:
        color = Colors.orange;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        '$level Care',
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 16, color: color),
      label: Text(
        label,
        style: const TextStyle(fontSize: 12),
      ),
      backgroundColor: color.withOpacity(0.1),
      side: BorderSide(color: color.withOpacity(0.3)),
    );
  }
}