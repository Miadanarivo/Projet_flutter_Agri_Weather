import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_data.dart';

class WeatherService {
  // Remplacez par votre clé API OpenWeatherMap
  static const String _apiKey = 'YOUR_OPENWEATHERMAP_API_KEY';
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  static const Map<String, String> _locationQueryMap = {
    'Antananarivo': 'Antananarivo',
    'Vakinankaratra': 'Antsirabe',
    'Alaotra-Mangoro': 'Ambatondrazaka',
    'Atsinanana': 'Toamasina',
    'Atsimo-Andrefana': 'Toliara',
    'Anosy': 'Tolagnaro',
    'Atsimo-Atsinanana': 'Farafangana',
    'Menabe': 'Morondava',
    'Bongolava': 'Tsiroanomandidy',
    'Itasy': 'Miarinarivo',
    'Haute Matsiatra': 'Fianarantsoa',
    'Sofia': 'Antsohihy',
    'Diana': 'Antsiranana',
    'Sava': 'Sambava',
    'Androy': 'Ambovombe',
    'Ihorombe': 'Ihosy',
    'Melaky': 'Maintirano',
    'Betsiboka': 'Maevatanana',
    'Analanjirofo': 'Fenerive Est',
    'Boeny': 'Mahajanga',
    'Amoron\'i Mania': 'Ambositra',
    'Vatovavy': 'Mananjary',
  };

  static String normalizeLocation(String location) {
    return _locationQueryMap[location] ?? location;
  }

  /// Vérifie si la clé API est configurée
  bool get isApiKeyConfigured => _apiKey != 'YOUR_OPENWEATHERMAP_API_KEY';

