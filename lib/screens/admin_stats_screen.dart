import 'package:flutter/material.dart';
import '../models/admin.dart';
import '../services/admin_service.dart';
import '../theme/app_theme.dart';

class AdminStatsScreen extends StatefulWidget {
  final AdminStats? stats;
  final String token;

  const AdminStatsScreen({super.key, this.stats, required this.token});

  @override
  State<AdminStatsScreen> createState() => _AdminStatsScreenState();
}

class _AdminStatsScreenState extends State<AdminStatsScreen> {
  AdminStats? _stats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _stats = widget.stats;
    if (_stats == null) {
      _loadStats();
    } else {
      _isLoading = false;
    }
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);
    try {
      final stats = await AdminService.getStats(widget.token);
      setState(() {
        _stats = stats;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistiques'),
        actions: [
          IconButton(onPressed: _loadStats, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _stats == null
          ? const Center(child: Text('Aucune statistique disponible'))
          : RefreshIndicator(
              onRefresh: _loadStats,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Statistiques générales
                    const Text(
                      'Vue d\'ensemble',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: AppSpacing.md,
                      crossAxisSpacing: AppSpacing.md,
                      children: [
                        _buildStatCard(
                          'Utilisateurs',
                          _stats!.totalUsers.toString(),
                          Icons.people,
                          AppColors.primary,
                        ),
                        _buildStatCard(
                          'Parcelles',
                          _stats!.totalParcels.toString(),
                          Icons.agriculture,
                          AppColors.parcelles,
                        ),
                        _buildStatCard(
                          'Alertes totales',
                          _stats!.totalAlerts.toString(),
                          Icons.warning,
                          AppColors.alertes,
                        ),
                        _buildStatCard(
                          'Alertes actives',
                          _stats!.activeAlerts.toString(),
                          Icons.notifications_active,
                          AppColors.warning,
                        ),
                        _buildStatCard(
                          'Conseils',
                          _stats!.totalAdvices.toString(),
                          Icons.lightbulb,
                          AppColors.conseils,
                        ),
                        _buildStatCard(
                          'Notifications',
                          _stats!.notificationsSent.toString(),
                          Icons.send,
                          AppColors.info,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Alertes par type
                    const Text(
                      'Alertes par type',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (_stats!.alertsByType.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.lg),
                          child: Text('Aucune donnée'),
                        ),
                      )
                    else
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            children: _stats!.alertsByType.entries
                                .map(
                                  (entry) => _buildProgressRow(
                                    _getAlertTypeLabel(entry.key),
                                    entry.value,
                                    _getAlertTypeColor(entry.key),
                                    _stats!.totalAlerts > 0
                                        ? entry.value / _stats!.totalAlerts
                                        : 0,
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.xl),

                    // Parcelles par culture
                    const Text(
                      'Parcelles par culture',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (_stats!.parcelsByCrop.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.lg),
                          child: Text('Aucune donnée'),
                        ),
                      )
                    else
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            children: _stats!.parcelsByCrop.entries
                                .map(
                                  (entry) => _buildProgressRow(
                                    entry.key,
                                    entry.value,
                                    AppColors.parcelles,
                                    _stats!.totalParcels > 0
                                        ? entry.value / _stats!.totalParcels
                                        : 0,
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.xl),

                    // Utilisateurs par mois
                    const Text(
                      'Nouveaux utilisateurs par mois',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (_stats!.usersByMonth.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.lg),
                          child: Text('Aucune donnée'),
                        ),
                      )
                    else
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            children: _stats!.usersByMonth.entries
                                .toList()
                                .reversed
                                .take(6)
                                .map(
                                  (entry) => _buildProgressRow(
                                    entry.key,
                                    entry.value,
                                    AppColors.primary,
                                    _stats!.totalUsers > 0
                                        ? entry.value / _stats!.totalUsers
                                        : 0,
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.xl),

                    // Date de génération
                    Center(
                      child: Text(
                        'Généré le ${_formatDate(_stats!.generatedAt)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: AppSpacing.sm),
            Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressRow(
    String label,
    int value,
    Color color,
    double percentage,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '$value (${(percentage * 100).toStringAsFixed(1)}%)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: percentage,
            backgroundColor: AppColors.border,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ],
      ),
    );
  }

  String _getAlertTypeLabel(String type) {
    switch (type) {
      case 'heavyRain':
        return 'Pluie forte';
      case 'drought':
        return 'Sécheresse';
      case 'strongWind':
        return 'Vent violent';
      case 'frost':
        return 'Gel';
      default:
        return type;
    }
  }

  Color _getAlertTypeColor(String type) {
    switch (type) {
      case 'heavyRain':
        return AppColors.info;
      case 'drought':
        return AppColors.warning;
      case 'strongWind':
        return AppColors.error;
      case 'frost':
        return Colors.blue;
      default:
        return AppColors.textSecondary;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} à ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
