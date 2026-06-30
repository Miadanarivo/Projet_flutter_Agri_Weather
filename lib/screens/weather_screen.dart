import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_data.dart';
import '../services/language_service.dart';
import '../services/weather_service.dart';
import '../theme/app_theme.dart';
import 'advice_screen.dart';
import 'home_screen.dart';
import 'parcels_screen.dart';
import 'profile_screen.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  WeatherData? _weather;
  List<ForecastData> _forecast = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  Future<void> _loadWeather() async {
    final prefs = await SharedPreferences.getInstance();
    final location = prefs.getString('location') ?? 'Antsirabe';
    final weatherService = WeatherService();
    final weather = await weatherService.getCurrentWeather(location);
    if (!mounted) return;
    setState(() {
      _weather = weather;
      _forecast = _buildDemoForecast();
      _isLoading = false;
    });
  }

  List<ForecastData> _buildDemoForecast() {
    final now = DateTime.now();
    return List.generate(7, (index) {
      final date = now.add(Duration(days: index));
      return ForecastData(
        dateTime: date,
        temperature: 22 + index % 4,
        tempMin: 18 + index % 3,
        tempMax: 26 + index % 3,
        humidity: 55 + index * 2,
        windSpeed: 3 + (index % 3),
        description: index % 3 == 0 ? 'ensoleillé' : 'partiellement nuageux',
        icon: index % 3 == 0 ? '01d' : '02d',
        precipitationProbability: index % 4 * 5,
      );
    });
  }

  String _translateWeather(
    String description,
    LanguageService languageService,
  ) {
    final code = languageService.currentLocale.languageCode;
    if (code == 'mg') {
      if (description.toLowerCase().contains('nuageux')) {
        return 'Mari-pirahiana';
      } else if (description.toLowerCase().contains('pluie')) {
        return 'Mпангика ny orana';
      } else if (description.toLowerCase().contains('éclaircies')) {
        return 'Mazava ny andro';
      } else if (description.toLowerCase().contains('ensoleillé')) {
        return 'Mazava loatra';
      }
      return description;
    }
    return description;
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
              onRefresh: _loadWeather,
              color: AppColors.primary,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(child: _buildTopBar(languageService)),
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        _buildLocationHeader(languageService),
                        const SizedBox(height: 16),
                        _buildMainCard(languageService),
                        const SizedBox(height: 20),
                        _buildHourlySection(languageService),
                        const SizedBox(height: 20),
                        _buildDailySection(languageService),
                        const SizedBox(height: 20),
                        _buildAgriculturalSection(languageService),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: _buildBottomNavBar(languageService),
    );
  }

  Widget _buildTopBar(LanguageService languageService) {
    return SafeArea(
      bottom: false,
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
                languageService.getText('meteo'),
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

  Widget _buildLocationHeader(LanguageService languageService) {
    return Row(
      children: [
        Icon(Icons.location_on_rounded, color: AppColors.primary, size: 18),
        const SizedBox(width: 6),
        Text(
          _weather?.location ?? 'Antsirabe',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildMainCard(LanguageService languageService) {
    final weather = _weather;
    final temp = weather?.temperature.toStringAsFixed(0) ?? '--';
    final desc = weather == null
        ? '--'
        : _translateWeather(weather.description, languageService);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$temp°C',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 42,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            desc,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHourlySection(LanguageService languageService) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${languageService.getText('previsions')} ${languageService.getText('horaires')}',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 110,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _forecast.length,
            itemBuilder: (context, index) {
              final item = _forecast[index];
              final hour = item.dateTime.hour;
              final temp = item.temperature.toStringAsFixed(0);
              final icon = WeatherService.getWeatherIcon(item.icon);
              final desc = _translateWeather(item.description, languageService);
              return Container(
                width: 72,
                margin: EdgeInsets.only(
                  right: index < _forecast.length - 1 ? 10 : 0,
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.border.withValues(alpha: 0.7),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$hour:00',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(icon, style: const TextStyle(fontSize: 18)),
                    const SizedBox(height: 6),
                    Text(
                      '$temp°C',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDailySection(LanguageService languageService) {
    final monday = DateTime.now().add(const Duration(days: 1));
    final days = [
      _buildDayTile(languageService, 'lu', monday, 23, 20, '01d'),
      _buildDayTile(
        languageService,
        'ma',
        monday.add(const Duration(days: 1)),
        24,
        21,
        '02d',
      ),
      _buildDayTile(
        languageService,
        'me',
        monday.add(const Duration(days: 2)),
        22,
        19,
        '01d',
      ),
      _buildDayTile(
        languageService,
        'je',
        monday.add(const Duration(days: 3)),
        25,
        20,
        '02d',
      ),
      _buildDayTile(
        languageService,
        've',
        monday.add(const Duration(days: 4)),
        23,
        19,
        '01d',
      ),
      _buildDayTile(
        languageService,
        'sa',
        monday.add(const Duration(days: 5)),
        24,
        20,
        '02d',
      ),
      _buildDayTile(
        languageService,
        'di',
        monday.add(const Duration(days: 6)),
        22,
        18,
        '01d',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${languageService.getText('previsions')} ${languageService.getText('jours')}',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 10),
        Column(children: days),
      ],
    );
  }

  Widget _buildDayTile(
    LanguageService languageService,
    String dayCode,
    DateTime date,
    int max,
    int min,
    String icon,
  ) {
    final label = languageService.getText(dayCode);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 42,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            WeatherService.getWeatherIcon(icon),
            style: const TextStyle(fontSize: 18),
          ),
          const Spacer(),
          Text(
            '$min°',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '$max°',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgriculturalSection(LanguageService languageService) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${languageService.getText('indicateurs')} ${languageService.getText('agricoles')}',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 10),
        _buildAgricultureCard(
          languageService.getText('irrigation'),
          Icons.water_drop_outlined,
          AppColors.info,
          'Sol à 45% d\'humidité',
          languageService.getText('recommandee'),
        ),
        const SizedBox(height: 10),
        _buildAgricultureCard(
          languageService.getText('recolte'),
          Icons.agriculture_rounded,
          AppColors.success,
          'Conditions optimales pour la récolte du riz.',
          languageService.getText('conditionsOptimales'),
        ),
        const SizedBox(height: 10),
        _buildAgricultureCard(
          languageService.getText('plantation'),
          Icons.local_florist_outlined,
          AppColors.primary,
          'Prévoir plantation de vanille dans 2 jours.',
          languageService.getText('attendre'),
        ),
      ],
    );
  }

  Widget _buildAgricultureCard(
    String title,
    IconData icon,
    Color color,
    String message,
    String tag,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              tag,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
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
                true,
                () {},
              ),
              _buildNavItem(
                Icons.map_outlined,
                languageService.getText('parcelles'),
                false,
                () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const ParcelsScreen()),
                  );
                },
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

  String _capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}
