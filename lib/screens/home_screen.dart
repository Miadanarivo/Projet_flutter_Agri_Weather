import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/alert.dart';
import '../models/parcel.dart';
import '../models/weather_data.dart';
import '../services/alert_service.dart';
import '../services/language_service.dart';
import '../services/parcel_service.dart';
import '../services/weather_service.dart';
import '../theme/app_theme.dart';
import 'advice_screen.dart';
import 'add_parcel_screen.dart';
import 'alerts_screen.dart';
import 'parcels_screen.dart';
import 'profile_screen.dart';
import 'weather_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _userName = '';
  bool _profileCompleted = false;
  int _unreadAlertsCount = 0;
  WeatherData? _currentWeather;
  List<Parcel> _parcels = [];
  List<WeatherAlert> _activeAlerts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
    _loadDashboardData();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _userName = prefs.getString('userName') ?? 'Jean';
      _profileCompleted = prefs.getBool('profileCompleted') ?? false;
    });
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);

    try {
      // Reset and reload parcels to get fresh data
      ParcelService.resetInstance();
      final parcelService = await ParcelService.getInstance();
      final prefs = await SharedPreferences.getInstance();
      final location = prefs.getString('location') ?? 'Antsirabe';
      final weatherService = WeatherService();
      final weather = await weatherService.getCurrentWeather(location);
      final alertService = AlertService(prefs);
      final alerts = alertService.getActiveAlerts();

      List<WeatherAlert> droughtAlert = [];
      if (weather != null) {
        final forecast = <ForecastData>[
          ForecastData(
            dateTime: DateTime.now().add(const Duration(days: 1)),
            temperature: 25,
            tempMin: 20,
            tempMax: 28,
            humidity: 60,
            windSpeed: 3,
            description: 'ensoleillé',
            icon: '01d',
            precipitationProbability: 10,
          ),
          ForecastData(
            dateTime: DateTime.now().add(const Duration(days: 2)),
            temperature: 24,
            tempMin: 19,
            tempMax: 27,
            humidity: 64,
            windSpeed: 3.4,
            description: 'partiellement nuageux',
            icon: '02d',
            precipitationProbability: 15,
          ),
          ForecastData(
            dateTime: DateTime.now().add(const Duration(days: 3)),
            temperature: 26,
            tempMin: 21,
            tempMax: 29,
            humidity: 58,
            windSpeed: 2.8,
            description: 'ensoleillé',
            icon: '01d',
            precipitationProbability: 5,
          ),
        ];

        droughtAlert = alertService
            .analyzeWeatherConditions(weather, forecast, location)
            .where((alert) => alert.type == AlertType.drought)
            .toList();
      }

      if (!mounted) return;
      setState(() {
        _parcels = parcelService.parcels.take(3).toList();
        _currentWeather = weather;
        _activeAlerts = [...alerts, ...droughtAlert].take(5).toList();
        _unreadAlertsCount = alertService.getUnreadCount();
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageService = Provider.of<LanguageService>(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadDashboardData,
              color: AppColors.primary,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(child: _buildHeader(languageService)),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        _buildWeatherCard(languageService),
                        const SizedBox(height: 18),
                        _buildParcelsSection(languageService),
                        const SizedBox(height: 20),
                        if (!_profileCompleted)
                          _buildProfileCompletionBanner(languageService),
                        const SizedBox(height: 20),
                        _buildAdvicesSection(languageService),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: _buildBottomNavBar(languageService),
    );
  }

  Widget _buildHeader(LanguageService languageService) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.border.withValues(alpha: 0.8),
                ),
              ),
              child: const Icon(
                Icons.agriculture_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                languageService.getText('appTitle'),
                style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Stack(
              clipBehavior: Clip.none,
              children: [
                _buildCircleButton(
                  icon: Icons.notifications_none_rounded,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AlertsScreen()),
                    );
                  },
                ),
                if (_unreadAlertsCount > 0)
                  Positioned(
                    top: 5,
                    right: 5,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherCard(LanguageService languageService) {
    final weather = _currentWeather;
    final temperature = weather?.temperature.toStringAsFixed(0) ?? '--';
    final location = weather?.location ?? 'Antsirabe';
    final description = weather == null
        ? 'Météo indisponible'
        : _capitalizeFirst(weather.description);
    final humidity = weather?.humidity.toString() ?? '--';
    final wind = weather == null
        ? '--'
        : (weather.windSpeed * 3.6).toStringAsFixed(0);
    final weatherIcon = weather == null
        ? '☀️'
        : WeatherService.getWeatherIcon(weather.icon);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    languageService.getText('accueil'),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Bonjour, $_userName 👋',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            _buildCircleButton(
              icon: Icons.refresh_rounded,
              onTap: _loadDashboardData,
            ),
          ],
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WeatherScreen()),
            );
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryDark.withValues(alpha: 0.18),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -8,
                  top: -10,
                  child: Icon(
                    Icons.grain_rounded,
                    color: Colors.white.withValues(alpha: 0.08),
                    size: 112,
                  ),
                ),
                Positioned(
                  right: 18,
                  top: 26,
                  child: Text(
                    weatherIcon,
                    style: const TextStyle(fontSize: 42),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$temperature°C',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '$description • $location',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          _buildWeatherMeta(
                            Icons.water_drop_outlined,
                            '$humidity% Humidité',
                          ),
                          const SizedBox(width: 18),
                          _buildWeatherMeta(
                            Icons.air_rounded,
                            '$wind km/h Vent',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWeatherMeta(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 13),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Future<void> _completeProfile() async {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
  }

  Widget _buildProfileCompletionBanner(LanguageService languageService) {
    return InkWell(
      onTap: _completeProfile,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF9800), Color(0xFFFF6F00)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF9800).withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_add_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    languageService.getText('completezVotreProfil'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    languageService.getText('completezVotreProfilTexte'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Colors.white,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParcelsSection(LanguageService languageService) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: languageService.getText('parcelles'),
          action: 'VOIR TOUT',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ParcelsScreen()),
            );
          },
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 94,
          child: _parcels.isEmpty
              ? _buildEmptyParcelCard(languageService)
              : ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _parcels.length < 3
                      ? _parcels.length + 1
                      : _parcels.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    if (index >= _parcels.length) {
                      return _buildAddParcelCard(languageService);
                    }
                    return _buildParcelCard(_parcels[index]);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildParcelCard(Parcel parcel) {
    final crop = _cropStyle(parcel.cropType);

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ParcelsScreen()),
        );
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 118,
        padding: const EdgeInsets.all(12),
        decoration: _softCardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 31,
              height: 31,
              decoration: BoxDecoration(
                color: crop.color.withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
              child: Icon(crop.icon, color: crop.color, size: 18),
            ),
            const Spacer(),
            Text(
              parcel.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              _statusLabel(parcel.status),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: crop.color,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddParcelCard(LanguageService languageService) {
    return InkWell(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddParcelScreen()),
        );
        _loadDashboardData();
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 118,
        padding: const EdgeInsets.all(12),
        decoration: _softCardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 31,
              height: 31,
              decoration: const BoxDecoration(
                color: Color(0xFFE3F2E5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_rounded,
                color: AppColors.primary,
                size: 19,
              ),
            ),
            const Spacer(),
            Text(
              languageService.getText('ajouter'),
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              languageService.getText('nouvelleParcelle'),
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyParcelCard(LanguageService languageService) {
    return InkWell(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddParcelScreen()),
        );
        _loadDashboardData();
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: _softCardDecoration(),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: const Color(0xFFE3F2E5),
              child: Icon(Icons.add_rounded, color: AppColors.primary),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    languageService.getText('ajouterPremiereParcelle'),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    languageService.getText('suivreCultureSurfaceAlertes'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdvicesSection(LanguageService languageService) {
    final alerts = _activeAlerts.isEmpty
        ? [
            WeatherAlert(
              id: 'irrigation',
              type: AlertType.drought,
              severity: AlertSeverity.info,
              title: "Moment idéal pour l'irrigation",
              message: 'Prévu entre 17h et 19h',
              location: _currentWeather?.location ?? '',
              createdAt: DateTime.now(),
            ),
            WeatherAlert(
              id: 'chenilles',
              type: AlertType.heavyRain,
              severity: AlertSeverity.warning,
              title: 'Alerte Chenilles Légionnaires',
              message: 'Signalé dans les zones voisines',
              location: _currentWeather?.location ?? '',
              createdAt: DateTime.now(),
            ),
          ]
        : _activeAlerts.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: languageService.getText('conseils'),
          action: null,
          onTap: null,
        ),
        const SizedBox(height: 10),
        ...alerts.map(
          (alert) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _buildAdviceCard(alert),
          ),
        ),
      ],
    );
  }

  Widget _buildAdviceCard(WeatherAlert alert) {
    final style = _adviceStyle(alert);

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AdviceScreen()),
        );
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border(left: BorderSide(color: style.color, width: 3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: style.color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(style.icon, color: style.color, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    alert.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    alert.message,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String? action,
    required VoidCallback? onTap,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        if (action != null && onTap != null)
          TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              minimumSize: Size.zero,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              action,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 10,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBottomNavBar(LanguageService languageService) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.border.withValues(alpha: 0.7)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                icon: Icons.home_rounded,
                label: languageService.getText('accueil'),
                isActive: true,
                onTap: () {},
              ),
              _buildNavItem(
                icon: Icons.cloud_queue_rounded,
                label: languageService.getText('meteo'),
                isActive: false,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const WeatherScreen()),
                  );
                },
              ),
              _buildNavItem(
                icon: Icons.landscape_rounded,
                label: languageService.getText('parcelles'),
                isActive: false,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ParcelsScreen()),
                  );
                },
              ),
              _buildNavItem(
                icon: Icons.article_outlined,
                label: languageService.getText('conseils'),
                isActive: false,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AdviceScreen()),
                  );
                },
              ),
              _buildNavItem(
                icon: Icons.person_outline_rounded,
                label: languageService.getText('monProfil'),
                isActive: false,
                onTap: () {
                  Navigator.push(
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

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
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
              size: 20,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isActive ? AppColors.primary : AppColors.textSecondary,
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCircleButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, color: AppColors.primaryDark, size: 19),
      ),
    );
  }

  BoxDecoration _softCardDecoration() {
    return BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: AppColors.border.withValues(alpha: 0.8)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  _CropStyle _cropStyle(String cropType) {
    switch (cropType.toLowerCase()) {
      case 'riz':
      case 'rizière':
        return const _CropStyle(Icons.grass_rounded, Color(0xFF47D768));
      case 'vanille':
        return const _CropStyle(Icons.eco_rounded, Color(0xFF55D66D));
      case 'maïs':
      case 'mais':
        return const _CropStyle(Icons.local_florist_rounded, Color(0xFFFF8A00));
      default:
        return const _CropStyle(Icons.agriculture_rounded, AppColors.primary);
    }
  }

  _AdviceStyle _adviceStyle(WeatherAlert alert) {
    if (alert.type == AlertType.drought) {
      return const _AdviceStyle(Icons.water_drop_outlined, Color(0xFF1976D2));
    }

    switch (alert.severity) {
      case AlertSeverity.critical:
      case AlertSeverity.danger:
        return const _AdviceStyle(Icons.bug_report_outlined, AppColors.error);
      case AlertSeverity.warning:
        return const _AdviceStyle(
          Icons.warning_amber_rounded,
          AppColors.warning,
        );
      case AlertSeverity.info:
        return const _AdviceStyle(Icons.info_outline_rounded, AppColors.info);
    }
  }

  String _statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return 'Stable';
      case 'fallow':
        return 'Repos';
      case 'harvested':
        return 'Récolté';
      default:
        return _capitalizeFirst(status);
    }
  }

  String _capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}

class _CropStyle {
  final IconData icon;
  final Color color;

  const _CropStyle(this.icon, this.color);
}

class _AdviceStyle {
  final IconData icon;
  final Color color;

  const _AdviceStyle(this.icon, this.color);
}
