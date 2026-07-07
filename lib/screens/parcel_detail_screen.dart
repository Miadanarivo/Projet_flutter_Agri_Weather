import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/parcel.dart';
import '../models/weather_data.dart';
import '../theme/app_theme.dart';
import '../services/language_service.dart';
import '../services/parcel_service.dart';
import '../services/weather_service.dart';
import 'add_parcel_screen.dart';

class ParcelDetailScreen extends StatefulWidget {
  final Parcel parcel;

  const ParcelDetailScreen({super.key, required this.parcel});

  @override
  State<ParcelDetailScreen> createState() => _ParcelDetailScreenState();
}

class _ParcelDetailScreenState extends State<ParcelDetailScreen> {
  bool _isLoading = true;
  dynamic _weatherData;

  @override
  void initState() {
    super.initState();
    _loadWeatherData();
  }

  Future<void> _loadWeatherData() async {
    setState(() => _isLoading = true);
    try {
      final weatherService = WeatherService();

      if (widget.parcel.latitude != null && widget.parcel.longitude != null) {
        final weather = await weatherService.getCurrentWeather(
          widget.parcel.location,
        );
        setState(() {
          _weatherData = weather;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteParcel() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer'),
        content: Text(
          'Voulez-vous vraiment supprimer la parcelle "${widget.parcel.name}" ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final service = await ParcelService.getInstance();
        await service.deleteParcel(widget.parcel.id!);

        if (mounted) {
          Navigator.pop(context, true); // Return to list with refresh
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur lors de la suppression: $e'),
              backgroundColor: AppColors.alertes,
            ),
          );
        }
      }
    }
  }

  Future<void> _editParcel() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddParcelScreen(parcel: widget.parcel)),
    );
    if (result == true && mounted) {
      Navigator.pop(context, true); // Return to list with refresh
    }
  }

  int? _getDaysUntilHarvest() {
    if (widget.parcel.expectedHarvestDate == null) return null;
    final now = DateTime.now();
    final harvest = widget.parcel.expectedHarvestDate!;
    return harvest.difference(now).inDays;
  }

  Color _getStatusColor() {
    switch (widget.parcel.status.toLowerCase()) {
      case 'fallow':
        return Colors.orange;
      case 'harvested':
        return AppColors.primaryDark;
      default:
        return AppColors.parcelles;
    }
  }

  String _getStatusLabel() {
    switch (widget.parcel.status.toLowerCase()) {
      case 'fallow':
        return 'EN REPOS';
      case 'harvested':
        return 'RÉCOLTÉ';
      default:
        return 'ACTIF';
    }
  }

  @override
  Widget build(BuildContext context) {
    final daysUntilHarvest = _getDaysUntilHarvest();
    final statusColor = _getStatusColor();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.parcel.name,
          style: const TextStyle(
            color: Color(0xFF2E7D32),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded, color: Colors.black87),
            onPressed: _editParcel,
            tooltip: 'Modifier',
          ),
          IconButton(
            icon: const Icon(Icons.delete_rounded, color: Colors.red),
            onPressed: _deleteParcel,
            tooltip: 'Supprimer',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.parcelles),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: statusColor, width: 1.5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.circle, size: 8, color: statusColor),
                        const SizedBox(width: 8),
                        Text(
                          _getStatusLabel(),
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Weather Section
                  _buildSectionTitle('Météo actuelle', Icons.wb_sunny_rounded),
                  const SizedBox(height: 12),
                  if (_weatherData != null)
                    _buildWeatherCard()
                  else
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.grey[600]),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              widget.parcel.latitude != null &&
                                      widget.parcel.longitude != null
                                  ? 'Données météo indisponibles'
                                  : 'Ajoutez une localisation GPS pour voir la météo',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),

                  // Harvest Countdown
                  if (daysUntilHarvest != null) ...[
                    _buildSectionTitle(
                      'Jours avant récolte',
                      Icons.calendar_today_rounded,
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.parcelles, AppColors.primaryDark],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.parcelles.withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$daysUntilHarvest',
                                  style: const TextStyle(
                                    fontSize: 48,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  daysUntilHarvest == 1 ? 'jour' : 'jours',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.agriculture_rounded,
                            size: 80,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Specific Advice
                  _buildSectionTitle(
                    'Conseils spécifiques',
                    Icons.lightbulb_outline_rounded,
                  ),
                  const SizedBox(height: 12),
                  _buildAdviceCard(),
                  const SizedBox(height: 24),

                  // Parcel Information
                  _buildSectionTitle(
                    'Informations',
                    Icons.info_outline_rounded,
                  ),
                  const SizedBox(height: 12),
                  _buildInfoCard(),
                  const SizedBox(height: 24),

                  // History / Notes
                  if (widget.parcel.notes != null &&
                      widget.parcel.notes!.isNotEmpty) ...[
                    _buildSectionTitle('Notes', Icons.notes_rounded),
                    const SizedBox(height: 12),
                    _buildNotesCard(),
                    const SizedBox(height: 24),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.parcelles),
        const SizedBox(width: 8),
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }

  Widget _buildWeatherCard() {
    final temp = _weatherData is WeatherData
        ? '${(_weatherData as WeatherData).temperature.toStringAsFixed(0)}°C'
        : '--';
    final humidity = _weatherData is WeatherData
        ? '${(_weatherData as WeatherData).humidity}%'
        : '--';
    final wind = _weatherData is WeatherData
        ? '${((_weatherData as WeatherData).windSpeed * 3.6).toStringAsFixed(0)} km/h'
        : '--';
    final description = _weatherData is WeatherData
        ? (_weatherData as WeatherData).description
        : '';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.lightBlue[100]!, Colors.lightBlue[50]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      description.isNotEmpty
                          ? description.toUpperCase()
                          : 'MÉTÉO',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$temp°C',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        color: Colors.blue[700],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.wb_sunny_rounded, size: 60, color: Colors.orange[300]),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildWeatherInfo(
                Icons.water_drop_rounded,
                'Humidité',
                '$humidity%',
              ),
              _buildWeatherInfo(Icons.air_rounded, 'Vent', '$wind km/h'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherInfo(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.blue[600]),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.blue[600],
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.blue[800],
          ),
        ),
      ],
    );
  }

  Widget _buildAdviceCard() {
    final advice = _getSpecificAdvice();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.parcelles.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.lightbulb_outline_rounded,
              color: AppColors.parcelles,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              advice,
              style: const TextStyle(fontSize: 14, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  String _getSpecificAdvice() {
    final crop = widget.parcel.cropType.toLowerCase();
    final status = widget.parcel.status.toLowerCase();

    if (status == 'fallow') {
      return 'Cette parcelle est en repos. Prévoyez un engrais vert pour la régénération du sol avant la prochaine saison de plantation.';
    }

    if (status == 'harvested') {
      return 'Préparez le terrain pour la prochaine saison. Nettoyez et labourez la parcelle.';
    }

    // Active parcel advice based on crop
    if (crop.contains('riz')) {
      return 'Maintenez une hauteur d\'eau de 5-10 cm. Vérifiez régulièrement les niveaux d\'eau et surveillez les maladies fongiques.';
    } else if (crop.contains('maïs') || crop.contains('mais')) {
      return 'Assurez un bon drainage. Surveillez les attaques de foreurs de tige, surtout en période de floraison.';
    } else if (crop.contains('café') || crop.contains('cafe')) {
      return 'Maintenez l\'ombre sur les plants. Réduisez l\'irrigation pendant la période de floraison.';
    } else if (crop.contains('vanille')) {
      return 'Installez des tuteurs pour la vanille. Maintenez une humidité élevée et évitez l\'excès d\'eau.';
    } else if (crop.contains('tomate')) {
      return 'Surveillez les mildiou et autres maladies fongiques. Taillez les plants pour une meilleure aération.';
    } else if (crop.contains('manioc')) {
      return 'Buttez les plants après 2-3 mois. Surveillez les attaques de cochenilles.';
    }

    return 'Surveillez régulièrement l\'état de la culture. Adaptez l\'irrigation selon les conditions météorologiques.';
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildInfoRow(
            Icons.agriculture_rounded,
            'Culture',
            widget.parcel.cropType,
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            Icons.square_foot_rounded,
            'Superficie',
            '${widget.parcel.area.toStringAsFixed(1)} hectares',
          ),
          const SizedBox(height: 12),
          if (widget.parcel.plantingDate != null)
            _buildInfoRow(
              Icons.calendar_today_rounded,
              'Date de plantation',
              DateFormat('dd/MM/yyyy').format(widget.parcel.plantingDate!),
            ),
          const SizedBox(height: 12),
          if (widget.parcel.expectedHarvestDate != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: _buildInfoRow(
                Icons.calendar_today_rounded,
                'Date de récolte prévue',
                DateFormat(
                  'dd/MM/yyyy',
                ).format(widget.parcel.expectedHarvestDate!),
              ),
            ),
          const SizedBox(height: 12),
          if (widget.parcel.soilType != null)
            _buildInfoRow(
              Icons.landscape_rounded,
              'Type de sol',
              widget.parcel.soilType!,
            ),
          const SizedBox(height: 12),
          _buildInfoRow(
            Icons.location_on_rounded,
            'Localisation',
            widget.parcel.location,
          ),
        ],
      ),
    );
  }

  Widget _buildNotesCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        widget.parcel.notes!,
        style: const TextStyle(fontSize: 14, height: 1.6),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.parcelles),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
