import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/alert.dart';
import '../models/weather_data.dart';

class AlertService {
  static const String _alertsKey = 'weather_alerts';
  final SharedPreferences _prefs;

  AlertService(this._prefs);

  /// Récupère toutes les alertes stockées
  List<WeatherAlert> getAllAlerts() {
    final alertsJson = _prefs.getStringList(_alertsKey) ?? [];
    return alertsJson
        .map((json) => WeatherAlert.fromJson(jsonDecode(json)))
        .toList();
  }

  /// Récupère les alertes actives (non expirées et non lues)
  List<WeatherAlert> getActiveAlerts() {
    final alerts = getAllAlerts();
    final now = DateTime.now();
    return alerts.where((alert) {
      return !alert.isRead &&
          (alert.expiresAt == null || alert.expiresAt!.isAfter(now));
    }).toList();
  }

  /// Récupère l'historique des alertes
  List<WeatherAlert> getAlertHistory() {
    final alerts = getAllAlerts();
    alerts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return alerts;
  }

  /// Marque une alerte comme lue
  Future<void> markAsRead(String alertId) async {
    final alerts = getAllAlerts();
    final index = alerts.indexWhere((alert) => alert.id == alertId);
    if (index != -1) {
      alerts[index] = alerts[index].copyWith(isRead: true);
      await _saveAlerts(alerts);
    }
  }

  /// Marque toutes les alertes comme lues
  Future<void> markAllAsRead() async {
    final alerts = getAllAlerts();
    final updatedAlerts = alerts
        .map((alert) => alert.copyWith(isRead: true))
        .toList();
    await _saveAlerts(updatedAlerts);
  }

  /// Supprime une alerte
  Future<void> deleteAlert(String alertId) async {
    final alerts = getAllAlerts();
    alerts.removeWhere((alert) => alert.id == alertId);
    await _saveAlerts(alerts);
  }

  /// Supprime toutes les alertes expirées
  Future<void> clearExpiredAlerts() async {
    final alerts = getAllAlerts();
    final now = DateTime.now();
    final activeAlerts = alerts.where((alert) {
      return alert.expiresAt == null || alert.expiresAt!.isAfter(now);
    }).toList();
    await _saveAlerts(activeAlerts);
  }

