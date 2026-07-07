import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../models/admin.dart';
import '../services/admin_service.dart';
import '../services/admin_storage_service.dart';
import '../services/language_service.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

enum _AdminSection { overview, users, regions, alerts, content }

class AdminDashboardScreen extends StatefulWidget {
  final Map<String, dynamic> adminData;
  final String token;

  const AdminDashboardScreen({
    super.key,
    required this.adminData,
    required this.token,
  });

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  _AdminSection _selectedSection = _AdminSection.overview;
  final TextEditingController _alertController = TextEditingController();
  String _selectedRegion = 'Analamanga';
  String _severity = 'INFO';
  bool _showWeatherLayer = true;
  bool _showCropHealthLayer = false;
  bool _showAllRegions = false;
  AdminStats? _stats;
  List<dynamic> _users = [];
  bool _isLoadingUsers = true;
  List<dynamic> _advices = [];
  bool _isLoadingAdvices = true;
  final List<Map<String, String>> _liveRegions = [
    {
      'name': 'Analamanga',
      'status': 'Stable',
      'temp': '24�C',
      'humidity': '68%',
      'description': 'Partly cloudy, no immediate risks.',
    },
    {
      'name': 'Vakinankaratra',
      'status': 'Monitor',
      'temp': '25�C',
      'humidity': '72%',
      'description': 'Cloudy with showers near Antsirabe.',
    },
    {
      'name': 'Itasy',
      'status': 'Warning',
      'temp': '22�C',
      'humidity': '80%',
      'description': 'Heavy rain expected around lakes and lowlands.',
    },
    {
      'name': 'Bongolava',
      'status': 'Stable',
      'temp': '23�C',
      'humidity': '65%',
      'description': 'Mild weather, good conditions for planting.',
    },
    {
      'name': 'Alaotra-Mangoro',
      'status': 'Critical',
      'temp': '28�C',
      'humidity': '92%',
      'description': 'Flood risk on rice plains, monitor river levels.',
    },
    {
      'name': 'Analanjirofo',
      'status': 'Warning',
      'temp': '27�C',
      'humidity': '89%',
      'description': 'Storms possible on coastal areas.',
    },
    {
      'name': 'Atsinanana',
      'status': 'Critical',
      'temp': '29�C',
      'humidity': '95%',
      'description': 'Tropical depression approaching. High flood risk.',
    },
    {
      'name': 'Sava',
      'status': 'Monitor',
      'temp': '31�C',
      'humidity': '12mm',
      'description': 'Heatwave expected next 48 hours. Irrigation advice sent.',
    },
    {
      'name': 'Diana',
      'status': 'Stable',
      'temp': '26�C',
      'humidity': '70%',
      'description': 'Clear skies with warm coastal conditions.',
    },
    {
      'name': 'Sofia',
      'status': 'Stable',
      'temp': '22�C',
      'humidity': '73%',
      'description': 'Calm conditions across north-west plains.',
    },
    {
      'name': 'Melaky',
      'status': 'Warning',
      'temp': '30�C',
      'humidity': '55%',
      'description': 'Dry winds raising fire risk in western areas.',
    },
    {
      'name': 'Menabe',
      'status': 'Stable',
      'temp': '28�C',
      'humidity': '66%',
      'description': 'Good conditions for the next harvest.',
    },
    {
      'name': 'Betsiboka',
      'status': 'Monitor',
      'temp': '24�C',
      'humidity': '75%',
      'description': 'Light rain and possible flooding near rivers.',
    },
    {
      'name': 'Amoron\'i Mania',
      'status': 'Stable',
      'temp': '23�C',
      'humidity': '68%',
      'description': 'Moderate temperature, good planting window.',
    },
    {
      'name': 'Haute Matsiatra',
      'status': 'Warning',
      'temp': '21�C',
      'humidity': '70%',
      'description': 'Cooler nights and scattered rain showers.',
    },
    {
      'name': 'Ihorombe',
      'status': 'Critical',
      'temp': '32�C',
      'humidity': '40%',
      'description': 'Extended dryness, monitor pasture conditions.',
    },
    {
      'name': 'Atsimo-Andrefana',
      'status': 'Warning',
      'temp': '33�C',
      'humidity': '38%',
      'description': 'Hot and dry, risk of drought stress.',
    },
    {
      'name': 'Androy',
      'status': 'Critical',
      'temp': '34�C',
      'humidity': '30%',
      'description': 'Extreme heat and water shortage alerts active.',
    },
    {
      'name': 'Anosy',
      'status': 'Warning',
      'temp': '29�C',
      'humidity': '60%',
      'description': 'Severe weather risk near the coast.',
    },
    {
      'name': 'Atsimo-Atsinanana',
      'status': 'Stable',
      'temp': '27�C',
      'humidity': '78%',
      'description': 'Humid but manageable conditions for crops.',
    },
    {
      'name': 'Vatovavy-Fitovinany',
      'status': 'Monitor',
      'temp': '26�C',
      'humidity': '82%',
      'description': 'Possible river swelling after heavy rain.',
    },
    {
      'name': 'Atsinanana',
      'status': 'Critical',
      'temp': '29�C',
      'humidity': '95%',
      'description': 'Tropical depression approaching. High flood risk.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadAdminStats();
    _loadUsers();
    _loadAdvices();
  }

  Future<void> _loadUsers() async {
    final users = await AdminService.getAllUsers(widget.token);
    if (mounted) {
      setState(() {
        _users = users;
        _isLoadingUsers = false;
      });
    }
  }

  Future<void> _loadAdvices() async {
    final advices = await AdminService.getAdvices();
    if (mounted) {
      setState(() {
        _advices = advices;
        _isLoadingAdvices = false;
      });
    }
  }

  @override
  void dispose() {
    _alertController.dispose();
    super.dispose();
  }

  Future<void> _loadAdminStats() async {
    final stats = await AdminService.getStats(widget.token);
    if (mounted) {
      setState(() {
        _stats = stats;
      });
    }
  }

  void _dispatchAlert() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Alerte envoy�e pour $_selectedRegion ($_severity)'),
        backgroundColor: AppColors.primary,
      ),
    );
    _alertController.clear();
  }

  void _logout() async {
    await AdminStorageService.logout();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  Map<String, String> get _selectedRegionData {
    return _liveRegions.firstWhere(
      (region) => region['name'] == _selectedRegion,
      orElse: () => _liveRegions.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    final languageService = Provider.of<LanguageService>(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text(
          _selectedSection == _AdminSection.overview
              ? languageService.getText('regionalCommandCenter')
              : _selectedSection == _AdminSection.users
              ? languageService.getText('users')
              : _selectedSection == _AdminSection.regions
              ? languageService.getText('regionsMenu')
              : _selectedSection == _AdminSection.alerts
              ? languageService.getText('alertsMenu')
              : languageService.getText('contentMenu'),
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(
              child: Text(
                widget.adminData['nom'] ?? 'Admin',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
            color: AppColors.primary,
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 1080;
          return Padding(
            padding: const EdgeInsets.all(20),
            child: isWide
                ? _buildWideLayout(languageService)
                : _buildNarrowLayout(languageService),
          );
        },
      ),
    );
  }

  Widget _buildWideLayout(LanguageService languageService) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 260, child: _buildSidebar(languageService)),
        const SizedBox(width: 20),
        Expanded(child: SingleChildScrollView(child: _buildMainPanel())),
        const SizedBox(width: 20),
        SizedBox(
          width: 320,
          child: SingleChildScrollView(child: _buildRightColumn()),
        ),
      ],
    );
  }

  Widget _buildNarrowLayout(LanguageService languageService) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSidebar(languageService),
          const SizedBox(height: 18),
          _buildMainPanel(),
          const SizedBox(height: 18),
          _buildRightColumn(),
        ],
      ),
    );
  }

  Widget _buildSidebar(LanguageService languageService) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${languageService.getText('appTitle')} Admin',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 22),
        _sideItem(
          Icons.dashboard,
          languageService.getText('overview'),
          section: _AdminSection.overview,
        ),
        _sideItem(
          Icons.people,
          languageService.getText('users'),
          section: _AdminSection.users,
        ),
        _sideItem(
          Icons.map,
          languageService.getText('regionsMenu'),
          section: _AdminSection.regions,
        ),
        _sideItem(
          Icons.warning,
          languageService.getText('alertsMenu'),
          section: _AdminSection.alerts,
        ),
        _sideItem(
          Icons.article,
          languageService.getText('contentMenu'),
          section: _AdminSection.content,
        ),
        const SizedBox(height: 26),
        const Divider(color: AppColors.border),
        const SizedBox(height: 16),
        Text(
          languageService.getText('systemLive'),
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.parcelles.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            languageService.getText('online'),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.parcelles,
            ),
          ),
        ),
      ],
    );
  }

  Widget _sideItem(
    IconData icon,
    String label, {
    required _AdminSection section,
  }) {
    final active = _selectedSection == section;
    return InkWell(
      onTap: () => setState(() => _selectedSection = section),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: active
              ? AppColors.parcelles.withOpacity(0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: active ? AppColors.parcelles : AppColors.surface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 20,
                color: active ? Colors.white : AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                color: active ? AppColors.parcelles : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainPanel() {
    final languageService = Provider.of<LanguageService>(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(languageService),
        const SizedBox(height: 16),
        if (_selectedSection == _AdminSection.overview) ...[
          _buildOverviewPanel(languageService),
        ] else if (_selectedSection == _AdminSection.users) ...[
          _buildUsersPanel(languageService),
        ] else if (_selectedSection == _AdminSection.regions) ...[
          _buildRegionsPanel(languageService),
        ] else if (_selectedSection == _AdminSection.alerts) ...[
          _buildAlertsPanel(languageService),
        ] else ...[
          _buildContentPanel(languageService),
        ],
      ],
    );
  }

  Widget _buildSectionHeader(LanguageService languageService) {
    final label = _selectedSection == _AdminSection.overview
        ? languageService.getText('overviewDescription')
        : _selectedSection == _AdminSection.users
        ? languageService.getText('manageUsersDescription')
        : _selectedSection == _AdminSection.regions
        ? languageService.getText('regionsDescription')
        : _selectedSection == _AdminSection.alerts
        ? languageService.getText('alertsDescription')
        : languageService.getText('contentDescription');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _selectedSection == _AdminSection.overview
              ? languageService.getText('regionalCommandCenter')
              : _selectedSection == _AdminSection.users
              ? languageService.getText('users')
              : _selectedSection == _AdminSection.regions
              ? languageService.getText('regionsMenu')
              : _selectedSection == _AdminSection.alerts
              ? languageService.getText('alertsMenu')
              : languageService.getText('contentMenu'),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildOverviewPanel(LanguageService languageService) {
    final activeAlerts = _stats?.activeAlerts.toString() ?? '3';
    final regionCount = _liveRegions.length.toString();
    final pendingDispatches = _stats?.pendingRequests.toString() ?? '4';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildMapCard(languageService),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _summaryCard(
                languageService.getText('activeAlerts'),
                activeAlerts,
                color: AppColors.alertes,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _summaryCard(
                languageService.getText('regions'),
                regionCount,
                color: AppColors.parcelles,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _summaryCard(
                languageService.getText('pendingDispatches'),
                pendingDispatches,
                color: AppColors.info,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _buildBroadcastCard(languageService),
      ],
    );
  }

  Widget _buildUsersPanel(LanguageService languageService) {
    final totalUsers = _users.length;
    final admins = _users
        .where(
          (u) =>
              u['role'] == 'admin' ||
              u['role'] == 'super_admin' ||
              u['role'] == 'moderator',
        )
        .length;
    final pending = _users
        .where(
          (u) =>
              u['email_verifie'] == 0 ||
              u['email_verifie'] == false ||
              u['email_verifie'] == null,
        )
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatsGrid(
          title: languageService.getText('userMetrics'),
          stats: {
            languageService.getText('totalUsers'): totalUsers.toString(),
            languageService.getText('admins'): admins.toString(),
            languageService.getText('pendingRequests'): pending.toString(),
          },
        ),
        const SizedBox(height: 18),
        _buildUserList(languageService),
      ],
    );
  }

  Widget _buildRegionsPanel(LanguageService languageService) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildMapCard(languageService),
        const SizedBox(height: 18),
        _buildRegionList(languageService),
      ],
    );
  }

  Widget _buildAlertsPanel(LanguageService languageService) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatsGrid(
          title: languageService.getText('alertOverview'),
          stats: {
            languageService.getText('critical'): '4',
            languageService.getText('warnings'): '7',
            languageService.getText('stableRegions'): '15',
          },
        ),
        const SizedBox(height: 18),
        _buildBroadcastCard(languageService),
        const SizedBox(height: 18),
        _buildAlertsList(languageService),
      ],
    );
  }

  Widget _buildContentPanel(LanguageService languageService) {
    if (_isLoadingAdvices) {
      return const Center(child: CircularProgressIndicator());
    }

    final articles = _advices
        .where(
          (a) =>
              a['type']?.toString().toLowerCase() != 'alerte' &&
              a['type']?.toString().toLowerCase() != 'urgent',
        )
        .length;
    final urgentAlerts = _advices
        .where(
          (a) =>
              a['type']?.toString().toLowerCase() == 'alerte' ||
              a['type']?.toString().toLowerCase() == 'urgent',
        )
        .length;
    final drafts = 0; // Assuming no draft status in current model

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatsGrid(
          title: languageService.getText('contentSummary'),
          stats: {
            languageService.getText('articles'): articles.toString(),
            languageService.getText('urgentAlerts'): urgentAlerts.toString(),
            languageService.getText('drafts'): drafts.toString(),
          },
        ),
        const SizedBox(height: 18),
        _buildContentCards(languageService),
      ],
    );
  }

  Widget _buildMapCard(LanguageService languageService) {
    return Container(
      height: 320,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border.withOpacity(0.4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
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
              center: LatLng(-18.766947, 46.869107),
              zoom: 6,
              interactiveFlags: InteractiveFlag.all,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.agriweather',
              ),
            ],
          ),
          Positioned(
            top: 14,
            left: 14,
            child: Container(
              width: 170,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border.withOpacity(0.8)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    languageService.getText('mapOverlay'),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildOverlayOption(
                    languageService.getText('weatherPatterns'),
                    _showWeatherLayer,
                    (value) {
                      setState(() => _showWeatherLayer = value);
                    },
                  ),
                  _buildOverlayOption(
                    languageService.getText('cropHealth'),
                    _showCropHealthLayer,
                    (value) {
                      setState(() => _showCropHealthLayer = value);
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid({
    required String title,
    required Map<String, String> stats,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Row(
          children: stats.entries.map((entry) {
            return Expanded(
              child: Container(
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.all(16),
                decoration: AppTheme.cardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.key,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      entry.value,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildUserList(LanguageService languageService) {
    if (_isLoadingUsers) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: AppTheme.cardDecoration(),
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            languageService.getText('userAccounts'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          if (_users.isEmpty)
            const Text('Aucun utilisateur trouv�.')
          else
            ..._users.map((user) {
              final nom = user['nom']?.toString() ?? 'Inconnu';
              final role = 'User'; // Assuming default role or fetch from data
              final emailVerifie =
                  user['email_verifie'] == 1 || user['email_verifie'] == true;
              final status = emailVerifie ? 'Active' : 'Pending';

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nom,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          user['email']?.toString() ?? '',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: status == 'Active'
                            ? AppColors.success.withOpacity(0.12)
                            : AppColors.warning.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          color: status == 'Active'
                              ? AppColors.success
                              : AppColors.warning,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
        ],
      ),
    );
  }

  Widget _buildRegionList(LanguageService languageService) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            languageService.getText('monitoredRegions'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          ..._liveRegions.map((region) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _regionTile(
                region['name']!,
                region['status']!,
                region['temp']!,
                region['humidity']!,
                region['description']!,
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildAlertsList(LanguageService languageService) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            languageService.getText('latestAlerts'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          ..._liveRegions.take(3).map((region) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _regionTile(
                region['name']!,
                region['status']!,
                region['temp']!,
                region['humidity']!,
                region['description']!,
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildContentCards(LanguageService languageService) {
    if (_advices.isEmpty) {
      return const Center(child: Text('Aucun contenu disponible.'));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: _advices.map((advice) {
        final title = advice['title']?.toString() ?? 'Sans titre';
        final message = advice['message']?.toString() ?? '';
        final type = advice['type']?.toString() ?? 'Info';
        final date = advice['createdAt'] != null
            ? advice['createdAt'].toString().split('T').first
            : '';

        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(16),
          decoration: AppTheme.cardDecoration(),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: AppColors.parcelles.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.article_outlined,
                  color: AppColors.parcelles,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      message,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color:
                          type.toLowerCase() == 'alerte' ||
                              type.toLowerCase() == 'urgent'
                          ? AppColors.alertes.withOpacity(0.12)
                          : AppColors.primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      type,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color:
                            type.toLowerCase() == 'alerte' ||
                                type.toLowerCase() == 'urgent'
                            ? AppColors.alertes
                            : AppColors.primary,
                      ),
                    ),
                  ),
                  if (date.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      date,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildOverlayOption(
    String label,
    bool enabled,
    ValueChanged<bool> onChanged,
  ) {
    return Row(
      children: [
        Checkbox(
          value: enabled,
          onChanged: (value) => onChanged(value ?? false),
        ),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
      ],
    );
  }

  Widget _summaryCard(String title, String value, {Color? color}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration(),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: color ?? AppColors.info,
            child: Icon(Icons.info_outline, color: Colors.white),
          ),
          const SizedBox(width: 14),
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
              const SizedBox(height: 8),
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

  Widget _buildBroadcastCard(LanguageService languageService) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            languageService.getText('dispatchAlert'),
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _selectedRegion,
            decoration: InputDecoration(
              labelText: languageService.getText('targetRegion'),
            ),
            items: _liveRegions
                .map(
                  (region) => DropdownMenuItem(
                    value: region['name'],
                    child: Text(region['name']!),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => _selectedRegion = value);
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildSeverityButton(
                languageService.getText('info'),
                AppColors.info,
              ),
              const SizedBox(width: 10),
              _buildSeverityButton(
                languageService.getText('warnings'),
                AppColors.warning,
              ),
              const SizedBox(width: 10),
              _buildSeverityButton(
                languageService.getText('critical'),
                AppColors.alertes,
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _alertController,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: languageService.getText('alertMessage'),
              hintText: languageService.getText('alertMessageHint'),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 170,
            child: ElevatedButton(
              onPressed: _dispatchAlert,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: Text(languageService.getText('dispatchAlert')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeverityButton(String label, Color color) {
    final isSelected = _severity == label;
    return Expanded(
      child: ElevatedButton(
        onPressed: () => setState(() => _severity = label),
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected ? color : AppColors.surface,
          foregroundColor: isSelected ? Colors.white : AppColors.textPrimary,
          side: BorderSide(color: color.withOpacity(0.6)),
          elevation: 0,
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _buildRightColumn() {
    final languageService = Provider.of<LanguageService>(context);
    final selected = _selectedRegionData;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: AppTheme.cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                languageService.getText('selectedRegion'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              _regionTile(
                selected['name']!,
                selected['status']!,
                selected['temp']!,
                selected['humidity']!,
                selected['description']!,
                selected: true,
                onTap: () {},
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: AppTheme.cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    languageService.getText('allRegions'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        setState(() => _showAllRegions = !_showAllRegions),
                    child: Text(
                      _showAllRegions
                          ? languageService.getText('hideList')
                          : languageService.getText('showAll'),
                    ),
                  ),
                ],
              ),
              if (_showAllRegions)
                ..._liveRegions.map((region) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _regionTile(
                      region['name']!,
                      region['status']!,
                      region['temp']!,
                      region['humidity']!,
                      region['description']!,
                      selected: region['name'] == _selectedRegion,
                      onTap: () =>
                          setState(() => _selectedRegion = region['name']!),
                    ),
                  );
                }).toList(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _regionTile(
    String name,
    String status,
    String temp,
    String humidity,
    String description, {
    bool selected = false,
    VoidCallback? onTap,
  }) {
    final statusColor = status.toLowerCase() == 'critical'
        ? AppColors.alertes
        : status.toLowerCase() == 'warning'
        ? AppColors.warning
        : AppColors.parcelles;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: selected
              ? AppColors.parcelles.withOpacity(0.08)
              : AppColors.surface,
          border: Border.all(
            color: selected
                ? AppColors.parcelles
                : AppColors.border.withOpacity(0.8),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  temp,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  humidity,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              description,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
