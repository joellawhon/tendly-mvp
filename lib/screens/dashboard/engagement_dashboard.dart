import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../theme/pyramid_theme.dart';
import '../../services/smart_notification_service.dart';
import '../garden/my_garden_screen.dart';
import '../onboarding/photo_upload_screen.dart';

class EngagementDashboard extends StatefulWidget {
  const EngagementDashboard({super.key});

  @override
  State<EngagementDashboard> createState() => _EngagementDashboardState();
}

class _EngagementDashboardState extends State<EngagementDashboard> {
  Map<String, dynamic> _metrics = {};
  List<Map<String, dynamic>> _recentActivities = [];
  List<Map<String, dynamic>> _recommendations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
    _scheduleSmartNotifications();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);
    
    try {
      await Future.wait([
        _loadMetrics(),
        _loadRecentActivities(),
        _loadRecommendations(),
      ]);
    } catch (e) {
      debugPrint('Error loading dashboard data: $e');
    }
    
    setState(() => _isLoading = false);
  }

  Future<void> _loadMetrics() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      // Get plant count
      final plantsSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('plants')
          .get();

      // Calculate care streak
      int careStreak = await _calculateCareStreak();
      
      // Calculate plants watered this week
      int plantsWateredThisWeek = await _getPlantsWateredThisWeek();
      
      // Calculate average plant health score
      double avgHealthScore = await _calculateAverageHealthScore();
      
      // Get engagement metrics
      Map<String, int> engagementMetrics = await _getEngagementMetrics();

      _metrics = {
        'totalPlants': plantsSnapshot.docs.length,
        'careStreak': careStreak,
        'plantsWateredThisWeek': plantsWateredThisWeek,
        'averageHealthScore': avgHealthScore,
        'weeklyEngagement': engagementMetrics['weeklyActions'] ?? 0,
        'totalCareActions': engagementMetrics['totalActions'] ?? 0,
      };
    } catch (e) {
      debugPrint('Error loading metrics: $e');
    }
  }

  Future<int> _calculateCareStreak() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 0;

    try {
      final now = DateTime.now();
      final engagementSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('engagement_metrics')
          .where('action', isEqualTo: 'plant_watered')
          .orderBy('timestamp', descending: true)
          .limit(30)
          .get();

      if (engagementSnapshot.docs.isEmpty) return 0;

      int streak = 0;
      DateTime currentDate = DateTime(now.year, now.month, now.day);
      
      // Group actions by date
      Map<String, bool> actionsByDate = {};
      for (var doc in engagementSnapshot.docs) {
        final timestamp = (doc.data()['timestamp'] as Timestamp).toDate();
        final dateKey = '${timestamp.year}-${timestamp.month}-${timestamp.day}';
        actionsByDate[dateKey] = true;
      }

      // Count consecutive days with actions
      for (int i = 0; i < 30; i++) {
        final checkDate = currentDate.subtract(Duration(days: i));
        final dateKey = '${checkDate.year}-${checkDate.month}-${checkDate.day}';
        
        if (actionsByDate.containsKey(dateKey)) {
          streak++;
        } else {
          break;
        }
      }

      return streak;
    } catch (e) {
      debugPrint('Error calculating care streak: $e');
      return 0;
    }
  }

  Future<int> _getPlantsWateredThisWeek() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 0;

    try {
      final weekAgo = DateTime.now().subtract(const Duration(days: 7));
      final plantsSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('plants')
          .get();

      int wateredCount = 0;
      for (var plantDoc in plantsSnapshot.docs) {
        final lastWatered = plantDoc.data()['lastWatered'];
        if (lastWatered != null) {
          final lastWateredDate = DateTime.parse(lastWatered);
          if (lastWateredDate.isAfter(weekAgo)) {
            wateredCount++;
          }
        }
      }

      return wateredCount;
    } catch (e) {
      debugPrint('Error getting plants watered this week: $e');
      return 0;
    }
  }

  Future<double> _calculateAverageHealthScore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 0.0;

    try {
      final plantsSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('plants')
          .get();

      if (plantsSnapshot.docs.isEmpty) return 0.0;

      double totalScore = 0.0;
      int plantCount = 0;

      for (var plantDoc in plantsSnapshot.docs) {
        final healthScore = _calculatePlantHealthScore(plantDoc.data());
        totalScore += healthScore;
        plantCount++;
      }

      return plantCount > 0 ? totalScore / plantCount : 0.0;
    } catch (e) {
      debugPrint('Error calculating average health score: $e');
      return 0.0;
    }
  }

  double _calculatePlantHealthScore(Map<String, dynamic> plantData) {
    double score = 50.0; // Base score
    
    final lastWatered = plantData['lastWatered'];
    final dateAdded = plantData['dateAdded'];
    
    if (lastWatered != null) {
      final lastWateredDate = DateTime.parse(lastWatered);
      final daysSinceWatered = DateTime.now().difference(lastWateredDate).inDays;
      
      // Score based on watering consistency
      if (daysSinceWatered <= 7) {
        score += 30;
      } else if (daysSinceWatered <= 14) {
        score += 15;
      } else {
        score -= 20;
      }
    }
    
    if (dateAdded != null) {
      final addedDate = DateTime.parse(dateAdded);
      final daysSinceAdded = DateTime.now().difference(addedDate).inDays;
      
      // Bonus for plant longevity
      score += (daysSinceAdded / 7) * 2; // 2 points per week
    }
    
    // Bonus for having care instructions
    if (plantData['careInstructions'] != null && 
        plantData['careInstructions'].toString().length > 50) {
      score += 10;
    }
    
    return score.clamp(0.0, 100.0);
  }

  Future<Map<String, int>> _getEngagementMetrics() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return {'weeklyActions': 0, 'totalActions': 0};

    try {
      final weekAgo = Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 7)));
      
      // Weekly actions
      final weeklySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('engagement_metrics')
          .where('timestamp', isGreaterThan: weekAgo)
          .get();

      // Total actions
      final totalSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('engagement_metrics')
          .get();

      return {
        'weeklyActions': weeklySnapshot.docs.length,
        'totalActions': totalSnapshot.docs.length,
      };
    } catch (e) {
      debugPrint('Error getting engagement metrics: $e');
      return {'weeklyActions': 0, 'totalActions': 0};
    }
  }

  Future<void> _loadRecentActivities() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final activitiesSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('engagement_metrics')
          .orderBy('timestamp', descending: true)
          .limit(10)
          .get();

      _recentActivities = activitiesSnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      debugPrint('Error loading recent activities: $e');
    }
  }

  Future<void> _loadRecommendations() async {
    _recommendations = [
      {
        'type': 'watering',
        'title': 'Check soil moisture',
        'description': 'Stick your finger 1-2 inches into soil. Water if dry.',
        'icon': Icons.water_drop,
        'color': Colors.blue,
      },
      {
        'type': 'light',
        'title': 'Rotate your plants',
        'description': 'Turn plants weekly for even growth and sun exposure.',
        'icon': Icons.rotate_right,
        'color': Colors.orange,
      },
      {
        'type': 'health',
        'title': 'Inspect for pests',
        'description': 'Check leaves for signs of insects or disease.',
        'icon': Icons.search,
        'color': Colors.green,
      },
      {
        'type': 'discovery',
        'title': 'Add seasonal plants',
        'description': 'Perfect time to plant herbs that thrive in your area.',
        'icon': Icons.add_circle,
        'color': Colors.purple,
      },
    ];
  }

  Future<void> _scheduleSmartNotifications() async {
    try {
      await SmartNotificationService.scheduleSmartNotifications();
    } catch (e) {
      debugPrint('Error scheduling notifications: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BrandWidgets.gradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Custom branded header
              _buildBrandedHeader(),
              
              // Main content
              Expanded(
                child: _isLoading
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              color: BrandColors.darkPurple,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Growing your garden dashboard...',
                              style: BrandTextStyles.bodyLarge.copyWith(
                                color: BrandColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadDashboardData,
                        color: BrandColors.darkPurple,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Welcome message with emotional connection
                              _buildWelcomeMessage(),
                              const SizedBox(height: 24),
                              
                              // Metrics Cards
                              _buildMetricsSection(),
                              const SizedBox(height: 24),
                              
                              // Progress Tracking
                              _buildProgressSection(),
                              const SizedBox(height: 24),
                              
                              // Smart Recommendations
                              _buildRecommendationsSection(),
                              const SizedBox(height: 24),
                              
                              // Recent Activities
                              _buildActivitiesSection(),
                              const SizedBox(height: 24),
                              
                              // Quick Actions
                              _buildQuickActionsSection(),
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBrandedHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: BrandColors.primaryGradient,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: BrandColors.darkPurple.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: BrandColors.onPrimary.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.local_florist,
              color: BrandColors.onPrimary,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Garden Dashboard',
                  style: BrandTextStyles.heading2.copyWith(
                    color: BrandColors.onPrimary,
                  ),
                ),
                Text(
                  'Your plants are thriving!',
                  style: BrandTextStyles.bodyMedium.copyWith(
                    color: BrandColors.onPrimary.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.notifications, color: BrandColors.onPrimary),
            onPressed: () => _showNotificationSettings(context),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeMessage() {
    final totalPlants = _metrics['totalPlants'] ?? 0;
    final careStreak = _metrics['careStreak'] ?? 0;
    
    String welcomeText;
    String subText;
    IconData icon;
    Color accentColor;
    
    if (totalPlants == 0) {
      welcomeText = "Ready to start your garden journey?";
      subText = "Add your first plant and watch your green thumb grow!";
      icon = Icons.eco;
      accentColor = BrandColors.orange;
    } else if (careStreak >= 7) {
      welcomeText = "You're on fire! 🔥";
      subText = "Amazing ${careStreak}-day care streak! Your plants love you.";
      icon = Icons.local_fire_department;
      accentColor = BrandColors.orange;
    } else if (careStreak >= 3) {
      welcomeText = "Great job caring for your plants!";
      subText = "Keep up the ${careStreak}-day streak - you're building great habits.";
      icon = Icons.trending_up;
      accentColor = BrandColors.darkPurple;
    } else {
      welcomeText = "Welcome back, gardener!";
      subText = "Your ${totalPlants} plant${totalPlants > 1 ? 's are' : ' is'} waiting for some love.";
      icon = Icons.favorite;
      accentColor = BrandColors.darkPurple;
    }
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: BrandColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: BrandColors.greyBrown.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: accentColor, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  welcomeText,
                  style: BrandTextStyles.heading3.copyWith(
                    color: BrandColors.darkPurple,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subText,
                  style: BrandTextStyles.bodyMedium.copyWith(
                    color: BrandColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Garden Stats',
          style: BrandTextStyles.heading2.copyWith(
            color: BrandColors.darkPurple,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.5,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          children: [
            _buildMetricCard(
              title: 'Plants',
              value: '${_metrics['totalPlants'] ?? 0}',
              icon: Icons.local_florist,
              color: BrandColors.darkPurple,
              gradient: BrandColors.primaryGradient,
            ),
            _buildMetricCard(
              title: 'Care Streak',
              value: '${_metrics['careStreak'] ?? 0} days',
              icon: Icons.local_fire_department,
              color: BrandColors.orange,
              gradient: BrandColors.accentGradient,
            ),
            _buildMetricCard(
              title: 'Watered This Week',
              value: '${_metrics['plantsWateredThisWeek'] ?? 0}',
              icon: Icons.water_drop,
              color: BrandColors.lightGreen,
              gradient: BrandColors.successGradient,
            ),
            _buildMetricCard(
              title: 'Health Score',
              value: '${(_metrics['averageHealthScore'] ?? 0.0).round()}%',
              icon: Icons.favorite,
              color: BrandColors.orange,
              gradient: BrandColors.accentGradient,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required LinearGradient gradient,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: BrandColors.onPrimary, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: BrandTextStyles.heading3.copyWith(
                color: BrandColors.onPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: BrandTextStyles.bodySmall.copyWith(
                color: BrandColors.onPrimary.withOpacity(0.9),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressSection() {
    final healthScore = _metrics['averageHealthScore'] ?? 0.0;
    final careStreak = _metrics['careStreak'] ?? 0;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Progress Tracking',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            // Health Score Progress
            Row(
              children: [
                const Icon(Icons.favorite, color: Colors.red),
                const SizedBox(width: 8),
                const Text('Garden Health'),
                const Spacer(),
                Text('${healthScore.round()}%'),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: healthScore / 100,
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation<Color>(
                healthScore >= 80 ? Colors.green : 
                healthScore >= 60 ? Colors.orange : Colors.red,
              ),
            ),
            const SizedBox(height: 16),
            
            // Care Streak
            Row(
              children: [
                Icon(Icons.local_fire_department, color: Colors.orange.shade700),
                const SizedBox(width: 8),
                const Text('Care Streak'),
                const Spacer(),
                Text('$careStreak days'),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              careStreak >= 7
                  ? 'Amazing! You\'re building great plant care habits!'
                  : 'Keep caring for your plants daily to build your streak!',
              style: TextStyle(
                fontSize: 12,
                color: careStreak >= 7 ? Colors.green : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Smart Recommendations',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        ...(_recommendations.map((rec) => Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: rec['color'].withOpacity(0.2),
              child: Icon(rec['icon'], color: rec['color']),
            ),
            title: Text(rec['title']),
            subtitle: Text(rec['description']),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => _handleRecommendationTap(rec),
          ),
        ))),
      ],
    );
  }

  Widget _buildActivitiesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Activities',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Card(
          child: _recentActivities.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('No recent activities. Start caring for your plants!'),
                )
              : Column(
                  children: _recentActivities.take(5).map((activity) {
                    return ListTile(
                      leading: Icon(_getActivityIcon(activity['action'])),
                      title: Text(_getActivityTitle(activity)),
                      subtitle: Text(_getActivityTime(activity)),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildQuickActionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const MyGardenScreen()),
                  );
                },
                icon: const Icon(Icons.local_florist),
                label: const Text('My Garden'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const PhotoUploadScreen()),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Add Plant'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.green.shade700,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _handleRecommendationTap(Map<String, dynamic> recommendation) {
    // Record engagement
    _recordEngagement('recommendation_tapped', recommendation['type']);
    
    // Show detailed recommendation
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(recommendation['title']),
        content: Text(recommendation['description']),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }

  IconData _getActivityIcon(String action) {
    switch (action) {
      case 'plant_watered':
        return Icons.water_drop;
      case 'plant_added':
        return Icons.add_circle;
      case 'notification_acted':
        return Icons.notifications_active;
      default:
        return Icons.circle;
    }
  }

  String _getActivityTitle(Map<String, dynamic> activity) {
    switch (activity['action']) {
      case 'plant_watered':
        return 'Watered a plant';
      case 'plant_added':
        return 'Added new plant';
      case 'notification_acted':
        return 'Responded to care alert';
      default:
        return 'Garden activity';
    }
  }

  String _getActivityTime(Map<String, dynamic> activity) {
    final timestamp = activity['timestamp'] as Timestamp?;
    if (timestamp == null) return 'Unknown time';
    
    final date = timestamp.toDate();
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    }
  }

  void _showNotificationSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Smart Notifications'),
        content: const Text(
          'Smart notifications help you:\n\n'
          '• Know when to water plants\n'
          '• Skip watering when rain is expected\n'
          '• Remember seasonal care tasks\n'
          '• Discover new plants for your garden\n\n'
          'Notifications are scheduled automatically based on your plants and local weather.',
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await SmartNotificationService.cancelAllNotifications();
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('All notifications disabled')),
              );
            },
            child: const Text('Disable All'),
          ),
          ElevatedButton(
            onPressed: () async {
              await SmartNotificationService.scheduleSmartNotifications();
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Smart notifications enabled!')),
              );
            },
            child: const Text('Enable'),
          ),
        ],
      ),
    );
  }

  Future<void> _recordEngagement(String action, String? details) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('engagement_metrics')
          .add({
        'action': action,
        'details': details,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error recording engagement: $e');
    }
  }
}