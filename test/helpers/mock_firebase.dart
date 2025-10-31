import 'package:flutter_test/flutter_test.dart';

/// Simple mock Firebase setup for testing
class MockFirebaseSetup {
  static bool _initialized = false;
  
  static Future<void> initialize() async {
    if (_initialized) return;
    
    TestWidgetsFlutterBinding.ensureInitialized();
    
    // Simple initialization for testing
    _initialized = true;
  }
}