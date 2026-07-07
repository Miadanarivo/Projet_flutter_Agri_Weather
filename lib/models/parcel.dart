class Parcel {
  final int? id;
  final String name;
  final double area; // in hectares
  final String cropType;
  final String location;
  final String? soilType;
  final DateTime? plantingDate;
  final DateTime? expectedHarvestDate;
  final String? notes;
  final String status; // 'active', 'fallow', 'harvested'
  final double? latitude;
  final double? longitude;

  Parcel({
    this.id,
    required this.name,
    required this.area,
    required this.cropType,
    required this.location,
    this.soilType,
    this.plantingDate,
    this.expectedHarvestDate,
    this.notes,
    this.status = 'active',
    this.latitude,
    this.longitude,
  });

  Parcel copyWith({
    int? id,
    String? name,
    double? area,
    String? cropType,
    String? location,
    String? soilType,
    DateTime? plantingDate,
    DateTime? expectedHarvestDate,
    String? notes,
    String? status,
    double? latitude,
    double? longitude,
  }) {
    return Parcel(
      id: id ?? this.id,
      name: name ?? this.name,
      area: area ?? this.area,
      cropType: cropType ?? this.cropType,
      location: location ?? this.location,
      soilType: soilType ?? this.soilType,
      plantingDate: plantingDate ?? this.plantingDate,
      expectedHarvestDate: expectedHarvestDate ?? this.expectedHarvestDate,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'area': area,
      'cropType': cropType,
      'location': location,
      if (soilType != null) 'soilType': soilType,
      if (plantingDate != null) 'plantingDate': plantingDate!.toIso8601String(),
      if (expectedHarvestDate != null)
        'expectedHarvestDate': expectedHarvestDate!.toIso8601String(),
      if (notes != null) 'notes': notes,
      'status': status,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
    };
  }

  factory Parcel.fromJson(Map<String, dynamic> json) {
    return Parcel(
      id: json['id'] as int?,
      name: json['name'] as String? ?? 'Parcelle sans nom',
      area: (json['area'] as num?)?.toDouble() ?? 0.0,
      cropType: json['cropType'] as String? ?? 'Inconnu',
      location: json['location'] as String? ?? 'Localisation inconnue',
      soilType: json['soilType'] as String?,
      plantingDate: json['plantingDate'] != null
          ? DateTime.parse(json['plantingDate'] as String)
          : null,
      expectedHarvestDate: json['expectedHarvestDate'] != null
          ? DateTime.parse(json['expectedHarvestDate'] as String)
          : null,
      notes: json['notes'] as String?,
      status: json['status'] as String? ?? 'active',
      latitude: json['latitude'] != null
          ? (json['latitude'] as num).toDouble()
          : null,
      longitude: json['longitude'] != null
          ? (json['longitude'] as num).toDouble()
          : null,
    );
  }
}
