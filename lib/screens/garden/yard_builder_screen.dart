import 'package:flutter/material.dart';
import '../models/yard_element.dart';
import '../widgets/draggable_yard_element.dart';
import '../services/firebase_service.dart';
import 'dart:math';

/// Interactive yard builder screen with drag-and-drop elements
class YardBuilderScreen extends StatefulWidget {
  final String userId;
  final String? layoutType; // 'default', 'upload', or 'satellite'

  const YardBuilderScreen({
    Key? key,
    required this.userId,
    this.layoutType = 'default',
  }) : super(key: key);

  @override
  State<YardBuilderScreen> createState() => _YardBuilderScreenState();
}

class _YardBuilderScreenState extends State<YardBuilderScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  
  // Current yard elements
  List<YardElement> _elements = [];
  
  // Undo/Redo stacks
  List<List<YardElement>> _undoStack = [];
  List<List<YardElement>> _redoStack = [];
  
  // Selected element for editing
  String? _selectedElementId;
  
  // Canvas size
  final double _canvasWidth = 400;
  final double _canvasHeight = 500;
  
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadYardLayout();
  }

  /// Load yard layout from Firestore
  Future<void> _loadYardLayout() async {
    setState(() => _isLoading = true);
    
    try {
      final yardSetup = await _firebaseService.getYardSetup(widget.userId);
      
      if (yardSetup != null && yardSetup['elements'] != null) {
        final elementsJson = yardSetup['elements'] as List<dynamic>;
        _elements = elementsJson.map((e) => YardElement.fromJson(e as Map<String, dynamic>)).toList();
        print('Loaded ${_elements.length} yard elements');
      } else {
        // No saved layout - start with demo elements
        print('No saved yard layout found, starting with demo elements');
        _addDemoElements();
      }
    } catch (e) {
      print('Error loading yard layout: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading yard: $e')),
        );
      }
      // On error, start with demo elements
      _addDemoElements();
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Add some demo elements to get started
  void _addDemoElements() {
    _elements = [
      YardElement(
        id: _generateId(),
        type: YardElementType.house,
        position: const Offset(150, 50),
        size: YardElementType.house.defaultSize,
        color: YardElementType.house.defaultColor,
        label: 'House',
      ),
      YardElement(
        id: _generateId(),
        type: YardElementType.lawn,
        position: const Offset(50, 200),
        size: YardElementType.lawn.defaultSize,
        color: YardElementType.lawn.defaultColor,
        label: 'Front Lawn',
      ),
    ];
  }

  /// Save yard layout to Firestore
  Future<void> _saveYardLayout() async {
    setState(() => _isSaving = true);
    
    try {
      final layoutData = {
        'elements': _elements.map((e) => e.toJson()).toList(),
        'lastUpdated': DateTime.now().toIso8601String(),
        'layoutType': widget.layoutType,
      };
      
      await _firebaseService.saveYardSetup(widget.userId, layoutData);
      
      print('Saved yard layout: ${_elements.length} elements');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Yard layout saved successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('Error saving yard layout: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving yard: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  /// Add a new element to the canvas
  void _addElement(YardElementType type) {
    _saveStateForUndo();
    
    final newElement = YardElement(
      id: _generateId(),
      type: type,
      position: Offset(
        _canvasWidth / 2 - type.defaultSize.width / 2,
        _canvasHeight / 2 - type.defaultSize.height / 2,
      ),
      size: type.defaultSize,
      color: type.defaultColor,
      label: type.displayName,
    );
    
    setState(() {
      _elements.add(newElement);
      _selectedElementId = newElement.id;
      _redoStack.clear(); // Clear redo stack when new action is performed
    });
  }

  /// Update element position during drag
  void _updateElementPosition(String id, Offset delta) {
    setState(() {
      final index = _elements.indexWhere((e) => e.id == id);
      if (index != -1) {
        final element = _elements[index];
        final newX = (element.position.dx + delta.dx).clamp(0.0, _canvasWidth - element.size.width);
        final newY = (element.position.dy + delta.dy).clamp(0.0, _canvasHeight - element.size.height);
        _elements[index] = element.copyWith(position: Offset(newX, newY));
      }
    });
  }

  /// Finalize element position after drag ends
  void _finalizeElementPosition(String id) {
    _saveStateForUndo();
    _redoStack.clear();
  }

  /// Select an element for editing
  void _selectElement(String id) {
    setState(() {
      _selectedElementId = id;
    });
  }

  /// Delete selected element
  void _deleteSelectedElement() {
    if (_selectedElementId == null) return;
    
    _saveStateForUndo();
    setState(() {
      _elements.removeWhere((e) => e.id == _selectedElementId);
      _selectedElementId = null;
      _redoStack.clear();
    });
  }

  /// Save current state for undo
  void _saveStateForUndo() {
    _undoStack.add(_elements.map((e) => e.copyWith()).toList());
    if (_undoStack.length > 20) {
      _undoStack.removeAt(0); // Limit undo history
    }
  }

  /// Undo last action
  void _undo() {
    if (_undoStack.isEmpty) return;
    
    setState(() {
      _redoStack.add(_elements.map((e) => e.copyWith()).toList());
      _elements = _undoStack.removeLast();
      _selectedElementId = null;
    });
  }

  /// Redo last undone action
  void _redo() {
    if (_redoStack.isEmpty) return;
    
    setState(() {
      _undoStack.add(_elements.map((e) => e.copyWith()).toList());
      _elements = _redoStack.removeLast();
      _selectedElementId = null;
    });
  }

  /// Generate unique ID for elements
  String _generateId() {
    return 'element_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(1000)}';
  }

  /// Show element editor dialog
  void _showElementEditor(YardElement element) {
    showDialog(
      context: context,
      builder: (context) => _ElementEditorDialog(
        element: element,
        onSave: (updatedElement) {
          _saveStateForUndo();
          setState(() {
            final index = _elements.indexWhere((e) => e.id == element.id);
            if (index != -1) {
              _elements[index] = updatedElement;
            }
            _redoStack.clear();
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return Column(
      children: [
        // Top action bar
        _buildActionBar(),
        
        // Element toolbar
        ElementToolbar(
          onElementSelected: _addElement,
        ),
        
        // Canvas area
        Expanded(
          child: Container(
            color: Colors.grey.shade100,
            child: Center(
              child: _buildCanvas(),
            ),
          ),
        ),
        
        // Bottom info/edit panel
        if (_selectedElementId != null) _buildEditPanel(),
      ],
    );
  }

  /// Build top action bar with undo/redo/save
  Widget _buildActionBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
      child: Row(
        children: [
          const Text(
            'Yard Builder',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.undo),
            onPressed: _undoStack.isEmpty ? null : _undo,
            tooltip: 'Undo',
          ),
          IconButton(
            icon: const Icon(Icons.redo),
            onPressed: _redoStack.isEmpty ? null : _redo,
            tooltip: 'Redo',
          ),
          if (_selectedElementId != null)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: _deleteSelectedElement,
              tooltip: 'Delete',
            ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: _isSaving ? null : _saveYardLayout,
            icon: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save),
            label: Text(_isSaving ? 'Saving...' : 'Save'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  /// Build the main canvas with grid background and elements
  Widget _buildCanvas() {
    return Container(
      width: _canvasWidth,
      height: _canvasHeight,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: Stack(
        children: [
          // Grid background
          CustomPaint(
            size: Size(_canvasWidth, _canvasHeight),
            painter: GridPainter(),
          ),
          
          // Yard elements
          ..._elements.map((element) {
            return DraggableYardElement(
              key: ValueKey(element.id),
              element: element,
              isSelected: element.id == _selectedElementId,
              onTap: () => _selectElement(element.id),
              onDragUpdate: (delta) => _updateElementPosition(element.id, delta),
              onDragEnd: () => _finalizeElementPosition(element.id),
            );
          }).toList(),
        ],
      ),
    );
  }

  /// Build edit panel for selected element
  Widget _buildEditPanel() {
    final element = _elements.firstWhere((e) => e.id == _selectedElementId);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(element.type.icon, color: element.color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  element.label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${element.size.width.toInt()}×${element.size.height.toInt()} at (${element.position.dx.toInt()}, ${element.position.dy.toInt()})',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => _showElementEditor(element),
            icon: const Icon(Icons.edit, size: 16),
            label: const Text('Edit'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),
        ],
      ),
    );
  }
}

/// Grid painter for canvas background
class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 0.5;

    const gridSize = 20.0;

    // Draw vertical lines
    for (double x = 0; x <= size.width; x += gridSize) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }

    // Draw horizontal lines
    for (double y = 0; y <= size.height; y += gridSize) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Element editor dialog
class _ElementEditorDialog extends StatefulWidget {
  final YardElement element;
  final Function(YardElement) onSave;

  const _ElementEditorDialog({
    Key? key,
    required this.element,
    required this.onSave,
  }) : super(key: key);

  @override
  State<_ElementEditorDialog> createState() => _ElementEditorDialogState();
}

class _ElementEditorDialogState extends State<_ElementEditorDialog> {
  late TextEditingController _labelController;
  late double _width;
  late double _height;
  late Color _color;

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController(text: widget.element.label);
    _width = widget.element.size.width;
    _height = widget.element.size.height;
    _color = widget.element.color;
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Element'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Label field
            TextField(
              controller: _labelController,
              decoration: const InputDecoration(
                labelText: 'Label',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            
            // Width slider
            Text('Width: ${_width.toInt()}'),
            Slider(
              value: _width,
              min: 20,
              max: 200,
              divisions: 36,
              onChanged: (value) => setState(() => _width = value),
            ),
            
            // Height slider
            Text('Height: ${_height.toInt()}'),
            Slider(
              value: _height,
              min: 20,
              max: 200,
              divisions: 36,
              onChanged: (value) => setState(() => _height = value),
            ),
            
            // Color picker (simple version)
            const Text('Color:'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                Colors.brown.shade300,
                Colors.green.shade700,
                Colors.green.shade300,
                Colors.grey.shade400,
                Colors.brown.shade200,
                Colors.pink.shade200,
                Colors.blue.shade300,
                Colors.brown.shade700,
                Colors.orange.shade300,
                Colors.purple.shade300,
              ].map((color) {
                return GestureDetector(
                  onTap: () => setState(() => _color = color),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color,
                      border: Border.all(
                        color: _color == color ? Colors.black : Colors.grey,
                        width: _color == color ? 3 : 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final updatedElement = widget.element.copyWith(
              label: _labelController.text,
              size: Size(_width, _height),
              color: _color,
            );
            widget.onSave(updatedElement);
            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
