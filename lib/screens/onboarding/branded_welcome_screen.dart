import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/pyramid_theme.dart';
import '../dashboard/engagement_dashboard.dart';

class BrandedWelcomeScreen extends StatefulWidget {
  const BrandedWelcomeScreen({super.key});

  @override
  State<BrandedWelcomeScreen> createState() => _BrandedWelcomeScreenState();
}

class _BrandedWelcomeScreenState extends State<BrandedWelcomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  int _currentStep = 0;
  final PageController _pageController = PageController();

  final List<OnboardingStep> _steps = [
    OnboardingStep(
      icon: Icons.eco,
      title: "Welcome to Your Garden Journey",
      subtitle: "Transform your space into a thriving oasis with personalized plant care guidance",
      description: "Join thousands of gardeners who trust our smart recommendations to keep their plants healthy and happy.",
    ),
    OnboardingStep(
      icon: Icons.smartphone,
      title: "Smart Care Notifications",
      subtitle: "Never miss a watering again",
      description: "Get weather-smart alerts that know when to skip watering on rainy days and remind you of seasonal care tasks.",
    ),
    OnboardingStep(
      icon: Icons.trending_up,
      title: "Track Your Plant's Progress",
      subtitle: "Watch your garden flourish",
      description: "See real health improvements with our scoring system and build care streaks that keep you motivated.",
    ),
    OnboardingStep(
      icon: Icons.auto_awesome,
      title: "AI-Powered Plant Wisdom",
      subtitle: "Personalized care for every plant",
      description: "Get expert guidance tailored to your plants, location, and experience level - it's like having a garden expert in your pocket.",
    ),
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic));

    // Start animations
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < _steps.length - 1) {
      setState(() => _currentStep++);
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      
      // Reset and replay animations
      _slideController.reset();
      _slideController.forward();
    } else {
      _getStarted();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      
      // Reset and replay animations
      _slideController.reset();
      _slideController.forward();
    }
  }

  void _getStarted() async {
    // Mark user as having seen onboarding
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set({'hasSeenOnboarding': true}, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint('Error marking onboarding complete: $e');
    }
    
    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const EngagementDashboard(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BrandWidgets.gradientBackground(
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              children: [
                // Header with logo and progress
                _buildHeader(),
                
                // Main content
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) => setState(() => _currentStep = index),
                    itemCount: _steps.length,
                    itemBuilder: (context, index) => SlideTransition(
                      position: _slideAnimation,
                      child: _buildStepContent(_steps[index]),
                    ),
                  ),
                ),
                
                // Bottom navigation
                _buildBottomNavigation(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // App logo/icon
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: BrandColors.primaryGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: BrandColors.darkPurple.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.local_florist,
              size: 32,
              color: BrandColors.onPrimary,
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Progress indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_steps.length, (index) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                height: 6,
                width: _currentStep == index ? 24 : 6,
                decoration: BoxDecoration(
                  color: _currentStep == index 
                      ? BrandColors.orange 
                      : BrandColors.greyBrown.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildStepContent(OnboardingStep step) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Feature icon
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: BrandColors.cardBackground,
              borderRadius: BorderRadius.circular(40),
              boxShadow: [
                BoxShadow(
                  color: BrandColors.greyBrown.withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(
              step.icon,
              size: 80,
              color: BrandColors.darkPurple,
            ),
          ),
          
          const SizedBox(height: 48),
          
          // Title
          Text(
            step.title,
            style: BrandTextStyles.heading1.copyWith(
              color: BrandColors.darkPurple,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 16),
          
          // Subtitle
          Text(
            step.subtitle,
            style: BrandTextStyles.heading3.copyWith(
              color: BrandColors.orange,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 24),
          
          // Description
          Text(
            step.description,
            style: BrandTextStyles.bodyLarge.copyWith(
              color: BrandColors.secondaryText,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 48),
          
          // Feature preview card
          if (_currentStep == 1) _buildNotificationPreview(),
          if (_currentStep == 2) _buildProgressPreview(),
          if (_currentStep == 3) _buildAIPreview(),
        ],
      ),
    );
  }

  Widget _buildNotificationPreview() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BrandColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: BrandColors.greyBrown.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: BrandColors.orange.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.water_drop,
              color: BrandColors.orange,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "🌧️ Skip watering today!",
                  style: BrandTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  "Rain expected - your plants will thank you",
                  style: BrandTextStyles.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressPreview() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: BrandColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: BrandColors.greyBrown.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Care Streak", style: BrandTextStyles.bodyMedium),
              BrandWidgets.successBadge(text: "7 days"),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.local_fire_department, color: BrandColors.orange),
              const SizedBox(width: 8),
              const Text("Plant Health"),
              const Spacer(),
              Text("85%", style: BrandTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: BrandColors.darkPurple,
              )),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: 0.85,
            backgroundColor: BrandColors.greyBrown.withOpacity(0.2),
            valueColor: const AlwaysStoppedAnimation<Color>(BrandColors.darkPurple),
          ),
        ],
      ),
    );
  }

  Widget _buildAIPreview() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: BrandColors.primaryGradient,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.auto_awesome,
            color: BrandColors.onPrimary,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "AI Recommendation",
                  style: BrandTextStyles.bodyMedium.copyWith(
                    color: BrandColors.onPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  "Try adding lavender - it thrives in your climate zone and naturally repels pests!",
                  style: BrandTextStyles.bodySmall.copyWith(
                    color: BrandColors.onPrimary.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Main action button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _nextStep,
              style: ElevatedButton.styleFrom(
                backgroundColor: BrandColors.darkPurple,
                foregroundColor: BrandColors.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
                shadowColor: BrandColors.darkPurple.withOpacity(0.4),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _currentStep == _steps.length - 1 ? "Start Growing!" : "Continue",
                    style: BrandTextStyles.buttonText,
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _currentStep == _steps.length - 1 ? Icons.rocket_launch : Icons.arrow_forward,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          
          if (_currentStep > 0) ...[
            const SizedBox(height: 12),
            TextButton(
              onPressed: _previousStep,
              child: Text(
                "Back",
                style: BrandTextStyles.buttonText.copyWith(
                  color: BrandColors.greyBrown,
                ),
              ),
            ),
          ],
          
          const SizedBox(height: 12),
          
          // Skip button
          TextButton(
            onPressed: _getStarted,
            child: Text(
              "Skip for now",
              style: BrandTextStyles.bodyMedium.copyWith(
                color: BrandColors.greyBrown,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingStep {
  final IconData icon;
  final String title;
  final String subtitle;
  final String description;

  OnboardingStep({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.description,
  });
}