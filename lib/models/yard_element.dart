import 'package:flutter/material.dart';

/// Represents a draggable element in the yard builder
class YardElement {
  final String id;
  final YardElementType type;
  Offset position;
  Size size;
  Color color;
  String label;

  YardElement({
    required this.id,
    required this.type,
    required this.position,
    required this.size,
    required this.color,
    required this.label,
  });

  /// Convert to JSON for Firestore storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.toString().split('.').last,
      'x': position.dx,
      'y': position.dy,
      'width': size.width,
      'height': size.height,
      'color': color.value,
      'label': label,
    };
  }

  /// Create from JSON (Firestore document)
  factory YardElement.fromJson(Map<String, dynamic> json) {
    return YardElement(
      id: json['id'] as String,
      type: YardElementType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => YardElementType.lawn,
      ),
      position: Offset(
        (json['x'] as num).toDouble(),
        (json['y'] as num).toDouble(),
      ),
      size: Size(
        (json['width'] as num).toDouble(),
        (json['height'] as num).toDouble(),
      ),
      color: Color(json['color'] as int),
      label: json['label'] as String,
    );
  }

  /// Create a copy with modified properties
  YardElement copyWith({
    String? id,
    YardElementType? type,
    Offset? position,
    Size? size,
    Color? color,
    String? label,
  }) {
    return YardElement(
      id: id ?? this.id,
      type: type ?? this.type,
      position: position ?? this.position,
      size: size ?? this.size,
      color: color ?? this.color,
      label: label ?? this.label,
    );
  }
}

/// Types of elements that can be added to the yard
enum YardElementType {
  house,
  tree,
  patio,
  path,
  lawn,
  garden,
  pool,
  fence,
}

/// Extension to get default properties for each element type
extension YardElementTypeExtension on YardElementType {
  IconData get icon {
    switch (this) {
      case YardElementType.house:
        return Icons.home;
      case YardElementType.tree:
        return Icons.park;
      case YardElementType.patio:
        return Icons.deck;
      case YardElementType.path:
        return Icons.route;
      case YardElementType.lawn:
        return Icons.grass;
      case YardElementType.garden:
        return Icons.local_florist;
      case YardElementType.pool:
        return Icons.pool;
      case YardElementType.fence:
        return Icons.fence;
    }
  }

  Color get defaultColor {
    switch (this) {
      case YardElementType.house:
        return Colors.brown.shade300;
      case YardElementType.tree:
        return Colors.green.shade700;
      case YardElementType.patio:
        return Colors.grey.shade400;
      case YardElementType.path:
        return Colors.brown.shade200;
      case YardElementType.lawn:
        return Colors.green.shade300;
      case YardElementType.garden:
        return Colors.pink.shade200;
      case YardElementType.pool:
        return Colors.blue.shade300;
      case YardElementType.fence:
        return Colors.brown.shade700;
    }
  }

  Size get defaultSize {
    switch (this) {
      case YardElementType.house:
        return const Size(100, 100);
      case YardElementType.tree:
        return const Size(60, 60);
      case YardElementType.patio:
        return const Size(120, 80);
      case YardElementType.path:
        return const Size(40, 120);
      case YardElementType.lawn:
        return const Size(150, 100);
      case YardElementType.garden:
        return const Size(80, 80);
      case YardElementType.pool:
        return const Size(100, 60);
      case YardElementType.fence:
        return const Size(150, 10);
    }
  }

  String get displayName {
    switch (this) {
      case YardElementType.house:
        return 'House';
      case YardElementType.tree:
        return 'Tree';
      case YardElementType.patio:
        return 'Patio';
      case YardElementType.path:
        return 'Path';
      case YardElementType.lawn:
        return 'Lawn';
      case YardElementType.garden:
        return 'Garden';
      case YardElementType.pool:
        return 'Pool';
      case YardElementType.fence:
        return 'Fence';
    }
  }
}
