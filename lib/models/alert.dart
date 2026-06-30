enum AlertType {
  heavyRain('Pluie forte', 'water_drop', 'alertes'),
  drought('Sécheresse', 'wb_sunny', 'warning'),
  strongWind('Vent violent', 'air', 'danger'),
  frost('Gel', 'ac_unit', 'info');

  final String label;
  final String iconName;
  final String colorName;

  const AlertType(this.label, this.iconName, this.colorName);
}

enum AlertSeverity {
  info('Information', 'info'),
  warning('Attention', 'warning'),
  danger('Danger', 'danger'),
  critical('Critique', 'critical');

  final String label;
  final String colorName;

  const AlertSeverity(this.label, this.colorName);
}

class WeatherAlert {
  final String id;
  final AlertType type;
  final AlertSeverity severity;
  final String title;
  final String message;
  final String location;
  final DateTime createdAt;
  final DateTime? expiresAt;
  final bool isRead;
  final Map<String, dynamic>? weatherData;

  WeatherAlert({
    required this.id,
    required this.type,
    required this.severity,
    required this.title,
    required this.message,
    required this.location,
    required this.createdAt,
    this.expiresAt,
    this.isRead = false,
    this.weatherData,
  });

  WeatherAlert copyWith({
    String? id,
    AlertType? type,
    AlertSeverity? severity,
    String? title,
    String? message,
    String? location,
    DateTime? createdAt,
    DateTime? expiresAt,
    bool? isRead,
    Map<String, dynamic>? weatherData,
  }) {
    return WeatherAlert(
      id: id ?? this.id,
      type: type ?? this.type,
      severity: severity ?? this.severity,
      title: title ?? this.title,
      message: message ?? this.message,
      location: location ?? this.location,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      isRead: isRead ?? this.isRead,
      weatherData: weatherData ?? this.weatherData,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'severity': severity.name,
      'title': title,
      'message': message,
      'location': location,
      'createdAt': createdAt.toIso8601String(),
      'expiresAt': expiresAt?.toIso8601String(),
      'isRead': isRead,
      'weatherData': weatherData,
    };
  }

  factory WeatherAlert.fromJson(Map<String, dynamic> json) {
    return WeatherAlert(
      id: json['id'] as String,
      type: AlertType.values.firstWhere((e) => e.name == json['type']),
      severity: AlertSeverity.values.firstWhere(
        (e) => e.name == json['severity'],
      ),
      title: json['title'] as String,
      message: json['message'] as String,
      location: json['location'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'] as String)
          : null,
      isRead: json['isRead'] as bool? ?? false,
      weatherData: json['weatherData'] as Map<String, dynamic>?,
    );
  }

  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }
}