  /// Récupère la météo actuelle pour une localisation
  Future<WeatherData?> getCurrentWeather(String location) async {
    // Si la clé API n'est pas configurée, utiliser les données de démo
    if (!isApiKeyConfigured) {
      return _getDemoCurrentWeather(location);
    }

    try {
      final queryLocation = normalizeLocation(location);
      final response = await http.get(
        Uri.parse(
          '$_baseUrl/weather?q=$queryLocation&appid=$_apiKey&units=metric&lang=fr',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return WeatherData.fromJson(data, location);
      } else if (response.statusCode == 401) {
        throw Exception('Clé API invalide');
      }
      return null;
    } catch (e) {
      print('Erreur lors de la récupération de la météo: $e');
      return null;
    }
  }

  /// Récupère les prévisions sur 7 jours
  Future<List<ForecastData>?> get7DayForecast(String location) async {
    // Si la clé API n'est pas configurée, utiliser les données de démo
    if (!isApiKeyConfigured) {
      return _getDemoForecast();
    }

    try {
      final queryLocation = normalizeLocation(location);
      final response = await http.get(
        Uri.parse(
          '$_baseUrl/forecast?q=$queryLocation&appid=$_apiKey&units=metric&lang=fr&cnt=40',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> list = data['list'];

        // OpenWeatherMap retourne des prévisions toutes les 3 heures
        // Nous allons filtrer pour obtenir une prévision par jour (à midi)
        final Map<String, ForecastData> dailyForecasts = {};

        for (var item in list) {
          final forecast = ForecastData.fromJson(item);
          final dateKey =
              '${forecast.dateTime.year}-${forecast.dateTime.month}-${forecast.dateTime.day}';

          // Prendre la prévision la plus proche de midi pour chaque jour
          if (!dailyForecasts.containsKey(dateKey)) {
            dailyForecasts[dateKey] = forecast;
          } else {
            final existing = dailyForecasts[dateKey]!;
            final existingHour = existing.dateTime.hour;
            final currentHour = forecast.dateTime.hour;

            // Préférer les heures plus proches de midi (12h)
            if ((currentHour - 12).abs() < (existingHour - 12).abs()) {
              dailyForecasts[dateKey] = forecast;
            }
          }
        }

        // Trier par date et prendre les 7 premiers jours
        final sortedForecasts = dailyForecasts.values.toList()
          ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

        return sortedForecasts.take(7).toList();
      }
      return null;
    } catch (e) {
      print('Erreur lors de la récupération des prévisions: $e');
      return null;
    }
  }

  /// Génère des conseils agricoles basés sur les conditions météo
  List<AgriculturalAdvice> getAgriculturalAdvice(
    WeatherData currentWeather,
    List<ForecastData> forecast,
  ) {
    final List<AgriculturalAdvice> advice = [];

    // Conseil basé sur la température
    if (currentWeather.temperature > 35) {
      advice.add(
        AgriculturalAdvice(
          title: 'Chaleur excessive',
          message:
              'Température très élevée. Arrosez vos cultures tôt le matin ou tard le soir. Évitez les travaux pendant les heures les plus chaudes.',
          type: 'danger',
          icon: '🌡️',
        ),
      );
    } else if (currentWeather.temperature > 28) {
      advice.add(
        AgriculturalAdvice(
          title: 'Température élevée',
          message:
              'Conditions chaudes. Vérifiez l\'irrigation et assurez une bonne hydratation des plantes.',
          type: 'warning',
          icon: '☀️',
        ),
      );
    } else if (currentWeather.temperature < 10) {
      advice.add(
        AgriculturalAdvice(
          title: 'Température basse',
          message:
              'Risque de gelée. Protégez les cultures sensibles et évitez les semis.',
          type: 'warning',
          icon: '❄️',
        ),
      );
    } else if (currentWeather.temperature >= 15 &&
        currentWeather.temperature <= 25) {
      advice.add(
        AgriculturalAdvice(
          title: 'Température idéale',
          message:
              'Conditions optimales pour la croissance des cultures. Profitez-en pour les travaux agricoles.',
          type: 'success',
          icon: '✅',
        ),
      );
    }

    // Conseil basé sur l'humidité
    if (currentWeather.humidity > 80) {
      advice.add(
        AgriculturalAdvice(
          title: 'Humidité élevée',
          message:
              'Risque de maladies fongiques accru. Surveillez vos cultures et appliquez des traitements préventifs si nécessaire.',
          type: 'warning',
          icon: '💧',
        ),
      );
    } else if (currentWeather.humidity < 30) {
      advice.add(
        AgriculturalAdvice(
          title: 'Air sec',
          message:
              'Humidité faible. Augmentez la fréquence d\'arrosage et envisagez du paillage pour conserver l\'humidité du sol.',
          type: 'info',
          icon: '🏜️',
        ),
      );
    }

    // Conseil basé sur le vent
    if (currentWeather.windSpeed > 50) {
      advice.add(
        AgriculturalAdvice(
          title: 'Vent fort',
          message:
              'Vents violents attendus. Sécurisez les structures et protégez les cultures fragiles. Évitez les pulvérisations.',
          type: 'danger',
          icon: '💨',
        ),
      );
    } else if (currentWeather.windSpeed > 30) {
      advice.add(
        AgriculturalAdvice(
          title: 'Vent modéré',
          message:
              'Vents soutenus. Attention aux cultures en hauteur et aux installations légères.',
          type: 'warning',
          icon: '🌬️',
        ),
      );
    }

    // Conseil basé sur les prévisions de pluie
    final hasRain = forecast.any((f) => f.precipitationProbability > 50);
    if (hasRain) {
      advice.add(
        AgriculturalAdvice(
          title: 'Pluie prévue',
          message:
              'Des précipitations sont attendues dans les prochains jours. Retardez les semis et les traitements phytosanitaires.',
          type: 'info',
          icon: '🌧️',
        ),
      );
    }

    // Conseil basé sur la succession de jours secs
    final consecutiveDryDays = _countConsecutiveDryDays(forecast);
    if (consecutiveDryDays >= 5) {
      advice.add(
        AgriculturalAdvice(
          title: 'Période sèche',
          message:
              '$consecutiveDryDays jours sans pluie prévus. Planifiez un arrosage supplémentaire et surveillez l\'humidité du sol.',
          type: 'warning',
          icon: '☀️',
        ),
      );
    }

    // Conseil général si peu d'informations
    if (advice.isEmpty) {
      advice.add(
        AgriculturalAdvice(
          title: 'Conditions normales',
          message:
              'Les conditions météorologiques sont favorables. Continuez vos activités agricoles habituelles.',
          type: 'info',
          icon: '🌤️',
        ),
      );
    }

    return advice;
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

  /// Convertit le code icône OpenWeatherMap en emoji
  static String getWeatherIcon(String iconCode) {
    switch (iconCode) {
      case '01d':
      case '01n':
        return '☀️';
      case '02d':
      case '02n':
        return '⛅';
      case '03d':
      case '03n':
        return '☁️';
      case '04d':
      case '04n':
        return '☁️';
      case '09d':
      case '09n':
        return '🌧️';
      case '10d':
      case '10n':
        return '🌦️';
      case '11d':
      case '11n':
        return '⛈️';
      case '13d':
      case '13n':
        return '❄️';
      case '50d':
      case '50n':
        return '🌫️';
      default:
        return '🌤️';
    }
  }

  /// Formate la vitesse du vent en km/h
  static String formatWindSpeed(double windSpeedMs) {
    final windSpeedKmh = windSpeedMs * 3.6;
    return '${windSpeedKmh.toStringAsFixed(1)} km/h';
  }

  /// Génère des données de démo pour la météo actuelle
  WeatherData _getDemoCurrentWeather(String location) {
    final now = DateTime.now();
    return WeatherData(
      temperature: 24.5,
      feelsLike: 26.0,
      humidity: 65,
      windSpeed: 3.3,
      pressure: 1013,
      visibility: 10,
      description: 'partiellement nuageux',
      icon: '02d',
      dateTime: now,
      location: location,
    );
  }

  /// Génère des données de démo pour les prévisions sur 7 jours
  List<ForecastData> _getDemoForecast() {
    final now = DateTime.now();
    final List<ForecastData> forecasts = [];

    final descriptions = [
      'ensoleillé',
      'partiellement nuageux',
      'nuageux',
      'légères pluies',
      'ensoleillé',
      'partiellement nuageux',
      'ensoleillé',
    ];

    final icons = ['01d', '02d', '03d', '10d', '01d', '02d', '01d'];

    for (int i = 0; i < 7; i++) {
      final date = now.add(Duration(days: i));
      final baseTemp = 22.0 + (i % 3);

      forecasts.add(
        ForecastData(
          dateTime: DateTime(date.year, date.month, date.day, 12),
          temperature: baseTemp,
          tempMin: baseTemp - 3,
          tempMax: baseTemp + 4,
          humidity: 60 + (i % 20),
          windSpeed: 2.5 + (i % 3),
          description: descriptions[i],
          icon: icons[i],
          precipitationProbability: i == 3 ? 60 : (i % 2) * 20,
        ),
      );
    }

    return forecasts;
  }
}
