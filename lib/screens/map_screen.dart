import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/parcel.dart';
import '../theme/app_theme.dart';

class MapScreen extends StatefulWidget {
  final List<Parcel> parcels;
  final Function(LatLng)? onLocationSelected;
  final bool showParcels;
  final bool selectable;

  const MapScreen({
    super.key,
    required this.parcels,
    this.onLocationSelected,
    this.showParcels = true,
    this.selectable = false,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  Position? _currentPosition;
  Set<Marker> _markers = {};
  LatLng? _selectedLocation;

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    await _getCurrentLocation();
    if (widget.showParcels) {
      _addParcelMarkers();
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      final permission = await Permission.location.request();
      if (permission != PermissionStatus.granted) {
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _currentPosition = position;
      });

      _mapController.move(LatLng(position.latitude, position.longitude), 14);
    } catch (e) {
      debugPrint('Erreur de géolocalisation: $e');
    }
  }

  void _addParcelMarkers() {
    final markers = <Marker>{};

    for (final parcel in widget.parcels) {
      if (parcel.latitude != null && parcel.longitude != null) {
        markers.add(
          Marker(
            point: LatLng(parcel.latitude!, parcel.longitude!),
            width: 40,
            height: 40,
            child: GestureDetector(
              onTap: () {
                _showParcelInfo(parcel);
              },
              child: Icon(
                Icons.location_on_rounded,
                color: AppColors.parcelles,
                size: 40,
              ),
            ),
          ),
        );
      }
    }

    setState(() {
      _markers = markers;
    });
  }

  void _showParcelInfo(Parcel parcel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        ),
        title: Text(
          parcel.name,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Culture: ${parcel.cropType}'),
            Text('Superficie: ${parcel.area.toStringAsFixed(1)} ha'),
            if (parcel.latitude != null && parcel.longitude != null)
              Text(
                'GPS: ${parcel.latitude!.toStringAsFixed(6)}, ${parcel.longitude!.toStringAsFixed(6)}',
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _onMapTapped(LatLng position) {
    if (widget.selectable) {
      setState(() {
        _selectedLocation = position;
      });

      // Ajouter un marqueur temporaire pour la position sélectionnée
      _markers = {
        Marker(
          point: position,
          width: 60,
          height: 60,
          child: Icon(Icons.location_on_rounded, color: Colors.red, size: 60),
        ),
      };

      widget.onLocationSelected?.call(position);

      // Afficher un SnackBar avec confirmation
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Position sélectionnée avec succès !',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.parcelles,
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final initialPosition = _currentPosition != null
        ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
        : const LatLng(46.603354, 1.888334);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.selectable
              ? 'Sélectionner un emplacement'
              : 'Carte des parcelles',
        ),
        actions: [
          if (widget.selectable && _selectedLocation != null)
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                Navigator.pop(context, _selectedLocation);
              },
              child: const Text(
                'Confirmer',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: LatLng(
                initialPosition.latitude,
                initialPosition.longitude,
              ),
              initialZoom: 14,
              onTap: widget.selectable
                  ? (tapPosition, point) => _onMapTapped(point)
                  : null,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.agriweather',
              ),
              if (widget.showParcels) MarkerLayer(markers: _markers.toList()),
            ],
          ),
          if (widget.selectable)
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Appuyez sur la carte pour sélectionner l\'emplacement de la parcelle',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _getCurrentLocation,
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.gps_fixed_rounded, color: Colors.white),
        label: const Text(
          'Ma position',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
