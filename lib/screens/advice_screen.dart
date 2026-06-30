import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_data.dart';
import '../services/language_service.dart';
import '../services/weather_service.dart';
import '../theme/app_theme.dart';
import 'advice_history_screen.dart';
import 'home_screen.dart';
import 'parcels_screen.dart';
import 'profile_screen.dart';
import 'weather_screen.dart';

class AdviceScreen extends StatefulWidget {
  const AdviceScreen({super.key});

  @override
  State<AdviceScreen> createState() => _AdviceScreenState();
}

class _AdviceScreenState extends State<AdviceScreen> {
  final WeatherService _weatherService = WeatherService();
  List<AgriculturalAdvice> _adviceList = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _selectedFilter = 'all';
  String _selectedLocation = 'Antananarivo';

  @override
  void initState() {
    super.initState();
    _loadAdvice();
  }

  Future<void> _loadAdvice() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final location = prefs.getString('location') ?? 'Antananarivo';
      final currentWeather = await _weatherService.getCurrentWeather(location);
      final forecast = await _weatherService.get7DayForecast(location);

      if (currentWeather != null && forecast != null) {
        final advice = _weatherService.getAgriculturalAdvice(
          currentWeather,
          forecast,
        );
        await _saveAdviceToHistory(advice, location);
        if (!mounted) return;
        setState(() {
          _adviceList = advice;
          _selectedLocation = location;
          _isLoading = false;
        });
      } else {
        if (!mounted) return;
        setState(() {
          _errorMessage = 'Impossible de récupérer les données météo';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Erreur: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _saveAdviceToHistory(
    List<AgriculturalAdvice> advice,
    String location,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList('advice_history') ?? [];
    final now = DateTime.now();

    history.insert(
      0,
      json.encode({
        'date': now.toIso8601String(),
        'location': location,
        'advice': advice
            .map(
              (item) => {
                'title': item.title,
                'message': item.message,
                'type': item.type,
                'icon': item.icon,
              },
            )
            .toList(),
      }),
    );

    if (history.length > 50) {
      history.removeRange(50, history.length);
    }
    await prefs.setStringList('advice_history', history);
  }

  List<_AdviceCardData> get _displayCards {
    final languageService = Provider.of<LanguageService>(
      context,
      listen: false,
    );
    final cards = [
      _AdviceCardData(
        title: languageService.getText('alerteChenillesLegionnaires'),
        message: languageService.getText('protegezRizieres'),
        time: languageService.getText('ilYA2h'),
        type: 'urgent',
        badge: languageService.getText('agirMaintenant'),
        icon: Icons.warning_rounded,
        color: AppColors.error,
      ),
      _AdviceCardData(
        title: languageService.getText('nouveauPrixVanille'),
        message: languageService.getText('prixReferenceCollecte'),
        time: languageService.getText('ceMatin'),
        type: 'info',
        badge: languageService.getText('economie'),
        icon: Icons.payments_rounded,
        color: AppColors.info,
      ),
      _AdviceCardData(
        title: '${languageService.getText('recolteReussie')} - Antananarivo',
        message:
            '${languageService.getText('graceAuxPrevisions')}, 80% ${languageService.getText('partellesRizRecoltees')}',
        time: languageService.getText('hier'),
        type: 'success',
        badge: '',
        icon: Icons.check_circle_rounded,
        color: AppColors.success,
        hasImage: true,
      ),
      _AdviceCardData(
        title: languageService.getText('conseilDuJour'),
        message: languageService.getText('momentIdeal'),
        time: languageService.getText('deuxJours'),
        type: 'info',
        badge: '',
        icon: Icons.lightbulb_rounded,
        color: AppColors.warning,
      ),
    ];

    final dynamicCards = _adviceList.take(2).map((advice) {
      final style = _adviceStyle(advice.type);
      return _AdviceCardData(
        title: advice.title,
        message: advice.message,
        time: _selectedLocation,
        type: advice.type == 'warning' ? 'urgent' : advice.type,
        badge: _typeLabel(advice.type).toUpperCase(),
        icon: style.icon,
        color: style.color,
      );
    }).toList();

    final merged = [...cards, ...dynamicCards];
    if (_selectedFilter == 'all') return merged;
    return merged.where((card) => card.type == _selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final languageService = Provider.of<LanguageService>(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _buildBody(languageService),
      bottomNavigationBar: _buildBottomNavigationBar(languageService),
    );
  }

  Widget _buildBody(LanguageService languageService) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadAdvice,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _buildTopBar(languageService)),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildFilters(languageService),
                const SizedBox(height: 18),
                if (_errorMessage != null) _buildErrorCard(),
                if (_errorMessage == null)
                  ..._displayCards.map(
                    (card) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _buildAdviceCard(card),
                    ),
                  ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(LanguageService languageService) {
    return SafeArea(
      bottom: false,
      child: Container(
        height: 54,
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
                languageService.getText('conseilsAgricoles'),
                style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.notifications_none_rounded),
              color: AppColors.primaryDark,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AdviceHistoryScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters(LanguageService languageService) {
    final filters = [
      ('all', languageService.getText('tous')),
      ('urgent', languageService.getText('urgent')),
      ('info', languageService.getText('info')),
      ('success', languageService.getText('succes')),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final selected = _selectedFilter == filter.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: InkWell(
              onTap: () => setState(() => _selectedFilter = filter.$1),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: selected
                        ? AppColors.primary
                        : const Color(0xFFD6E0D2),
                  ),
                ),
                child: Text(
                  filter.$2,
                  style: TextStyle(
                    color: selected ? Colors.white : AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAdviceCard(_AdviceCardData card) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border(left: BorderSide(color: card.color, width: 4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 16, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 49,
                  height: 49,
                  decoration: BoxDecoration(
                    color: card.color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(card.icon, color: card.color, size: 27),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              card.title,
                              style: const TextStyle(
                                color: Color(0xFF061B24),
                                fontSize: 21,
                                fontWeight: FontWeight.w900,
                                height: 1.12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            card.time,
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              color: Color(0xFF486275),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        card.message,
                        style: const TextStyle(
                          color: Color(0xFF263B45),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          height: 1.5,
                        ),
                      ),
                      if (card.badge.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        _buildActionBadge(card),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (card.hasImage)
            ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(10),
                bottomRight: Radius.circular(10),
              ),
              child: SizedBox(
                height: 140,
                width: double.infinity,
                child: CustomPaint(painter: _RiceTerracePainter()),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActionBadge(_AdviceCardData card) {
    final isTextAction = card.type == 'urgent';
    if (isTextAction) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            card.badge,
            style: TextStyle(
              color: card.color,
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(width: 6),
          Icon(Icons.chevron_right_rounded, color: card.color, size: 18),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: card.color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        card.badge,
        style: TextStyle(
          color: card.color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildErrorCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.error),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _errorMessage!,
              style: const TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigationBar(LanguageService languageService) {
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
                false,
                () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const ParcelsScreen()),
                  );
                },
              ),
              _buildNavItem(
                Icons.lightbulb_rounded,
                languageService.getText('conseils'),
                true,
                () {},
              ),
              _buildNavItem(
                Icons.person_outline_rounded,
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

  _AdviceStyle _adviceStyle(String type) {
    switch (type) {
      case 'danger':
        return const _AdviceStyle(Icons.warning_rounded, AppColors.error);
      case 'warning':
        return const _AdviceStyle(
          Icons.warning_amber_rounded,
          AppColors.warning,
        );
      case 'success':
        return const _AdviceStyle(
          Icons.check_circle_rounded,
          AppColors.success,
        );
      case 'info':
      default:
        return const _AdviceStyle(Icons.info_rounded, AppColors.info);
    }
  }

  String _typeLabel(String type) {
    switch (type) {
      case 'danger':
        return 'Danger';
      case 'warning':
        return 'Urgent';
      case 'success':
        return 'Succès';
      case 'info':
      default:
        return 'Info';
    }
  }
}

class _AdviceCardData {
  final String title;
  final String message;
  final String time;
  final String type;
  final String badge;
  final IconData icon;
  final Color color;
  final bool hasImage;

  const _AdviceCardData({
    required this.title,
    required this.message,
    required this.time,
    required this.type,
    required this.badge,
    required this.icon,
    required this.color,
    this.hasImage = false,
  });
}

class _AdvisoryCardData {
  final String title;
  final String message;
  final String time;
  final String type;
  final String badge;
  final IconData icon;
  final Color color;

  const _AdvisoryCardData({
    required this.title,
    required this.message,
    required this.time,
    required this.type,
    required this.badge,
    required this.icon,
    required this.color,
  });
}

class _AdviceStyle {
  final IconData icon;
  final Color color;

  const _AdviceStyle(this.icon, this.color);
}

class _RiceTerracePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sky = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFBFDDF0), Color(0xFFF5E5AA)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, sky);

    final mountain = Path()
      ..moveTo(0, size.height * 0.42)
      ..quadraticBezierTo(
        size.width * 0.22,
        size.height * 0.15,
        size.width * 0.45,
        size.height * 0.42,
      )
      ..quadraticBezierTo(
        size.width * 0.68,
        size.height * 0.24,
        size.width,
        size.height * 0.40,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(mountain, Paint()..color = const Color(0xFF6F8A4B));

    final sunPaint = Paint()..color = const Color(0xFFFFD66B);
    canvas.drawCircle(
      Offset(size.width * 0.78, size.height * 0.18),
      24,
      sunPaint,
    );

    for (var i = 0; i < 9; i++) {
      final y = size.height * (0.42 + i * 0.065);
      final path = Path()
        ..moveTo(0, y)
        ..cubicTo(
          size.width * 0.28,
          y - 20,
          size.width * 0.58,
          y + 12,
          size.width,
          y - 10,
        )
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      final color = Color.lerp(
        const Color(0xFF9CCC42),
        const Color(0xFF4E8D24),
        i / 9,
      )!;
      canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.86));
      canvas.drawPath(
        Path()
          ..moveTo(0, y)
          ..cubicTo(
            size.width * 0.28,
            y - 20,
            size.width * 0.58,
            y + 12,
            size.width,
            y - 10,
          ),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.32)
          ..strokeWidth = 1.4
          ..style = PaintingStyle.stroke,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
