import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../models/parcel.dart';
import '../services/language_service.dart';
import '../services/parcel_service.dart';
import '../theme/app_theme.dart';
import 'add_parcel_screen.dart';
import 'advice_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'weather_screen.dart';

class ParcelsScreen extends StatefulWidget {
  const ParcelsScreen({super.key});

  @override
  State<ParcelsScreen> createState() => _ParcelsScreenState();
}

class _ParcelsScreenState extends State<ParcelsScreen> {
  List<Parcel> _parcels = [];
  bool _isLoading = true;
  List<Marker> _parcelMarkers = [];

  @override
  void initState() {
    super.initState();
    _loadParcels();
  }

  Future<void> _loadParcels() async {
    setState(() => _isLoading = true);
    try {
      final parcelService = await ParcelService.getInstance();
      await parcelService.loadFromServer();
      final parcels = parcelService.parcels;
      setState(() {
        _parcels = parcels.cast<Parcel>().toList();
        _parcelMarkers = _createParcelMarkers(_parcels);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  List<Marker> _createParcelMarkers(List<Parcel> parcels) {
    return parcels
        .where((parcel) => parcel.latitude != null && parcel.longitude != null)
        .map<Marker>(
          (parcel) => Marker(
            width: 40,
            height: 40,
            point: LatLng(parcel.latitude!, parcel.longitude!),
            child: GestureDetector(
              onTap: () => _showParcelInfo(parcel),
              child: Icon(
                Icons.location_on_rounded,
                color: AppColors.parcelles,
                size: 32,
              ),
            ),
          ),
        )
        .toList();
  }

  void _showParcelInfo(Parcel parcel) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              parcel.name,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.agriculture, size: 18, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Culture : ${parcel.cropType}',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Superficie : ${parcel.area.toStringAsFixed(1)} ha'),
            if (parcel.latitude != null && parcel.longitude != null) ...[
              const SizedBox(height: 8),
              Text(
                'GPS : ${parcel.latitude!.toStringAsFixed(5)}, ${parcel.longitude!.toStringAsFixed(5)}',
              ),
            ],
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _openParcelEditor(parcel);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.parcelles,
              ),
              child: const Text('Modifier la parcelle'),
            ),
          ],
        ),
      ),
    );
  }

  void _openParcelEditor(Parcel parcel) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddParcelScreen(parcel: parcel)),
    );
    if (result == true) {
      _loadParcels();
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageService = Provider.of<LanguageService>(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(languageService),
            Expanded(
              child: _isLoading ? const Center(child: CircularProgressIndicator()) : _buildParcelContent(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(languageService),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.parcelles,
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddParcelScreen()),
          );
          if (result == true) _loadParcels();
        },
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildTopBar(LanguageService languageService) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: AppColors.surface,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            color: AppColors.primaryDark,
            onPressed: () => Navigator.maybePop(context),
          ),
          Expanded(
            child: Text(
              'Mes Parcelles',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: AppColors.primaryDark,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_rounded),
            color: AppColors.primaryDark,
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddParcelScreen()),
              );
              if (result == true) _loadParcels();
            },
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            color: AppColors.primaryDark,
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildParcelContent() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          children: [
            _buildMapCard(),
            const SizedBox(height: 18),
            ..._parcels.map(_buildParcelCard).toList(),
            const SizedBox(height: 90),
          ],
        ),
      ),
    );
  }

  Widget _buildMapCard() {
    final initialCenter = _parcelMarkers.isNotEmpty
        ? _parcelMarkers.first.point
        : const LatLng(46.869107, -18.766947);

    return Container(
      height: 320,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              center: initialCenter,
              zoom: 9,
              interactiveFlags: InteractiveFlag.drag | InteractiveFlag.pinchZoom,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.agriweather',
              ),
              if (_parcelMarkers.isNotEmpty) MarkerLayer(markers: _parcelMarkers),
            ],
          ),
          Positioned(
            top: 14,
            right: 14,
            child: Column(
              children: [
                _buildMapActionButton(Icons.layers),
                const SizedBox(height: 12),
                _buildMapActionButton(Icons.my_location),
                const SizedBox(height: 12),
                _buildMapActionButton(Icons.settings_outlined),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapActionButton(IconData icon) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 46,
          height: 46,
          alignment: Alignment.center,
          child: Icon(icon, color: AppColors.primaryDark, size: 22),
        ),
      ),
    );
  }

  Widget _buildParcelCard(Parcel parcel) {
    final info = _buildParcelCardInfo(parcel);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: InkWell(
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddParcelScreen(parcel: parcel)),
          );
          if (result == true) _loadParcels();
        },
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: info.dotColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(info.icon, color: info.dotColor, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          parcel.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.agriculture, size: 14, color: AppColors.textSecondary),
                            const SizedBox(width: 6),
                            Text(
                              'Culture : ${parcel.cropType}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: info.statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      info.statusLabel,
                      style: TextStyle(
                        color: info.statusColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'SUPERFICIE',
                          style: TextStyle(
                            fontSize: 12,
                            letterSpacing: 0.8,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${parcel.area.toStringAsFixed(1)} Ha',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          info.rightLabel,
                          style: const TextStyle(
                            fontSize: 12,
                            letterSpacing: 0.8,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          info.rightValue,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: info.rightColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  _ParcelCardInfo _buildParcelCardInfo(Parcel parcel) {
    switch (parcel.status.toLowerCase()) {
      case 'fallow':
        return _ParcelCardInfo(
          icon: Icons.warning_amber_rounded,
          dotColor: AppColors.alertes,
          statusLabel: 'ATTENTION',
          statusColor: AppColors.alertes,
          rightLabel: 'ALERTE',
          rightValue: 'Stress Hydrique',
          rightColor: AppColors.alertes,
        );
      case 'harvested':
        return _ParcelCardInfo(
          icon: Icons.check_circle_outline,
          dotColor: AppColors.info,
          statusLabel: 'STABLE',
          statusColor: AppColors.info,
          rightLabel: 'HUMIDITÉ',
          rightValue: '82%',
          rightColor: AppColors.info,
        );
      default:
        return _ParcelCardInfo(
          icon: Icons.grass_rounded,
          dotColor: AppColors.parcelles,
          statusLabel: 'BON',
          statusColor: AppColors.success,
          rightLabel: 'DERNIÈRE PLUIE',
          rightValue: 'Hier, 12mm',
          rightColor: AppColors.success,
        );
    }
  }

  Widget _buildBottomNavBar(LanguageService languageService) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border.withValues(alpha: 0.7))),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                Icons.home_rounded,
                languageService.getText('accueil'),
                false,
                () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                  );
                },
              ),
              _buildNavItem(
                Icons.wb_sunny_rounded,
                languageService.getText('meteo'),
                false,
                () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const WeatherScreen()),
                  );
                },
              ),
              _buildNavItem(
                Icons.map_outlined,
                languageService.getText('parcelles'),
                true,
                () {},
              ),
              _buildNavItem(
                Icons.lightbulb_outline_rounded,
                languageService.getText('conseils'),
                false,
                () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const AdviceScreen()),
                  );
                },
              ),
              _buildNavItem(
                Icons.person_rounded,
                languageService.getText('monProfil'),
                false,
                () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    IconData icon,
    String label,
    bool isActive,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 62,
        height: 48,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isActive ? AppColors.primary : AppColors.textSecondary,
              size: 21,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isActive ? AppColors.primary : AppColors.textSecondary,
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w900 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ParcelCardInfo {
  final IconData icon;
  final Color dotColor;
  final String statusLabel;
  final Color statusColor;
  final String rightLabel;
  final String rightValue;
  final Color rightColor;

  _ParcelCardInfo({
    required this.icon,
    required this.dotColor,
    required this.statusLabel,
    required this.statusColor,
    required this.rightLabel,
    required this.rightValue,
    required this.rightColor,
  });
}
