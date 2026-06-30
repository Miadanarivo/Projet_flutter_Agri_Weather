import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../models/parcel.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../services/parcel_service.dart';
import '../services/language_service.dart';
import 'map_screen.dart';

class AddParcelScreen extends StatefulWidget {
  final Parcel? parcel;

  const AddParcelScreen({super.key, this.parcel});

  @override
  State<AddParcelScreen> createState() => _AddParcelScreenState();
}

class _AddParcelScreenState extends State<AddParcelScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _areaController = TextEditingController();
  final _cropTypeController = TextEditingController();
  final _locationController = TextEditingController();
  final _soilTypeController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _plantingDate;
  DateTime? _expectedHarvestDate;
  String _selectedStatus = 'active';
  double? _latitude;
  double? _longitude;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.parcel != null) {
      _initializeForEdit();
    }
  }

  void _initializeForEdit() {
    final parcel = widget.parcel!;
    _nameController.text = parcel.name;
    _areaController.text = parcel.area.toString();
    _cropTypeController.text = parcel.cropType;
    _locationController.text = parcel.location;
    _soilTypeController.text = parcel.soilType ?? '';
    _notesController.text = parcel.notes ?? '';
    _plantingDate = parcel.plantingDate;
    _expectedHarvestDate = parcel.expectedHarvestDate;
    _selectedStatus = parcel.status;
    _latitude = parcel.latitude;
    _longitude = parcel.longitude;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _areaController.dispose();
    _cropTypeController.dispose();
    _locationController.dispose();
    _soilTypeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isPlantingDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isPlantingDate) {
          _plantingDate = picked;
        } else {
          _expectedHarvestDate = picked;
        }
      });
    }
  }

  Future<void> _saveParcel() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    await Future.delayed(const Duration(milliseconds: 500));

    final parcel = Parcel(
      id: widget.parcel?.id,
      name: _nameController.text.trim(),
      area: double.parse(_areaController.text.trim()),
      cropType: _cropTypeController.text.trim(),
      location: _locationController.text.trim(),
      soilType: _soilTypeController.text.trim().isEmpty
          ? null
          : _soilTypeController.text.trim(),
      plantingDate: _plantingDate,
      expectedHarvestDate: _expectedHarvestDate,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      status: _selectedStatus,
      latitude: _latitude,
      longitude: _longitude,
    );

    try {
      final parcelService = await ParcelService.getInstance();

      if (widget.parcel != null) {
        // Mode modification
        await parcelService.updateParcel(parcel);
      } else {
        // Mode ajout
        await parcelService.addParcel(parcel);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.parcel != null
                  ? 'Parcelle "${parcel.name}" modifiée avec succès'
                  : 'Parcelle "${parcel.name}" ajoutée avec succès',
            ),
            backgroundColor: AppColors.parcelles,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: AppColors.alertes,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _openMapSelector() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MapScreen(
          parcels: widget.parcel != null ? [widget.parcel!] : [],
          selectable: true,
        ),
      ),
    );

    if (result is LatLng && mounted) {
      setState(() {
        _latitude = result.latitude;
        _longitude = result.longitude;
        _locationController.text =
            '${result.latitude.toStringAsFixed(6)}, ${result.longitude.toStringAsFixed(6)}';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Position GPS enregistrée'),
          backgroundColor: AppColors.parcelles,
        ),
      );
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      setState(() => _loading = true);

      // Note: Dans une vraie application, vous devriez demander les permissions
      // et utiliser geolocator pour obtenir la position actuelle
      // Pour cet exemple, nous utilisons des coordonnées par défaut

      setState(() {
        _latitude = 46.603354;
        _longitude = 1.888334;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Position GPS actuelle récupérée'),
            backgroundColor: AppColors.parcelles,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Impossible de récupérer la position GPS'),
            backgroundColor: AppColors.alertes,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageService = Provider.of<LanguageService>(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          widget.parcel != null
              ? languageService.getText('modifierProfil')
              : languageService.getText('nouvelleParcelle'),
        ),
        actions: [
          TextButton(
            onPressed: _loading ? null : _saveParcel,
            child: _loading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    languageService.getText('enregistrer'),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
          ),
          const SizedBox(width: AppSpacing.xs),
          IconButton(
            onPressed: () => _showLanguageDialog(context),
            icon: const Icon(Icons.language_rounded),
            tooltip: 'Changer de langue',
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          children: [
            _buildSectionTitle('Informations générales'),
            const SizedBox(height: AppSpacing.md),
            _buildCard(
              child: Column(
                children: [
                  AppTextField(
                    controller: _nameController,
                    label: 'Nom de la parcelle',
                    hint: 'Ex: Parcelle Nord',
                    icon: Icons.label_rounded,
                    validator: Validators.validateParcelName,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _areaController,
                          label: 'Superficie (ha)',
                          hint: 'Ex: 12.5',
                          icon: Icons.square_foot_rounded,
                          keyboardType: TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: Validators.validateArea,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: AppTextField(
                          controller: _cropTypeController,
                          label: 'Type de culture',
                          hint: 'Ex: Blé',
                          icon: Icons.agriculture_rounded,
                          validator: Validators.validateCropType,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: _locationController,
                    label: 'Localisation',
                    hint: 'Ex: Section A - Nord',
                    icon: Icons.location_on_rounded,
                    validator: Validators.validateLocation,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.inputRadius,
                            ),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.gps_fixed_rounded,
                                size: 20,
                                color: _latitude != null && _longitude != null
                                    ? AppColors.parcelles
                                    : AppColors.textSecondary,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  _latitude != null && _longitude != null
                                      ? '${_latitude!.toStringAsFixed(6)}, ${_longitude!.toStringAsFixed(6)}'
                                      : 'Coordonnées GPS',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color:
                                        _latitude != null && _longitude != null
                                        ? AppColors.textPrimary
                                        : AppColors.textSecondary,
                                    fontWeight:
                                        _latitude != null && _longitude != null
                                        ? FontWeight.w500
                                        : FontWeight.w400,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      IconButton(
                        onPressed: _getCurrentLocation,
                        icon: const Icon(Icons.my_location_rounded),
                        tooltip: 'Ma position GPS',
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.parcelles.withValues(
                            alpha: 0.1,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      IconButton(
                        onPressed: _openMapSelector,
                        icon: const Icon(Icons.map_rounded),
                        tooltip: 'Sélectionner sur la carte',
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.primary.withValues(
                            alpha: 0.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.lg),
            _buildSectionTitle('Dates importantes'),
            const SizedBox(height: AppSpacing.md),
            _buildCard(
              child: Column(
                children: [
                  _buildDateSelector(
                    label: 'Date de semis',
                    icon: Icons.calendar_today_rounded,
                    date: _plantingDate,
                    onTap: () => _selectDate(context, true),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildDateSelector(
                    label: 'Récolte prévue',
                    icon: Icons.event_rounded,
                    date: _expectedHarvestDate,
                    onTap: () => _selectDate(context, false),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.lg),
            _buildSectionTitle('Informations complémentaires'),
            const SizedBox(height: AppSpacing.md),
            _buildCard(
              child: Column(
                children: [
                  AppTextField(
                    controller: _soilTypeController,
                    label: 'Type de sol',
                    hint: 'Ex: Limoneux, Argileux...',
                    icon: Icons.terrain_rounded,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: _notesController,
                    label: 'Notes',
                    hint: 'Informations supplémentaires...',
                    icon: Icons.notes_rounded,
                    maxLines: 3,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildStatusSelector(),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _saveParcel,
                icon: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Icon(Icons.check_rounded),
                label: Text(
                  _loading ? 'Enregistrement...' : 'Enregistrer la parcelle',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.parcelles,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    final languageService = Provider.of<LanguageService>(
      context,
      listen: false,
    );
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(languageService.getText('langue')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Français'),
              leading: Radio<String>(
                value: 'fr',
                groupValue: languageService.currentLocale.languageCode,
                onChanged: (value) {
                  if (value != null) {
                    languageService.setLanguage(value);
                    Navigator.pop(context);
                  }
                },
              ),
            ),
            ListTile(
              title: const Text('Malagasy'),
              leading: Radio<String>(
                value: 'mg',
                groupValue: languageService.currentLocale.languageCode,
                onChanged: (value) {
                  if (value != null) {
                    languageService.setLanguage(value);
                    Navigator.pop(context);
                  }
                },
              ),
            ),
            ListTile(
              title: const Text('English'),
              leading: Radio<String>(
                value: 'en',
                groupValue: languageService.currentLocale.languageCode,
                onChanged: (value) {
                  if (value != null) {
                    languageService.setLanguage(value);
                    Navigator.pop(context);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: 0.3,
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: AppTheme.cardDecoration(),
      child: child,
    );
  }

  Widget _buildDateSelector({
    required String label,
    required IconData icon,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    final dateFormat = DateFormat('dd MMM yyyy');
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.parcelles),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                date == null ? label : dateFormat.format(date),
                style: TextStyle(
                  fontSize: 14,
                  color: date == null
                      ? AppColors.textSecondary
                      : AppColors.textPrimary,
                  fontWeight: date == null ? FontWeight.w400 : FontWeight.w500,
                ),
              ),
            ),
            Icon(
              Icons.calendar_month_rounded,
              size: 20,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Statut',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: _buildStatusChip(
                'Active',
                'active',
                Icons.check_circle_rounded,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _buildStatusChip(
                'En jachère',
                'fallow',
                Icons.pause_circle_rounded,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _buildStatusChip(
                'Récoltée',
                'harvested',
                Icons.agriculture_rounded,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusChip(String label, String value, IconData icon) {
    final isSelected = _selectedStatus == value;
    Color statusColor;
    switch (value) {
      case 'active':
        statusColor = AppColors.parcelles;
        break;
      case 'fallow':
        statusColor = AppColors.accent;
        break;
      case 'harvested':
        statusColor = AppColors.conseils;
        break;
      default:
        statusColor = AppColors.textSecondary;
    }

    return InkWell(
      onTap: () => setState(() => _selectedStatus = value),
      borderRadius: BorderRadius.circular(AppSpacing.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? statusColor.withValues(alpha: 0.1)
              : AppColors.background,
          borderRadius: BorderRadius.circular(AppSpacing.sm),
          border: Border.all(
            color: isSelected ? statusColor : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? statusColor : AppColors.textSecondary,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? statusColor : AppColors.textSecondary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
