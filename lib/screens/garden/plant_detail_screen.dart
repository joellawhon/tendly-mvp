import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import '../../services/firebase_service.dart';

class PlantDetailScreen extends StatefulWidget {
  final Map<String, dynamic> plant;
  final String plantId;

  const PlantDetailScreen({
    super.key,
    required this.plant,
    required this.plantId,
  });

  @override
  State<PlantDetailScreen> createState() => _PlantDetailScreenState();
}

class _PlantDetailScreenState extends State<PlantDetailScreen> {
  final _firebaseService = FirebaseService();
  late Map<String, dynamic> _plant;
  String? _aiGuidance;
  bool _loadingGuidance = false;

  @override
  void initState() {
    super.initState();
    _plant = Map.from(widget.plant);
  }

  Future<void> _markAsWatered() async {
    try {
      // Use the new Firebase service method that records engagement
      await _firebaseService.waterPlant(widget.plantId, _plant['name'] ?? 'Plant');
      
      final now = DateTime.now();
      final nextWatering = _calculateNextWatering(now, _plant['careLevel'] ?? 'Medium');
      
      setState(() {
        _plant['lastWatered'] = now.toIso8601String();
        _plant['nextWateringDue'] = nextWatering.toIso8601String();
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.water_drop, color: Colors.white),
                const SizedBox(width: 8),
                Text('${_plant['name']} watered! 💧 Keep up your care streak!'),
              ],
            ),
            backgroundColor: Colors.blue.shade600,
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: 'Dashboard',
              textColor: Colors.white,
              onPressed: () {
                Navigator.of(context).pushReplacementNamed('/dashboard');
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating: $e')),
        );
      }
    }
  }

  DateTime _calculateNextWatering(DateTime lastWatered, String careLevel) {
    int days;
    switch (careLevel.toLowerCase()) {
      case 'high':
        days = 2; // High maintenance plants need water every 2 days
        break;
      case 'low':
        days = 7; // Low maintenance plants need water weekly
        break;
      default:
        days = 4; // Medium maintenance plants need water every 4 days
    }
    return lastWatered.add(Duration(days: days));
  }

  Future<void> _generateCareGuidance() async {
    setState(() => _loadingGuidance = true);
    
    try {
      // Get user location
      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.low,
        );
      } catch (e) {
        // Location permission denied or unavailable
      }
      
      final guidance = await _firebaseService.generateCareGuidance(
        plantSpecies: _plant['commonName'] ?? _plant['plantName'] ?? 'Unknown Plant',
        scientificName: _plant['scientificName'],
        userLocation: _plant['location'],
        careGoal: _getCareGoal(),
        latitude: position?.latitude,
        longitude: position?.longitude,
      );
      
      setState(() {
        _aiGuidance = guidance['guidance'];
        _loadingGuidance = false;
      });
    } catch (e) {
      setState(() => _loadingGuidance = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to generate guidance: $e')),
        );
      }
    }
  }

  String _getCareGoal() {
    final careLevel = _plant['careLevel']?.toString().toLowerCase() ?? 'medium';
    switch (careLevel) {
      case 'low':
        return 'low maintenance care';
      case 'high':
        return 'vibrant, healthy growth';
      default:
        return 'healthy, steady growth';
    }
  }

  @override
  Widget build(BuildContext context) {
    final plantName = _plant['plantName'] ?? _plant['commonName'] ?? 'Unknown Plant';
    final scientificName = _plant['scientificName'] ?? '';
    final location = _plant['location'] ?? '';
    final photoUrl = _plant['photoUrl'] ?? '';
    final careLevel = _plant['careLevel'] ?? 'Medium';
    final notes = _plant['notes'] ?? '';
    final lastWatered = _plant['lastWatered'] as Timestamp?;
    final nextWateringDue = _plant['nextWateringDue'] as Timestamp?;
    final confidence = _plant['identificationConfidence'] ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(plantName),
        backgroundColor: Colors.green.shade600,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // TODO: Add edit functionality
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Plant Image
            Container(
              height: 250,
              width: double.infinity,
              color: Colors.grey[200],
              child: photoUrl.isNotEmpty
                  ? Image.network(
                      photoUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.local_florist,
                          size: 80,
                          color: Colors.grey[400],
                        );
                      },
                    )
                  : Icon(
                      Icons.local_florist,
                      size: 80,
                      color: Colors.grey[400],
                    ),
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Plant Name and Scientific Name
                  Text(
                    plantName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (scientificName.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      scientificName,
                      style: TextStyle(
                        fontSize: 16,
                        fontStyle: FontStyle.italic,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),

                  // Care Information Cards
                  _InfoCard(
                    title: 'Care Information',
                    children: [
                      _InfoRow(
                        icon: Icons.location_on,
                        label: 'Location',
                        value: location.isNotEmpty ? location : 'Not specified',
                      ),
                      _InfoRow(
                        icon: Icons.trending_up,
                        label: 'Care Level',
                        value: careLevel,
                        valueColor: _getCareColor(careLevel),
                      ),
                      _InfoRow(
                        icon: Icons.verified,
                        label: 'ID Confidence',
                        value: '${confidence}%',
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Watering Information
                  _InfoCard(
                    title: 'Watering Schedule',
                    children: [
                      if (lastWatered != null) ...[
                        _InfoRow(
                          icon: Icons.water_drop,
                          label: 'Last Watered',
                          value: _formatDate(lastWatered.toDate()),
                        ),
                        if (nextWateringDue != null)
                          _InfoRow(
                            icon: Icons.schedule,
                            label: 'Next Watering',
                            value: _formatDate(nextWateringDue.toDate()),
                            valueColor: _getWateringStatusColor(nextWateringDue.toDate()),
                          ),
                      ] else
                        const _InfoRow(
                          icon: Icons.water_drop_outlined,
                          label: 'Watering',
                          value: 'Not tracked yet',
                        ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Water Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _markAsWatered,
                      icon: const Icon(Icons.water_drop),
                      label: const Text('Mark as Watered'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // AI Care Guidance Button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _loadingGuidance ? null : _generateCareGuidance,
                      icon: _loadingGuidance 
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.auto_awesome),
                      label: Text(_loadingGuidance ? 'Generating...' : 'Get AI Care Guidance'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: Colors.green.shade600),
                        foregroundColor: Colors.green.shade600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // AI Guidance Display
                  if (_aiGuidance != null)
                    _InfoCard(
                      title: '🤖 Personalized Care Guidance',
                      children: [
                        Text(
                          _aiGuidance!,
                          style: const TextStyle(height: 1.5),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Generated with current weather and your location',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),

                  if (_aiGuidance != null) const SizedBox(height: 16),

                  // Care Tips
                  _InfoCard(
                    title: 'Care Tips',
                    children: [
                      Text(_getCareTips(careLevel)),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Notes
                  if (notes.isNotEmpty)
                    _InfoCard(
                      title: 'Your Notes',
                      children: [
                        Text(notes),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getCareColor(String careLevel) {
    switch (careLevel.toLowerCase()) {
      case 'low':
        return Colors.green;
      case 'high':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  Color _getWateringStatusColor(DateTime nextWatering) {
    final now = DateTime.now();
    if (nextWatering.isBefore(now)) {
      return Colors.red; // Overdue
    } else if (nextWatering.difference(now).inDays <= 1) {
      return Colors.orange; // Due soon
    }
    return Colors.green; // Fine
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;
    
    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Yesterday';
    } else if (difference < 7) {
      return '$difference days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  String _getCareTips(String careLevel) {
    switch (careLevel.toLowerCase()) {
      case 'low':
        return 'This plant is low maintenance! Water weekly and ensure it gets indirect sunlight. Perfect for beginners!';
      case 'high':
        return 'This plant needs regular attention. Water every 2-3 days, ensure proper drainage, and monitor for pests. Keep humidity levels stable.';
      default:
        return 'This plant needs moderate care. Water when soil feels dry (typically every 4-5 days). Provide bright, indirect light and good air circulation.';
    }
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _InfoCard({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: Colors.grey[600],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: valueColor ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}