import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:timezone/timezone.dart' as tz;

class SmartNotificationService {
  static final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  static const String _weatherApiKey = "3cStbozvlCCyX4hHzm3MwwY5KrC6jJ6t";
  
  static Future<void> initialize() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );
    
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
      macOS: initializationSettingsDarwin,
    );
    
    await _notifications.initialize(initializationSettings);
  }
  
  // Core engagement loop notifications
  static Future<void> scheduleSmartNotifications() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    
    try {
      // Get user's plants
      final plantsSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('plants')
          .get();
      
      if (plantsSnapshot.docs.isEmpty) return;
      
      // Get weather data for smart recommendations
      Map<String, dynamic>? weatherData = await _getWeatherData();
      
      // Schedule notifications for each plant
      for (var plantDoc in plantsSnapshot.docs) {
        final plantData = plantDoc.data();
        await _scheduleNotificationsForPlant(plantData, weatherData);
      }
      
      // Schedule discovery notifications
      await _scheduleDiscoveryNotifications();
      
    } catch (e) {
      debugPrint('Error scheduling smart notifications: $e');
    }
  }
  
  static Future<void> _scheduleNotificationsForPlant(
    Map<String, dynamic> plantData,
    Map<String, dynamic>? weatherData,
  ) async {
    final plantName = plantData['name'] ?? 'Your plant';
    final lastWatered = plantData['lastWatered'];
    final wateringFrequency = _getWateringFrequency(plantData);
    
    // Calculate next watering time
    DateTime nextWatering = DateTime.now().add(Duration(days: wateringFrequency));
    if (lastWatered != null) {
      final lastWateredDate = DateTime.parse(lastWatered);
      nextWatering = lastWateredDate.add(Duration(days: wateringFrequency));
    }
    
    // Check if rain is expected (weather-based intelligence)
    bool rainExpected = _isRainExpected(weatherData);
    
    if (rainExpected && _isOutdoorPlant(plantData)) {
      // Schedule "skip watering" notification
      await _scheduleNotification(
        id: plantName.hashCode + 1000,
        title: '🌧️ Skip watering today!',
        body: 'Rain is expected for $plantName. Skip watering to avoid overwatering.',
        scheduledDate: nextWatering.subtract(const Duration(hours: 2)),
        payload: 'skip_watering_${plantData['id']}',
      );
    } else {
      // Schedule regular watering notification
      await _scheduleNotification(
        id: plantName.hashCode,
        title: '💧 Time to water $plantName',
        body: 'Your $plantName is thirsty! Tap to mark as watered and track your streak.',
        scheduledDate: nextWatering,
        payload: 'watering_${plantData['id']}',
      );
    }
    
    // Schedule care reminders based on plant type
    await _scheduleCareReminders(plantData);
  }
  
  static Future<void> _scheduleCareReminders(Map<String, dynamic> plantData) async {
    final plantName = plantData['name'] ?? 'Your plant';
    final plantId = plantData['id'];
    
    // Weekly care check notification
    await _scheduleNotification(
      id: plantName.hashCode + 2000,
      title: '🌱 Weekly plant check-in',
      body: 'How is $plantName doing? Check leaves, soil, and overall health.',
      scheduledDate: DateTime.now().add(const Duration(days: 7)),
      payload: 'health_check_$plantId',
    );
    
    // Monthly fertilizer reminder (seasonal)
    if (_isGrowingSeason()) {
      await _scheduleNotification(
        id: plantName.hashCode + 3000,
        title: '🌿 Fertilizer time for $plantName',
        body: 'Growing season is here! Consider fertilizing $plantName for healthy growth.',
        scheduledDate: DateTime.now().add(const Duration(days: 30)),
        payload: 'fertilizer_$plantId',
      );
    }
    
    // Pruning reminders for flowering plants
    if (_isFloweringPlant(plantData)) {
      await _scheduleNotification(
        id: plantName.hashCode + 4000,
        title: '✂️ Pruning reminder',
        body: 'Deadhead spent flowers on $plantName to encourage new blooms.',
        scheduledDate: DateTime.now().add(const Duration(days: 14)),
        payload: 'pruning_$plantId',
      );
    }
  }
  
  static Future<void> _scheduleDiscoveryNotifications() async {
    // Weekly plant suggestions based on season and location
    await _scheduleNotification(
      id: 9000,
      title: '🌺 Discover new plants for your garden',
      body: 'Perfect planting weather! See what thrives in your area this season.',
      scheduledDate: DateTime.now().add(const Duration(days: 7)),
      payload: 'discovery_suggestions',
    );
    
    // Achievement notifications to build engagement
    await _scheduleNotification(
      id: 9001,
      title: '🏆 Check your plant care streak!',
      body: 'See how many days you\'ve been caring for your plants consistently.',
      scheduledDate: DateTime.now().add(const Duration(days: 3)),
      payload: 'check_streaks',
    );
    
    // Seasonal action reminders
    String seasonalAction = _getSeasonalAction();
    if (seasonalAction.isNotEmpty) {
      await _scheduleNotification(
        id: 9002,
        title: '📅 Seasonal garden task',
        body: seasonalAction,
        scheduledDate: DateTime.now().add(const Duration(hours: 24)),
        payload: 'seasonal_action',
      );
    }
  }
  
  static Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    required String payload,
  }) async {
    if (scheduledDate.isBefore(DateTime.now())) return;
    
    final tzScheduledDate = tz.TZDateTime.from(scheduledDate, tz.local);
    
    await _notifications.zonedSchedule(
      id,
      title,
      body,
      tzScheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'smart_garden_alerts',
          'Smart Garden Alerts',
          channelDescription: 'Intelligent plant care notifications',
          importance: Importance.high,
          priority: Priority.high,
          showWhen: true,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );
  }
  
  // Weather intelligence
  static Future<Map<String, dynamic>?> _getWeatherData() async {
    try {
      Position position = await Geolocator.getCurrentPosition();
      final url = 'https://api.tomorrow.io/v4/weather/forecast'
          '?location=${position.latitude},${position.longitude}'
          '&apikey=$_weatherApiKey'
          '&timesteps=1d'
          '&units=metric';
      
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
    } catch (e) {
      debugPrint('Weather data error: $e');
    }
    return null;
  }
  
  static bool _isRainExpected(Map<String, dynamic>? weatherData) {
    if (weatherData == null) return false;
    
    try {
      final forecasts = weatherData['data']['timelines'][0]['intervals'] as List;
      // Check next 24 hours for rain
      for (var forecast in forecasts.take(2)) {
        final precipitationChance = forecast['values']['precipitationProbability'] ?? 0;
        if (precipitationChance > 60) return true;
      }
    } catch (e) {
      debugPrint('Rain check error: $e');
    }
    return false;
  }
  
  // Plant intelligence helpers
  static int _getWateringFrequency(Map<String, dynamic> plantData) {
    final plantName = (plantData['name'] ?? '').toLowerCase();
    
    // Indoor plants generally need more frequent watering
    if (_isIndoorPlant(plantData)) {
      if (plantName.contains('succulent') || plantName.contains('cactus')) return 10;
      if (plantName.contains('snake plant') || plantName.contains('zz plant')) return 14;
      return 7; // Most houseplants
    }
    
    // Outdoor plants vary by type
    if (plantName.contains('succulent') || plantName.contains('cactus')) return 14;
    if (plantName.contains('herb') || plantName.contains('vegetable')) return 2;
    return 5; // Default outdoor frequency
  }
  
  static bool _isIndoorPlant(Map<String, dynamic> plantData) {
    final plantName = (plantData['name'] ?? '').toLowerCase();
    final careInstructions = (plantData['careInstructions'] ?? '').toLowerCase();
    
    return plantName.contains('houseplant') ||
           plantName.contains('indoor') ||
           careInstructions.contains('indoor') ||
           ['snake plant', 'pothos', 'monstera', 'fiddle leaf fig', 'rubber plant', 'peace lily']
               .any((indoor) => plantName.contains(indoor));
  }
  
  static bool _isOutdoorPlant(Map<String, dynamic> plantData) {
    return !_isIndoorPlant(plantData);
  }
  
  static bool _isFloweringPlant(Map<String, dynamic> plantData) {
    final plantName = (plantData['name'] ?? '').toLowerCase();
    return ['rose', 'lily', 'sunflower', 'marigold', 'petunia', 'geranium']
        .any((flowering) => plantName.contains(flowering));
  }
  
  // Seasonal intelligence
  static bool _isGrowingSeason() {
    final month = DateTime.now().month;
    return month >= 3 && month <= 10; // March to October
  }
  
  static String _getSeasonalAction() {
    final month = DateTime.now().month;
    
    switch (month) {
      case 3:
        return 'Spring is here! Time to start seedlings and prepare garden beds.';
      case 4:
        return 'Perfect planting weather! Consider adding herbs or early vegetables.';
      case 5:
        return 'Peak planting season! Your garden will love some new additions.';
      case 9:
        return 'Fall planting time! Cool-season crops like lettuce and spinach thrive now.';
      case 10:
        return 'Prepare plants for winter. Move tender plants indoors.';
      case 11:
        return 'Winter prep time! Reduce watering and protect outdoor plants.';
      default:
        return '';
    }
  }
  
  // Engagement tracking
  static Future<void> recordNotificationAction(String payload) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('engagement_metrics')
          .add({
        'action': 'notification_acted',
        'payload': payload,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error recording notification action: $e');
    }
  }
  
  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }
  
  static Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }
}