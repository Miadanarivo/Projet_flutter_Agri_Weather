import 'dart:convert';
import 'dart:developer';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/parcel.dart';
import '../services/api_service.dart';

class ParcelService {
  static const String _storageKey = 'parcels';
  static ParcelService? _instance;
  final SharedPreferences _prefs;

  List<Parcel> _parcels = [];

  ParcelService._(this._prefs) {
    _loadParcels();
  }

  static void resetInstance() {
    _instance = null;
  }

  static Future<ParcelService> getInstance() async {
    if (_instance != null) return _instance!;
    final prefs = await SharedPreferences.getInstance();
    _instance = ParcelService._(prefs);
    return _instance!;
  }

  List<Parcel> get parcels => List.unmodifiable(_parcels);

  void _loadParcels() {
    final data = _prefs.getString(_storageKey);
    if (data != null) {
      final List<dynamic> decoded = jsonDecode(data);
      _parcels = decoded.map((json) => Parcel.fromJson(json)).toList();
    }
  }

  Future<void> _saveParcels() async {
    final data = jsonEncode(_parcels.map((p) => p.toJson()).toList());
    await _prefs.setString(_storageKey, data);
  }

  Future<Parcel> addParcel(Parcel parcel) async {
    final token = _prefs.getString('token');
    if (token != null) {
      final apiResult = await ApiService.createParcel(token, parcel);
      if (apiResult.containsKey('parcel')) {
        final Map<String, dynamic> parcelJson = apiResult['parcel'];
        final newParcel = Parcel(
          id: parcelJson['id'],
          name: parcelJson['name'] ?? parcel.name,
          area: (parcelJson['area'] as num?)?.toDouble() ?? parcel.area,
          cropType: parcelJson['crop_type'] ?? parcel.cropType,
          location: parcelJson['location'] ?? parcel.location,
          soilType: parcelJson['soil_type'] ?? parcel.soilType,
          plantingDate: parcelJson['planting_date'] != null
              ? DateTime.parse(parcelJson['planting_date'])
              : parcel.plantingDate,
          expectedHarvestDate: parcelJson['expected_harvest_date'] != null
              ? DateTime.parse(parcelJson['expected_harvest_date'])
              : parcel.expectedHarvestDate,
          notes: parcelJson['notes'] ?? parcel.notes,
          status: parcelJson['status'] ?? parcel.status,
          latitude: parcelJson['latitude'] != null
              ? (parcelJson['latitude'] as num).toDouble()
              : parcel.latitude,
          longitude: parcelJson['longitude'] != null
              ? (parcelJson['longitude'] as num).toDouble()
              : parcel.longitude,
        );
        _parcels.add(newParcel);
        await _saveParcels();
        return newParcel;
      }
    }

    final newParcel = Parcel(
      id: _parcels.isEmpty
          ? 1
          : _parcels.map((p) => p.id ?? 0).reduce((a, b) => a > b ? a : b) + 1,
      name: parcel.name,
      area: parcel.area,
      cropType: parcel.cropType,
      location: parcel.location,
      soilType: parcel.soilType,
      plantingDate: parcel.plantingDate,
      expectedHarvestDate: parcel.expectedHarvestDate,
      notes: parcel.notes,
      status: parcel.status,
      latitude: parcel.latitude,
      longitude: parcel.longitude,
    );
    _parcels.add(newParcel);
    await _saveParcels();
    return newParcel;
  }

  Future<void> updateParcel(Parcel parcel) async {
    final token = _prefs.getString('token');
    if (token != null) {
      await ApiService.updateParcel(token, parcel.id!, parcel);
    }

    final index = _parcels.indexWhere((p) => p.id == parcel.id);
    if (index != -1) {
      _parcels[index] = parcel;
      await _saveParcels();
    }
  }

  Future<void> deleteParcel(int id) async {
    final token = _prefs.getString('token');
    if (token != null) {
      await ApiService.deleteParcel(token, id);
    }

    _parcels.removeWhere((p) => p.id == id);
    await _saveParcels();
  }

  Parcel? getParcelById(int id) {
    try {
      return _parcels.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> loadFromServer() async {
    final token = _prefs.getString('token');
    if (token == null) return;

    try {
      final apiResult = await ApiService.getParcelles(token);
      if (apiResult.containsKey('parcels')) {
        final List<dynamic> parcelsList = apiResult['parcels'];
        _parcels = parcelsList
            .map(
              (json) => Parcel(
                id: json['id'],
                name: json['name'] ?? 'Parcelle sans nom',
                area: (json['area'] as num?)?.toDouble() ?? 0.0,
                cropType: json['crop_type'] ?? 'Inconnu',
                location: json['location'] ?? 'Localisation inconnue',
                soilType: json['soil_type'],
                plantingDate: json['planting_date'] != null
                    ? DateTime.parse(json['planting_date'])
                    : null,
                expectedHarvestDate: json['expected_harvest_date'] != null
                    ? DateTime.parse(json['expected_harvest_date'])
                    : null,
                notes: json['notes'],
                status: json['status'] ?? 'active',
                latitude: json['latitude'] != null
                    ? (json['latitude'] as num).toDouble()
                    : null,
                longitude: json['longitude'] != null
                    ? (json['longitude'] as num).toDouble()
                    : null,
              ),
            )
            .toList();
        await _saveParcels();
      }
    } catch (e) {
      print('Erreur de chargement des parcelles: $e');
    }
  }
}
