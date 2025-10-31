import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/firebase_service.dart';
import '../../widgets/yard_map_widget.dart';
import '../../models/plant_model.dart';
import 'plant_detail_screen.dart';

class MyGardenScreen extends StatefulWidget {
  const MyGardenScreen({super.key});

  @override
  State<MyGardenScreen> createState() => _MyGardenScreenState();
}

class _MyGardenScreenState extends State<MyGardenScreen> with SingleTickerProviderStateMixin {
  final _firebaseService = FirebaseService();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userId = _firebaseService.currentUser?.uid;
    final userEmail = _firebaseService.currentUser?.email;
    final isAnonymous = _firebaseService.currentUser?.isAnonymous ?? false;
    
    print('Current user - ID: $userId, Email: $userEmail, Anonymous: $isAnonymous');
    
    if (userId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Garden')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person_outline, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text('No user found - authentication failed'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('My Garden (${isAnonymous ? "Anonymous" : "User"}: ${userId.substring(0, 8)}...)'),
        backgroundColor: Colors.green.shade600,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // Navigate back to photo upload to add new plant
              Navigator.pop(context);
            },
            tooltip: 'Add Plant',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {}); // Refresh the stream
            },
            tooltip: 'Refresh',
          ),
          IconButton(
            icon: const Icon(Icons.bug_report),
            onPressed: () async {
              // Test Firestore connection
              try {
                print('Testing Firestore write...');
                final testDoc = await FirebaseFirestore.instance
                    .collection('test')
                    .add({'timestamp': DateTime.now()});
                print('Test write successful: ${testDoc.id}');
                
                print('Testing Firestore read...');
                final readDoc = await FirebaseFirestore.instance
                    .collection('test')
                    .doc(testDoc.id)
                    .get();
                print('Test read successful: ${readDoc.exists}');
                
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Firestore read/write OK')),
                );
              } catch (e) {
                print('Firestore test failed: $e');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Firestore error: $e')),
                );
              }
            },
            tooltip: 'Test Connection',
          ),
          IconButton(
            icon: const Icon(Icons.add_circle),
            onPressed: () async {
              // Add a test plant directly
              try {
                final userId = _firebaseService.currentUser?.uid;
                if (userId != null) {
                  await _firebaseService.addPlant({
                    'userId': userId,
                    'plantName': 'Test Plant',
                    'commonName': 'Rose',
                    'scientificName': 'Rosa rubiginosa',
                    'photoUrl': '',
                    'location': 'Test Garden',
                    'careLevel': 'Medium',
                    'enableWateringReminders': true,
                    'notes': 'Test plant for debugging',
                    'identificationConfidence': 95,
                    'dateAdded': DateTime.now(),
                    'createdAt': DateTime.now(),
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Test plant added!')),
                  );
                }
              } catch (e) {
                print('Add test plant failed: $e');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Add failed: $e')),
                );
              }
            },
            tooltip: 'Add Test Plant',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(icon: Icon(Icons.list), text: 'List'),
            Tab(icon: Icon(Icons.map), text: 'Map'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // List View Tab
          _buildListView(userId),
          // Map View Tab
          _buildMapView(userId),
        ],
      ),
    );
  }

  Widget _buildListView(String userId) {
    return StreamBuilder<QuerySnapshot>(
        stream: _firebaseService.getUserPlants(userId),
        builder: (context, snapshot) {
          // Debug information
          print('Stream state: ${snapshot.connectionState}');
          print('Has error: ${snapshot.hasError}');
          print('Error: ${snapshot.error}');
          print('Has data: ${snapshot.hasData}');
          print('Data: ${snapshot.data?.docs.length ?? 0} documents');
          
          // Show loading only if waiting AND no data yet
          if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading your garden...'),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, size: 64, color: Colors.red[300]),
                  SizedBox(height: 16),
                  Text('Error loading plants'),
                  Text('${snapshot.error}', style: TextStyle(fontSize: 12)),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => setState(() {}),
                    child: Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final plants = snapshot.data?.docs ?? [];

          if (plants.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.local_florist,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Your garden is empty',
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Start by identifying a plant!',
                    style: TextStyle(
                      color: Colors.grey[500],
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Identify Plant'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.8,
              ),
              itemCount: plants.length,
              itemBuilder: (context, index) {
                final plantDoc = plants[index];
                final plant = plantDoc.data() as Map<String, dynamic>;
                
                return _PlantCard(
                  plant: plant,
                  plantId: plantDoc.id,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PlantDetailScreen(
                          plant: plant,
                          plantId: plantDoc.id,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      );
  }

  Widget _buildMapView(String userId) {
    return FutureBuilder<List<PlantModel>>(
      future: _firebaseService.getUserPlants(userId).first.then((snapshot) =>
          snapshot.docs.map((doc) => PlantModel.fromFirestore(doc)).toList()),
      builder: (context, snapshot) {
        print('Map view - Connection state: ${snapshot.connectionState}');
        print('Map view - Has data: ${snapshot.hasData}');
        print('Map view - Has error: ${snapshot.hasError}');
        print('Map view - Data: ${snapshot.data?.length ?? 0} plants');

        // Show loading only while waiting for data
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Loading plants for map...'),
              ],
            ),
          );
        }

        if (snapshot.hasError) {
          print('Map view error: ${snapshot.error}');
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text('Error: ${snapshot.error}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    setState(() {}); // Retry
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.map_outlined, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('No plants to place on map'),
                SizedBox(height: 8),
                Text(
                  'Add some plants first, then come back to place them on your yard map!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        final plants = snapshot.data!;

        print('Map view - Created ${plants.length} plant models');

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: YardMapWidget(
            plants: plants,
            userId: userId,
          ),
        );
      },
    );
  }
}

class _PlantCard extends StatelessWidget {
  final Map<String, dynamic> plant;
  final String plantId;
  final VoidCallback onTap;

  const _PlantCard({
    required this.plant,
    required this.plantId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final plantName = plant['plantName'] ?? plant['commonName'] ?? 'Unknown Plant';
    final location = plant['location'] ?? '';
    final photoUrl = plant['photoUrl'] ?? '';
    final careLevel = plant['careLevel'] ?? 'Medium';
    final lastWatered = plant['lastWatered'] as Timestamp?;
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Plant Image
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                  color: Colors.grey[200],
                ),
                child: photoUrl.isNotEmpty
                    ? ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                        child: Image.network(
                          photoUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.local_florist,
                              size: 40,
                              color: Colors.grey[400],
                            );
                          },
                        ),
                      )
                    : Icon(
                        Icons.local_florist,
                        size: 40,
                        color: Colors.grey[400],
                      ),
              ),
            ),
            
            // Plant Info
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plantName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (location.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        location,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const Spacer(),
                    Row(
                      children: [
                        _CareIndicator(level: careLevel),
                        const Spacer(),
                        if (lastWatered != null)
                          Icon(
                            Icons.water_drop,
                            size: 16,
                            color: _getWateringColor(lastWatered),
                          ),
                      ],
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

  Color _getWateringColor(Timestamp lastWatered) {
    final daysSince = DateTime.now().difference(lastWatered.toDate()).inDays;
    if (daysSince < 3) return Colors.green;
    if (daysSince < 7) return Colors.orange;
    return Colors.red;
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
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        level,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}