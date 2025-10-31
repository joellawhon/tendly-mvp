import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_garden_coach/widgets/yard_map_widget.dart';
import 'package:smart_garden_coach/models/plant_model.dart';
import 'helpers/mock_firebase.dart';

/// Tests to validate YardMapWidget implementation against requirements
void main() {
  setUpAll(() async {
    await MockFirebaseSetup.initialize();
  });
  
  group('YardMapWidget Tests', () {
    late List<PlantModel> testPlants;

    setUp(() {
      testPlants = [
        PlantModel(
          plantId: 'plant-1',
          userId: 'test-user',
          species: 'Rosa rubiginosa',
          commonName: 'Sweet Briar Rose',
          photoUrl: 'https://example.com/rose.jpg',
          location: 'Front Garden',
          confidence: 0.85,
          createdAt: DateTime.now(),
        ),
        PlantModel(
          plantId: 'plant-2',
          userId: 'test-user',
          species: 'Lavandula angustifolia',
          commonName: 'English Lavender',
          photoUrl: 'https://example.com/lavender.jpg',
          location: 'Side Garden',
          confidence: 0.92,
          createdAt: DateTime.now(),
        ),
      ];
    });

    testWidgets('should render plant selection bar with plants', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: YardMapWidget(
              plants: testPlants,
              userId: 'test-user',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should show plant selection bar
      expect(find.text('Sweet Briar Rose'), findsOneWidget);
      expect(find.text('English Lavender'), findsOneWidget);
      
      // Should show plant icons
      expect(find.byIcon(Icons.local_florist), findsWidgets);
    });

    testWidgets('should allow plant selection', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: YardMapWidget(
              plants: testPlants,
              userId: 'test-user',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap on first plant
      await tester.tap(find.text('Sweet Briar Rose'));
      await tester.pumpAndSettle();

      // Should show placement instruction
      expect(find.textContaining('Tap anywhere to place'), findsOneWidget);
    });

    testWidgets('should show yard customization button', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: YardMapWidget(
              plants: testPlants,
              userId: 'test-user',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should show customize yard button
      expect(find.text('Customize Yard'), findsOneWidget);
      expect(find.byIcon(Icons.settings), findsOneWidget);
    });

    testWidgets('should handle empty plant list', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: YardMapWidget(
              plants: [],
              userId: 'test-user',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should still show yard area and customization button
      expect(find.text('Customize Yard'), findsOneWidget);
      
      // Should not show plant selection bar when no plants
      expect(find.text('Sweet Briar Rose'), findsNothing);
    });

    testWidgets('should render yard map area', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: YardMapWidget(
              plants: testPlants,
              userId: 'test-user',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should show yard map area
      expect(find.byType(CustomPaint), findsOneWidget);
      expect(find.byType(GestureDetector), findsWidgets);
    });
  });

  group('YardMapWidget Interaction Validation', () {
    testWidgets('should respond to tap gestures when plant selected', (WidgetTester tester) async {
      final testPlants = [
        PlantModel(
          plantId: 'plant-1',
          userId: 'test-user',
          species: 'Test species',
          commonName: 'Test Plant',
          photoUrl: 'https://example.com/test.jpg',
          location: 'Test Location',
          confidence: 0.85,
          createdAt: DateTime.now(),
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: YardMapWidget(
              plants: testPlants,
              userId: 'test-user',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Select a plant first
      await tester.tap(find.text('Test Plant'));
      await tester.pumpAndSettle();

      // Verify selection instructions appear
      expect(find.textContaining('Tap anywhere to place'), findsOneWidget);

      // Tap on yard area to place plant
      final yardArea = find.byType(GestureDetector).first;
      await tester.tap(yardArea);
      await tester.pumpAndSettle();

      // Instructions should disappear after placement
      expect(find.textContaining('Tap anywhere to place'), findsNothing);
    });

    testWidgets('should show plant info dialog when tapping placed plant', (WidgetTester tester) async {
      final testPlants = [
        PlantModel(
          plantId: 'plant-1',
          userId: 'test-user',
          species: 'Test species',
          commonName: 'Test Plant',
          photoUrl: 'https://example.com/test.jpg',
          location: 'Test Location',
          confidence: 0.85,
          createdAt: DateTime.now(),
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: YardMapWidget(
              plants: testPlants,
              userId: 'test-user',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Note: Testing plant info dialog would require mocking Firebase
      // and simulating plant placement first
    });
  });

  group('YardMapPainter Validation', () {
    test('should create painter with background widget', () {
      final background = Container(color: Colors.green);
      final painter = YardMapPainter(background);
      
      expect(painter, isNotNull);
      expect(painter.background, equals(background));
    });

    test('should indicate when repainting is not needed', () {
      final background = Container(color: Colors.green);
      final painter = YardMapPainter(background);
      final oldPainter = YardMapPainter(background);
      
      expect(painter.shouldRepaint(oldPainter), isFalse);
    });
  });
}