  /// Analyse les conditions météo et génère des alertes si nécessaire
  List<WeatherAlert> analyzeWeatherConditions(
    WeatherData currentWeather,
    List<ForecastData> forecast,
    String location,
  ) {
    final alerts = <WeatherAlert>[];
    final now = DateTime.now();

    // Alerte pluie forte
    final heavyRainForecast = forecast
        .where((f) => f.precipitationProbability > 70)
        .toList();
    if (heavyRainForecast.isNotEmpty) {
      final maxPrecip = heavyRainForecast
          .map((f) => f.precipitationProbability)
          .reduce((a, b) => a > b ? a : b);
      alerts.add(
        WeatherAlert(
          id: 'rain_${now.millisecondsSinceEpoch}',
          type: AlertType.heavyRain,
          severity: maxPrecip > 90
              ? AlertSeverity.critical
              : AlertSeverity.warning,
          title: 'Alerte pluie forte',
          message: maxPrecip > 90
              ? 'Pluies torrentielles attendues (probabilité: $maxPrecip%). Risque d\'inondation. Protégez vos cultures et équipements.'
              : 'Pluies importantes attendues (probabilité: $maxPrecip%). Retardez les traitements phytosanitaires.',
          location: location,
          createdAt: now,
          expiresAt: now.add(const Duration(hours: 12)),
          weatherData: {'precipitationProbability': maxPrecip},
        ),
      );
    }

    // Alerte sécheresse
    final consecutiveDryDays = _countConsecutiveDryDays(forecast);
    if (consecutiveDryDays >= 5) {
      final severity = consecutiveDryDays >= 7
          ? AlertSeverity.danger
          : AlertSeverity.warning;
      alerts.add(
        WeatherAlert(
          id: 'drought_${now.millisecondsSinceEpoch}',
          type: AlertType.drought,
          severity: severity,
          title: 'Alerte sécheresse',
          message:
              '$consecutiveDryDays jours sans pluie significative. Planifiez un arrosage supplémentaire et surveillez l\'humidité du sol.',
          location: location,
          createdAt: now,
          expiresAt: now.add(const Duration(days: 2)),
          weatherData: {'consecutiveDryDays': consecutiveDryDays},
        ),
      );
    }

    // Alerte vent violent
    if (currentWeather.windSpeed > 13.9) {
      // > 50 km/h
      final windSpeedKmh = currentWeather.windSpeed * 3.6;
      final severity = windSpeedKmh > 80
          ? AlertSeverity.critical
          : AlertSeverity.danger;
      alerts.add(
        WeatherAlert(
          id: 'wind_${now.millisecondsSinceEpoch}',
          type: AlertType.strongWind,
          severity: severity,
          title: 'Alerte vent violent',
          message:
              'Vents violents détectés (${windSpeedKmh.toStringAsFixed(1)} km/h). Sécurisez les structures et protégez les cultures fragiles. Évitez les pulvérisations.',
          location: location,
          createdAt: now,
          expiresAt: now.add(const Duration(hours: 6)),
          weatherData: {'windSpeed': currentWeather.windSpeed},
        ),
      );
    }

    // Alerte gel
    if (currentWeather.temperature < 2) {
      final severity = currentWeather.temperature < 0
          ? AlertSeverity.critical
          : AlertSeverity.warning;
      alerts.add(
        WeatherAlert(
          id: 'frost_${now.millisecondsSinceEpoch}',
          type: AlertType.frost,
          severity: severity,
          title: 'Alerte gel',
          message: currentWeather.temperature < 0
              ? 'Risque de gelée (${currentWeather.temperature.toStringAsFixed(1)}°C). Protégez immédiatement les cultures sensibles.'
              : 'Température proche de 0°C (${currentWeather.temperature.toStringAsFixed(1)}°C). Risque de gelée. Protégez les cultures sensibles.',
          location: location,
          createdAt: now,
          expiresAt: now.add(const Duration(hours: 8)),
          weatherData: {'temperature': currentWeather.temperature},
        ),
      );
    }

    // Vérifier les gelées dans les prévisions
    final frostForecast = forecast.where((f) => f.tempMin < 2).toList();
    if (frostForecast.isNotEmpty &&
        !alerts.any((a) => a.type == AlertType.frost)) {
      final minTemp = frostForecast
          .map((f) => f.tempMin)
          .reduce((a, b) => a < b ? a : b);
      alerts.add(
        WeatherAlert(
          id: 'frost_forecast_${now.millisecondsSinceEpoch}',
          type: AlertType.frost,
          severity: minTemp < 0 ? AlertSeverity.danger : AlertSeverity.warning,
          title: 'Alerte gel prévu',
          message:
              'Gelée prévue dans les prochains jours (température minimale: ${minTemp.toStringAsFixed(1)}°C). Protégez vos cultures sensibles.',
          location: location,
          createdAt: now,
          expiresAt: now.add(const Duration(days: 1)),
          weatherData: {'minTemperature': minTemp},
        ),
      );
    }

    return alerts;
  }

  /// Vérifie et ajoute de nouvelles alertes si nécessaire
  Future<List<WeatherAlert>> checkAndCreateAlerts(
    WeatherData currentWeather,
    List<ForecastData> forecast,
    String location,
  ) async {
    final newAlerts = analyzeWeatherConditions(
      currentWeather,
      forecast,
      location,
    );
    final existingAlerts = getAllAlerts();

    // Éviter les doublons (même type d'alerte dans les dernières 24h)
    final now = DateTime.now();
    final recentAlerts = existingAlerts.where((alert) {
      return now.difference(alert.createdAt).inHours < 24;
    }).toList();

    final alertsToAdd = <WeatherAlert>[];
    for (var newAlert in newAlerts) {
      final hasRecentSimilar = recentAlerts.any(
        (existing) => existing.type == newAlert.type,
      );
      if (!hasRecentSimilar) {
        alertsToAdd.add(newAlert);
      }
    }

    if (alertsToAdd.isNotEmpty) {
      final allAlerts = [...existingAlerts, ...alertsToAdd];
      await _saveAlerts(allAlerts);
    }

    return alertsToAdd;
  }

  /// Compte le nombre de jours consécutifs sans pluie significative
  int _countConsecutiveDryDays(List<ForecastData> forecast) {
    int count = 0;
    for (var day in forecast) {
      if (day.precipitationProbability < 30) {
        count++;
      } else {
        break;
      }
    }
    return count;
  }

  /// Sauvegarde les alertes dans le stockage local
  Future<void> _saveAlerts(List<WeatherAlert> alerts) async {
    final alertsJson = alerts
        .map((alert) => jsonEncode(alert.toJson()))
        .toList();
    await _prefs.setStringList(_alertsKey, alertsJson);
  }

  /// Supprime toutes les alertes
  Future<void> clearAllAlerts() async {
    await _prefs.remove(_alertsKey);
  }

  /// Obtient le nombre d'alertes non lues
  int getUnreadCount() {
    return getActiveAlerts().length;
  }
}
