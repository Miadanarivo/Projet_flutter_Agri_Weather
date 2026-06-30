import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../theme/app_theme.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Admin Console'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 900;
          return Padding(
            padding: const EdgeInsets.all(20),
            child: isWide
                ? Row(
                    children: [
                      SizedBox(width: 260, child: _buildSidebar(context)),
                      const SizedBox(width: 20),
                      Expanded(child: _buildMainPanel()),
                      const SizedBox(width: 20),
                      SizedBox(width: 300, child: _buildRightColumn()),
                    ],
                  )
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildMainPanel(),
                        const SizedBox(height: 18),
                        _buildRightColumn(),
                      ],
                    ),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildSidebar(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'AgriWeather',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        const SizedBox(height: 18),
        _sideItem(Icons.dashboard, 'Overview'),
        _sideItem(Icons.people, 'Users'),
        _sideItem(Icons.map, 'Regions', active: true),
        _sideItem(Icons.warning, 'Alerts'),
        _sideItem(Icons.article, 'Content Management'),
        const Spacer(),
        const Text('v4.2.0', style: TextStyle(color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _sideItem(IconData icon, String label, {bool active = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: active
                  ? AppColors.parcelles.withValues(alpha: 0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: active ? AppColors.parcelles : AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              color: active ? AppColors.parcelles : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: AppTheme.cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Regional Command Center',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 360,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: FlutterMap(
                    options: MapOptions(
                      center: LatLng(-18.766947, 46.869107),
                      zoom: 7,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.agriweather',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _summaryCard(
                'Active Alerts',
                '3',
                color: AppColors.alertes,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _summaryCard('Regions', '22', color: AppColors.parcelles),
            ),
          ],
        ),
      ],
    );
  }

  Widget _summaryCard(String title, String value, {Color? color}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.cardDecoration(),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color ?? AppColors.info,
            child: Icon(Icons.info_outline, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRightColumn() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: AppTheme.cardDecoration(),
          child: Column(
            children: [
              const Text(
                'Live Regions',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              _regionTile('Analamanga', 'Stable', '24°C', '68%'),
              const SizedBox(height: 8),
              _regionTile('Atsinanana', 'Critical', '29°C', '—'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _regionTile(String name, String status, String temp, String humidity) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: AppColors.surface,
        border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(
                '$temp • $humidity',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: status.toLowerCase() == 'critical'
                  ? AppColors.alertes.withValues(alpha: 0.1)
                  : AppColors.parcelles.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              status,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
