import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/firebase_service.dart';
import '../../models/plant_model.dart';
import '../../models/alert_model.dart';
import '../../widgets/plant_card.dart';
import '../../widgets/alert_card.dart';
import '../onboarding/photo_upload_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _firebaseService = FirebaseService();

  @override
  Widget build(BuildContext context) {
    final userId = _firebaseService.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Garden'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await _firebaseService.signOut();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {});
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stats cards
                _buildStatsSection(userId),
                const SizedBox(height: 24),
                
                // Today's alerts
                _buildAlertsSection(userId),
                const SizedBox(height: 24),
                
                // My plants
                _buildPlantsSection(userId),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const PhotoUploadScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add_a_photo),
        label: const Text('Add Plant'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Widget _buildStatsSection(String userId) {
    return StreamBuilder<QuerySnapshot>(
      stream: _firebaseService.getUserPlants(userId),
      builder: (context, plantsSnapshot) {
        final plantsCount = plantsSnapshot.hasData ? plantsSnapshot.data!.docs.length : 0;
        
        return FutureBuilder<DocumentSnapshot>(
          future: _firebaseService.getUserProfile(userId),
          builder: (context, profileSnapshot) {
            final stats = profileSnapshot.hasData 
                ? (profileSnapshot.data!.data() as Map<String, dynamic>?)
                : null;
            final streakDays = stats?['stats']?['streakDays'] ?? 0;
            final tasksCompleted = stats?['stats']?['tasksCompleted'] ?? 0;

        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                icon: Icons.local_florist,
                value: plantsCount.toString(),
                label: 'Plants',
                color: Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                icon: Icons.local_fire_department,
                value: streakDays.toString(),
                label: 'Day Streak',
                color: Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                icon: Icons.check_circle,
                value: tasksCompleted.toString(),
                label: 'Tasks Done',
                color: Colors.blue,
              ),
            ),
          ],
        );
          },
        );
      },
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertsSection(String userId) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Today\'s Alerts',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        
        StreamBuilder<QuerySnapshot>(
          stream: _firebaseService.getUserAlerts(userId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.grey[400]),
                    const SizedBox(width: 12),
                    Text(
                      'No alerts today — you\'re all set!',
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                  ],
                ),
              );
            }

            final alerts = snapshot.data!.docs
                .map((doc) => AlertModel.fromFirestore(doc))
                .toList();

            return Column(
              children: alerts.map((alert) => AlertCard(alert: alert)).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildPlantsSection(String userId) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'My Plants',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        
        StreamBuilder<QuerySnapshot>(
          stream: _firebaseService.getUserPlants(userId),
          builder: (context, snapshot) {
            // Debug information
            print('Dashboard - Stream state: ${snapshot.connectionState}');
            print('Dashboard - Has error: ${snapshot.hasError}');
            print('Dashboard - Error: ${snapshot.error}');
            print('Dashboard - Has data: ${snapshot.hasData}');
            print('Dashboard - Data: ${snapshot.data?.docs.length ?? 0} documents');
            print('Dashboard - User ID: $userId');
            
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(Icons.error, size: 64, color: Colors.red[300]),
                    SizedBox(height: 16),
                    Text('Error loading plants: ${snapshot.error}'),
                    SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => setState(() {}),
                      child: Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No plants yet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap the button below to add your first plant',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              );
            }

            final plants = snapshot.data!.docs
                .map((doc) => PlantModel.fromFirestore(doc))
                .toList();

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.8,
              ),
              itemCount: plants.length,
              itemBuilder: (context, index) {
                return PlantCard(plant: plants[index]);
              },
            );
          },
        ),
      ],
    );
  }
}
