import 'package:flutter/material.dart';
import '../models/yard_element.dart';

/// A draggable widget representing a yard element
class DraggableYardElement extends StatelessWidget {
  final YardElement element;
  final bool isSelected;
  final VoidCallback onTap;
  final Function(Offset) onDragUpdate;
  final VoidCallback onDragEnd;

  const DraggableYardElement({
    Key? key,
    required this.element,
    required this.isSelected,
    required this.onTap,
    required this.onDragUpdate,
    required this.onDragEnd,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: element.position.dx,
      top: element.position.dy,
      child: GestureDetector(
        onTap: onTap,
        onPanUpdate: (details) {
          onDragUpdate(details.delta);
        },
        onPanEnd: (_) {
          onDragEnd();
        },
        child: Container(
          width: element.size.width,
          height: element.size.height,
          decoration: BoxDecoration(
            color: element.color.withOpacity(0.8),
            border: Border.all(
              color: isSelected ? Colors.blue : Colors.black26,
              width: isSelected ? 3 : 1,
            ),
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 4,
                offset: const Offset(2, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                element.type.icon,
                size: element.size.width * 0.4,
                color: Colors.white,
              ),
              const SizedBox(height: 4),
              Text(
                element.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      color: Colors.black45,
                      offset: Offset(1, 1),
                      blurRadius: 2,
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Toolbar for selecting element types to add
class ElementToolbar extends StatelessWidget {
  final Function(YardElementType) onElementSelected;

  const ElementToolbar({
    Key? key,
    required this.onElementSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        children: YardElementType.values.map((type) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: _ToolbarButton(
              type: type,
              onTap: () => onElementSelected(type),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ToolbarButton extends StatelessWidget {
  final YardElementType type;
  final VoidCallback onTap;

  const _ToolbarButton({
    Key? key,
    required this.type,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 64,
        decoration: BoxDecoration(
          color: type.defaultColor.withOpacity(0.3),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: type.defaultColor),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(type.icon, color: type.defaultColor, size: 28),
            const SizedBox(height: 4),
            Text(
              type.displayName,
              style: TextStyle(
                fontSize: 10,
                color: type.defaultColor,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
