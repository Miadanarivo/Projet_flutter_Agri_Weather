import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../services/language_service.dart';
import '../services/parcel_service.dart';
import '../services/user_storage_service.dart';
import '../theme/app_theme.dart';
import 'advice_screen.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'parcels_screen.dart';
import 'weather_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _userName = 'Jean Rabe';
  String _userEmail = 'jean.rabe@email.mg';
  Uint8List? _profileImageBytes;
  bool _notificationsEnabled = true;
  String _region = 'Antananarivo';
  String _phoneNumber = '';
  List<String> _cultures = [];
  int _parcelCount = 4;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final parcelService = await ParcelService.getInstance();
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    Map<String, dynamic>? serverData;

    if (token != null) {
      try {
        final profileData = await ApiService.getProfile(token);
        if (!profileData.containsKey('error')) {
          serverData = profileData;
          await prefs.setString('userName', profileData['nom'] ?? '');
          await prefs.setString('userPhone', profileData['phone'] ?? '');
          await prefs.setString('location', profileData['region'] ?? '');
          if (profileData['cultures'] != null) {
            await prefs.setStringList(
              'followedCrops',
              List<String>.from(profileData['cultures']),
            );
          }
          await prefs.setBool(
            'notificationsEnabled',
            profileData['notificationsEnabled'] ?? true,
          );
          if (profileData['profileImage'] != null &&
              profileData['profileImage'].toString().isNotEmpty) {
            await prefs.setString(
              'userProfileImage',
              profileData['profileImage'],
            );
          }
        }
      } catch (e) {
        print('Erreur lors du chargement du profil depuis le serveur: $e');
      }
    }

    final userData = await UserStorageService.getUserData();
    if (!mounted) return;
    setState(() {
      _userName = serverData?['nom'] ?? userData?['userName'] ?? 'Jean Rabe';
      _userEmail =
          serverData?['email'] ??
          userData?['userEmail'] ??
          'jean.rabe@email.mg';

      String? imageString = serverData?['profileImage'];
      if (imageString == null || imageString.isEmpty) {
        imageString = prefs.getString('userProfileImage');
      }

      _profileImageBytes = (imageString != null && imageString.isNotEmpty)
          ? base64Decode(imageString)
          : null;

      _notificationsEnabled =
          serverData?['notificationsEnabled'] ??
          prefs.getBool('notificationsEnabled') ??
          true;
      _region =
          serverData?['region'] ??
          prefs.getString('location') ??
          'Antananarivo';
      _phoneNumber = serverData?['phone'] ?? prefs.getString('userPhone') ?? '';

      if (serverData?['cultures'] != null) {
        _cultures = List<String>.from(serverData!['cultures']);
      } else {
        _cultures = prefs.getStringList('followedCrops') ?? [];
      }

      _parcelCount = parcelService.parcels.isEmpty
          ? 4
          : parcelService.parcels.length;
    });
  }

  Future<void> _saveNotifications(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notificationsEnabled', enabled);
    final token = prefs.getString('token');
    if (token != null) {
      try {
        await ApiService.updateProfile(
          token: token,
          notificationsEnabled: enabled,
        );
      } catch (e) {
        print('Erreur sauvegarde notifications: $e');
      }
    }
    if (!mounted) return;
    setState(() => _notificationsEnabled = enabled);
  }

  Future<void> _saveRegion(String region) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('location', region);
    final token = prefs.getString('token');
    if (token != null) {
      try {
        await ApiService.updateProfile(token: token, region: region);
      } catch (e) {
        print('Erreur sauvegarde region: $e');
      }
    }
    if (!mounted) return;
    setState(() => _region = region);
  }

  Future<void> _saveCultures(List<String> cultures) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('followedCrops', cultures);
    final token = prefs.getString('token');
    if (token != null) {
      try {
        await ApiService.updateProfile(token: token, cultures: cultures);
      } catch (e) {
        print('Erreur sauvegarde cultures: $e');
      }
    }
    if (!mounted) return;
    setState(() => _cultures = cultures);
  }

  Future<void> _logout() async {
    await UserStorageService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final xfile = await picker.pickImage(source: source, imageQuality: 80);
      if (xfile == null) return;
      final bytes = await xfile.readAsBytes();
      final prefs = await SharedPreferences.getInstance();
      final imageBase64 = base64Encode(bytes);
      await prefs.setString('userProfileImage', imageBase64);
      final token = prefs.getString('token');
      if (token != null) {
        try {
          await ApiService.updateProfile(
            token: token,
            profileImage: imageBase64,
          );
        } catch (e) {
          print('Erreur sauvegarde image: $e');
        }
      }
      if (!mounted) return;
      setState(() => _profileImageBytes = bytes);
    } catch (_) {
      if (!mounted) return;
      final languageService = Provider.of<LanguageService>(
        context,
        listen: false,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(languageService.getText('impossibleChargerImage')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageService = Provider.of<LanguageService>(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _loadUserData,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildTopBar(languageService)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildProfileCard(languageService),
                  const SizedBox(height: 26),
                  _buildStatsRow(languageService),
                  const SizedBox(height: 26),
                  _buildSettingsPanel(languageService),
                  const SizedBox(height: 26),
                  _buildLogoutButton(languageService),
                ]),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(languageService),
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
                languageService.getText('monProfil'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.notifications_none_rounded),
              color: AppColors.primary,
              onPressed: _showNotificationsToggle,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard(LanguageService languageService) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 26),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: _showImageSourceSheet,
            child: SizedBox(
              width: 112,
              height: 112,
              child: Stack(
                children: [
                  Center(
                    child: Container(
                      width: 98,
                      height: 98,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primaryLight,
                          width: 5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.16),
                            blurRadius: 18,
                            offset: const Offset(0, 7),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: _profileImageBytes != null
                            ? Image.memory(
                                _profileImageBytes!,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                color: const Color(0xFFD8ECD7),
                                child: const Icon(
                                  Icons.person_rounded,
                                  size: 56,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 4,
                    bottom: 9,
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.edit_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            _userName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF061B24),
              fontSize: 25,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            _userEmail,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF486275),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(LanguageService languageService) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            '$_parcelCount',
            languageService.getText('parcellesCount'),
            AppColors.primary,
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: _buildStatCard(
            '2',
            languageService.getText('alertesCount'),
            AppColors.warning,
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: _buildStatCard(
            '120',
            languageService.getText('joursActifCount'),
            AppColors.primaryDark,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String value, String label, Color color) {
    return Container(
      height: 77,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 21,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF486275),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsPanel(LanguageService languageService) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSettingTile(
            icon: Icons.person_outline_rounded,
            title: languageService.getText('modifierProfil'),
            onTap: _showEditProfile,
          ),
          _buildDivider(),
          _buildSettingTile(
            icon: Icons.lock_outline_rounded,
            title: languageService.getText('changerMotDePasse'),
            onTap: _showSecurity,
          ),
          _buildDivider(),
          _buildSettingTile(
            icon: Icons.notifications_none_rounded,
            title: languageService.getText('notifications'),
            onTap: _showNotificationsToggle,
          ),
          _buildDivider(),
          _buildSettingTile(
            icon: Icons.place_outlined,
            title: languageService.getText('regionActuelle'),
            onTap: _showRegionPicker,
          ),
          _buildDivider(),
          _buildSettingTile(
            icon: Icons.language_rounded,
            title: languageService.getText('langue'),
            onTap: _showLanguagePicker,
          ),
          _buildDivider(),
          _buildSettingTile(
            icon: Icons.help_outline_rounded,
            title: languageService.getText('aide'),
            onTap: _showAbout,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF527184), size: 25),
            const SizedBox(width: 18),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF061B24),
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF527184)),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 1,
      margin: const EdgeInsets.only(left: 60),
      color: const Color(0xFFE8EEE4),
    );
  }

  Widget _buildLogoutButton(LanguageService languageService) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _logout,
        icon: const Icon(Icons.logout_rounded),
        label: Text(languageService.getText('deconnexion')),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFFD3D0),
          foregroundColor: AppColors.error,
          elevation: 0,
          minimumSize: const Size(double.infinity, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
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
                true,
                () {},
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

  void _showImageSourceSheet() {
    final languageService = Provider.of<LanguageService>(
      context,
      listen: false,
    );
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_rounded),
                title: Text(languageService.getText('galerie')),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded),
                title: Text(languageService.getText('camera')),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditProfile() {
    final languageService = Provider.of<LanguageService>(
      context,
      listen: false,
    );
    final nameController = TextEditingController(text: _userName);
    final emailController = TextEditingController(text: _userEmail);
    final phoneController = TextEditingController(text: _phoneNumber);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(languageService.getText('modifierProfil')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: languageService.getText('nomComplet'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailController,
              decoration: InputDecoration(
                labelText: languageService.getText('emailLabel'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneController,
              decoration: InputDecoration(
                labelText: languageService.getText('telephone'),
              ),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(languageService.getText('annuler')),
          ),
          ElevatedButton(
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              final nom = nameController.text.trim();
              final email = emailController.text.trim();
              final phone = phoneController.text.trim();
              await prefs.setString('userName', nom);
              await prefs.setString('userEmail', email);
              await prefs.setString('userPhone', phone);
              await prefs.setBool('profileCompleted', true);

              final token = prefs.getString('token');
              if (token != null) {
                try {
                  await ApiService.updateProfile(
                    token: token,
                    nom: nom,
                    phone: phone,
                  );
                } catch (e) {
                  print('Erreur sauvegarde profil: $e');
                }
              }

              if (!context.mounted) return;
              Navigator.pop(context);
              _loadUserData();
            },
            child: Text(languageService.getText('enregistrer')),
          ),
        ],
      ),
    );
  }

  void _showNotificationsToggle() {
    final languageService = Provider.of<LanguageService>(
      context,
      listen: false,
    );
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(languageService.getText('notifications')),
          content: SwitchListTile(
            value: _notificationsEnabled,
            title: Text(languageService.getText('alertesEtAgricoles')),
            onChanged: (value) async {
              await _saveNotifications(value);
              setDialogState(() {});
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(languageService.getText('ok')),
            ),
          ],
        ),
      ),
    );
  }

  void _showRegionPicker() async {
    final languageService = Provider.of<LanguageService>(
      context,
      listen: false,
    );
    final regions = [
      'Analamanga',
      'Vakinankaratra',
      'Alaotra-Mangoro',
      'Bongolava',
      'Itasy',
      'Boeny',
      'Menabe',
      'Atsinanana',
      'Sava',
      'Diana',
      'Vatovavy',
      'Haute Matsiatra',
      'Atsimo-Andrefana',
    ];

    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(18),
          children: [
            Text(
              languageService.getText('selectionnerRegion'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 10),
            ...regions.map(
              (region) => ListTile(
                leading: Icon(
                  _region == region
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: _region == region
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
                title: Text(region),
                onTap: () => Navigator.pop(context, region),
              ),
            ),
          ],
        ),
      ),
    );

    if (selected != null) await _saveRegion(selected);
  }

  void _showCulturesEditor() async {
    final languageService = Provider.of<LanguageService>(
      context,
      listen: false,
    );
    final all = [
      languageService.getText('riz'),
      languageService.getText('vanille'),
      languageService.getText('cafe'),
      languageService.getText('mais'),
      languageService.getText('legumes'),
      languageService.getText('fruits'),
    ];
    final selected = Set<String>.from(_cultures);
    final result = await showDialog<List<String>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(languageService.getText('culturesSuiviesTitle')),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: all
                  .map(
                    (culture) => CheckboxListTile(
                      value: selected.contains(culture),
                      title: Text(culture),
                      onChanged: (value) {
                        setDialogState(() {
                          if (value == true) {
                            selected.add(culture);
                          } else {
                            selected.remove(culture);
                          }
                        });
                      },
                    ),
                  )
                  .toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(languageService.getText('annuler')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, selected.toList()),
              child: Text(languageService.getText('enregistrer')),
            ),
          ],
        ),
      ),
    );

    if (result != null) await _saveCultures(result);
  }

  void _showSecurity() {
    final languageService = Provider.of<LanguageService>(
      context,
      listen: false,
    );
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(languageService.getText('changerMotDePasse')),
        content: Text(languageService.getText('cettesOption')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(languageService.getText('fermer')),
          ),
        ],
      ),
    );
  }

  void _showLanguagePicker() async {
    final languageService = Provider.of<LanguageService>(
      context,
      listen: false,
    );

    final languages = {'fr': 'Français', 'mg': 'Malagasy', 'en': 'English'};

    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                languageService.getText('langue'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            ...languages.entries.map((entry) {
              final isSelected =
                  languageService.currentLocale.languageCode == entry.key;
              return ListTile(
                leading: Icon(
                  isSelected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
                title: Text(entry.value),
                onTap: () async {
                  await languageService.setLanguage(entry.key);
                  if (context.mounted) {
                    Navigator.pop(context);
                  }
                },
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  void _showAbout() {
    final languageService = Provider.of<LanguageService>(
      context,
      listen: false,
    );
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(languageService.getText('aide')),
        content: Text(
          '${languageService.getText('regionActuelle')}: $_region\n${languageService.getText('culturesSuivies')}: ${_cultures.isEmpty ? languageService.getText('aucune') : _cultures.join(', ')}\n\nAgriWeather v1.0.0',
        ),
        actions: [
          TextButton(
            onPressed: _showRegionPicker,
            child: Text(languageService.getText('regionActuelle')),
          ),
          TextButton(
            onPressed: _showCulturesEditor,
            child: Text(languageService.getText('culturesSuivies')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(languageService.getText('ok')),
          ),
        ],
      ),
    );
  }
}
