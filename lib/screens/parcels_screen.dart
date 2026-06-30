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
            width: 38,
            height: 38,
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
            Text('Culture: ${parcel.cropType}'),
            const SizedBox(height: 6),
            Text('Superficie: ${parcel.area.toStringAsFixed(1)} ha'),
            if (parcel.latitude != null && parcel.longitude != null) ...[
              const SizedBox(height: 6),
              Text(
                'GPS: ${parcel.latitude!.toStringAsFixed(5)}, ${parcel.longitude!.toStringAsFixed(5)}',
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
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildTopBar(languageService)),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            languageService.getText('parcelles'),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Gérez vos parcelles agricoles',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AddParcelScreen(),
                          ),
                        );
                        if (result == true) {
                          _loadParcels();
                        }
                      },
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Ajouter'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.parcelles,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (_parcels.isNotEmpty) _buildMapPreview(),
                if (_parcels.isNotEmpty) const SizedBox(height: 20),
                if (_isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (_parcels.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        'Aucune parcelle disponible',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  )
                else
                  ..._parcels.map((parcel) => _buildParcelCard(parcel)),
              ]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNavBar(languageService),
    );
  }

  Widget _buildTopBar(LanguageService languageService) {
    return SafeArea(
      child: Container(
        height: 56,
        color: AppColors.surface,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              color: AppColors.primaryDark,
              onPressed: () => Navigator.maybePop(context),
            ),
            Expanded(
              child: Text(
                languageService.getText('parcelles'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 36),
          ],
        ),
      ),
    );
  }

  Widget _buildMapPreview() {
    final initialCenter = _parcelMarkers.isNotEmpty
        ? _parcelMarkers.first.point
        : const LatLng(46.603354, 1.888334);

    return Container(
      height: 170,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.4)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: FlutterMap(
          options: MapOptions(
            center: initialCenter,
            zoom: 12,
            interactiveFlags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.agriweather',
            ),
            if (_parcelMarkers.isNotEmpty) MarkerLayer(markers: _parcelMarkers),
          ],
        ),
      ),
    );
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

  Widget _buildParcelCard(Parcel parcel) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: InkWell(
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddParcelScreen(parcel: parcel)),
          );
          if (result == true) {
            _loadParcels();
          }
        },
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.parcelles.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.landscape,
                      color: AppColors.parcelles,
                      size: 24,
                    ),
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
                        Text(
                          parcel.cropType,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _parcelStatusLabel(parcel.status),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.success,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildParcelStat(
                    icon: Icons.square_foot,
                    label: 'Superficie',
                    value: '${parcel.area.toStringAsFixed(1)} ha',
                  ),
                  _buildParcelStat(
                    icon: Icons.water_drop,
                    label: 'Dernière pluie',
                    value: 'Hier, 12mm',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildParcelStat({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppColors.textSecondary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _parcelStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'fallow':
        return 'Repos';
      case 'harvested':
        return 'Récolté';
      default:
        return 'Bon';
    }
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
