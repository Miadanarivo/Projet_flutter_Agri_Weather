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
import 'parcel_detail_screen.dart';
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
              child: const Icon(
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
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ParcelDetailScreen(parcel: parcel)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final languageService = Provider.of<LanguageService>(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background Map (top half)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.of(context).size.height * 0.55,
            child: _buildMapBackground(),
          ),
          // Content overlay
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(languageService),
                Expanded(
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.parcelles,
                          ),
                        )
                      : _buildScrollableList(),
                ),
              ],
            ),
          ),
        ],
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
        child: const Icon(Icons.add_rounded, size: 28, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildTopBar(LanguageService languageService) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      // Transparent to show map beneath
      color: Colors.transparent,
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.9),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              color: AppColors.parcelles,
              onPressed: () => Navigator.maybePop(context),
            ),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Mes Parcelles',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppColors.parcelles,
                ),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.9),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.add_rounded),
              color: AppColors.parcelles,
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddParcelScreen()),
                );
                if (result == true) _loadParcels();
              },
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.9),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.notifications_none_rounded),
              color: AppColors.parcelles,
              onPressed: () {},
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapBackground() {
    final initialCenter = _parcelMarkers.isNotEmpty
        ? _parcelMarkers.first.point
        : const LatLng(46.869107, -18.766947);

    return FlutterMap(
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
    );
  }

  Widget _buildScrollableList() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: ListView.builder(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).size.height * 0.25,
            left: 16,
            right: 16,
            bottom: 90,
          ),
          itemCount: _parcels.length,
          itemBuilder: (context, index) {
            return _buildParcelCard(_parcels[index]);
          },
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
        borderRadius: BorderRadius.circular(16),
        border: Border(
          left: BorderSide(
            color: info.statusColor,
            width: 8,
          ), // Left colored border
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.hardEdge,
      child: InkWell(
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ParcelDetailScreen(parcel: parcel),
            ),
          );
          if (result == true) _loadParcels();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: info.statusColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(info.icon, color: info.statusColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          parcel.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.agriculture,
                              size: 14,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              parcel.cropType,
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: info.statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      info.statusLabel,
                      style: TextStyle(
                        color: info.statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SUPERFICIE',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${parcel.area.toStringAsFixed(1)} Ha',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        info.rightLabel,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        info.rightValue,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: info.rightColor,
                        ),
                      ),
                    ],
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
          statusLabel: 'ATTENTION',
          statusColor: Colors.orange, // Orange for fallow/attention
          rightLabel: 'ALERTE',
          rightValue: 'Stress Hydrique',
          rightColor: Colors.orange,
        );
      case 'harvested':
        return _ParcelCardInfo(
          icon: Icons.check_circle_outline,
          statusLabel: 'STABLE',
          statusColor: AppColors.primaryDark, // Dark green for harvested/stable
          rightLabel: 'HUMIDITÉ',
          rightValue: '82%',
          rightColor: AppColors.primaryDark,
        );
      default:
        return _ParcelCardInfo(
          icon: Icons.grass_rounded,
          statusLabel: 'BON',
          statusColor: AppColors.parcelles, // Green for good
          rightLabel: 'DERNIÈRE PLUIE',
          rightValue: 'Hier, 12mm',
          rightColor: AppColors.parcelles,
        );
    }
  }

  Widget _buildBottomNavBar(LanguageService languageService) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.border.withValues(alpha: 0.7)),
        ),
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
              color: isActive ? AppColors.parcelles : AppColors.textSecondary,
              size: 21,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isActive ? AppColors.parcelles : AppColors.textSecondary,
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
  final String statusLabel;
  final Color statusColor;
  final String rightLabel;
  final String rightValue;
  final Color rightColor;

  _ParcelCardInfo({
    required this.icon,
    required this.statusLabel,
    required this.statusColor,
    required this.rightLabel,
    required this.rightValue,
    required this.rightColor,
  });
}
