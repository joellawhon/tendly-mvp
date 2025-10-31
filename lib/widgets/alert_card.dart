import 'package:flutter/material.dart';
import '../models/alert_model.dart';

class AlertCard extends StatelessWidget {
  final AlertModel alert;

  const AlertCard({super.key, required this.alert});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _getAlertColor(alert.type),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          Icon(
            _getAlertIcon(alert.type),
            color: _getIconColor(alert.type),
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              alert.message,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getAlertColor(String type) {
    switch (type) {
      case 'skip_watering':
        return Colors.blue[50]!;
      case 'high_uv':
        return Colors.orange[50]!;
      case 'low_humidity':
        return Colors.red[50]!;
      default:
        return Colors.grey[100]!;
    }
  }

  IconData _getAlertIcon(String type) {
    switch (type) {
      case 'skip_watering':
        return Icons.water_drop;
      case 'high_uv':
        return Icons.wb_sunny;
      case 'low_humidity':
        return Icons.opacity;
      default:
        return Icons.notifications;
    }
  }

  Color _getIconColor(String type) {
    switch (type) {
      case 'skip_watering':
        return Colors.blue;
      case 'high_uv':
        return Colors.orange;
      case 'low_humidity':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
