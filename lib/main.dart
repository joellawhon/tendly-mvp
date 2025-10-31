import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'theme/pyramid_theme.dart';
import 'services/firebase_service.dart';
import 'services/notification_service.dart';
import 'services/smart_notification_service.dart';
import 'providers/app_state.dart';
import 'screens/auth/login_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/dashboard/engagement_dashboard.dart';
import 'screens/onboarding/welcome_screen.dart';
import 'screens/onboarding/branded_welcome_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Initialize Firebase Messaging
  if (!kIsWeb) {
    await NotificationService().initialize();
    await SmartNotificationService.initialize();
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(),
      child: MaterialApp(
        title: 'Smart Garden Coach',
        theme: BrandTheme.lightTheme,
        home: const AuthWrapper(),
        routes: {
          '/welcome': (context) => const BrandedWelcomeScreen(),
          '/dashboard': (context) => const EngagementDashboard(),
          '/login': (context) => const LoginScreen(),
        },
      ),
    );
  }
}

// Handles authentication state with anonymous sign-in
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final firebaseService = FirebaseService();
    
    return StreamBuilder(
      stream: firebaseService.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        if (snapshot.hasData) {
          // User is signed in (anonymously or otherwise)
          return const DashboardScreen();
        }
        
        // No user signed in - sign in anonymously
        return FutureBuilder(
          future: firebaseService.signInAnonymously(),
          builder: (context, futureSnapshot) {
            if (futureSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Setting up your garden...'),
                    ],
                  ),
                ),
              );
            }
            
            if (futureSnapshot.hasError) {
              return Scaffold(
                body: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error, size: 64, color: Colors.red),
                      SizedBox(height: 16),
                      Text('Error setting up authentication'),
                      Text('${futureSnapshot.error}'),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          // Retry by rebuilding the widget
                          Navigator.pushReplacementNamed(context, '/');
                        },
                        child: Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }
            
            // Successfully signed in anonymously
            // Check if first-time user
            return FutureBuilder<bool>(
              future: _isFirstTimeUser(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }
                
                final isFirstTime = snapshot.data ?? true;
                return isFirstTime 
                    ? const BrandedWelcomeScreen()
                    : const EngagementDashboard();
              },
            );
          },
        );
      },
    );
  }
  
  Future<bool> _isFirstTimeUser() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return true;
      
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      
      if (!userDoc.exists) {
        // Mark as not first time
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set({'hasSeenOnboarding': true}, SetOptions(merge: true));
        return true;
      }
      
      return !(userDoc.data()?['hasSeenOnboarding'] ?? false);
    } catch (e) {
      return true; // Default to showing onboarding if error
    }
  }
}
