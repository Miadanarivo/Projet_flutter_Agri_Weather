import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:flutter/foundation.dart';
import '../models/alert.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  /// Initialise le service de notifications
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      // Initialiser les données de timezone
      tz_data.initializeTimeZones();

      // Configuration Android
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );

      // Configuration iOS
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      // Configuration générale
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      // Initialiser le plugin
      await _notificationsPlugin.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      // Demander les permissions sur Android 13+
      if (defaultTargetPlatform == TargetPlatform.android) {
        await _notificationsPlugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission();
      }

      _isInitialized = true;
      return true;
    } catch (e) {
      debugPrint('Erreur lors de l\'initialisation des notifications: $e');
      return false;
    }
  }

  /// Affiche une notification pour une alerte
  Future<void> showAlertNotification(WeatherAlert alert) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      final androidDetails = AndroidNotificationDetails(
        'weather_alerts',
        'Alertes météo',
        channelDescription: 'Notifications pour les alertes météo agricoles',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
        color: _getSeverityColor(alert.severity),
        styleInformation: BigTextStyleInformation(
          alert.message,
          contentTitle: alert.title,
          summaryText: 'AgriWeather',
        ),
      );

      final iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: 'default',
      );

      final notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notificationsPlugin.show(
        alert.id.hashCode,
        alert.title,
        alert.message,
        notificationDetails,
        payload: alert.id,
      );
    } catch (e) {
      debugPrint('Erreur lors de l\'affichage de la notification: $e');
    }
  }

  /// Affiche plusieurs notifications pour une liste d'alertes
  Future<void> showMultipleNotifications(List<WeatherAlert> alerts) async {
    for (final alert in alerts) {
      await showAlertNotification(alert);
    }
  }

  /// Planifie une notification pour une alerte future
  Future<void> scheduleNotification(
    WeatherAlert alert,
    DateTime scheduledDate,
  ) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      final androidDetails = AndroidNotificationDetails(
        'weather_alerts_scheduled',
        'Alertes météo planifiées',
        channelDescription: 'Notifications planifiées pour les alertes météo',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      );

      final iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notificationsPlugin.zonedSchedule(
        alert.id.hashCode,
        alert.title,
        alert.message,
        tz.TZDateTime.from(scheduledDate, tz.local),
        notificationDetails,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: alert.id,
      );
    } catch (e) {
      debugPrint('Erreur lors de la planification de la notification: $e');
    }
  }

  /// Annule une notification spécifique
  Future<void> cancelNotification(int notificationId) async {
    await _notificationsPlugin.cancel(notificationId);
  }

  /// Annule toutes les notifications
  Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
  }

  /// Gère le tap sur une notification
  void _onNotificationTapped(NotificationResponse response) {
    final payload = response.payload;
    if (payload != null) {
      // Ici, on peut naviguer vers l'écran d'alertes
      // ou afficher les détails de l'alerte
      debugPrint('Notification tapped: $payload');
    }
  }

  /// Obtient la couleur selon la sévérité
  Color _getSeverityColor(AlertSeverity severity) {
    switch (severity) {
      case AlertSeverity.info:
        return Colors.blue;
      case AlertSeverity.warning:
        return Colors.orange;
      case AlertSeverity.danger:
        return Colors.red;
      case AlertSeverity.critical:
        return Colors.purple;
    }
  }

  /// Vérifie si les notifications sont autorisées
  Future<bool> areNotificationsEnabled() async {
    if (!_isInitialized) {
      await initialize();
    }

    final androidPlugin = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidPlugin != null) {
      final enabled = await androidPlugin.areNotificationsEnabled();
      return enabled ?? false;
    }

    return true; // Sur iOS, on suppose que c'est autorisé si l'app est lancée
  }

  /// Ouvre les paramètres de notification (Android)
  Future<void> openNotificationSettings() async {
    final androidPlugin = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
    }
  }
}
