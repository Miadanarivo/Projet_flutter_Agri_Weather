import 'package:flutter/material.dart';
import '../models/admin.dart';
import '../services/admin_service.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';

class AdminNotificationsScreen extends StatefulWidget {
  final int adminId;
  final String token;

  const AdminNotificationsScreen({
    super.key,
    required this.adminId,
    required this.token,
  });

  @override
  State<AdminNotificationsScreen> createState() =>
      _AdminNotificationsScreenState();
}

class _AdminNotificationsScreenState extends State<AdminNotificationsScreen> {
  List<GlobalNotification> _notifications = [];
  bool _isLoading = true;
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  String _selectedType = 'info';
  bool _sendNow = true;
  DateTime? _scheduledDate;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _loadNotifications() async {
    setState(() => _isLoading = true);
    try {
      final notifications = await AdminService.getNotificationsHistory();
      setState(() {
        _notifications = notifications;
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

  Future<void> _createNotification() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await AdminService.createGlobalNotification(
        _titleController.text.trim(),
        _messageController.text.trim(),
        _selectedType,
        widget.adminId,
        scheduledAt: _sendNow ? null : _scheduledDate,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _sendNow
                  ? 'Notification envoyée avec succès'
                  : 'Notification planifiée',
            ),
            backgroundColor: AppColors.success,
          ),
        );
        _titleController.clear();
        _messageController.clear();
        Navigator.of(context).pop();
        _loadNotifications();
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _sendNowNotification(int notificationId) async {
    try {
      await AdminService.sendNotificationNow(notificationId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notification envoyée'),
            backgroundColor: AppColors.success,
          ),
        );
        _loadNotifications();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _cancelNotification(int notificationId) async {
    try {
      await AdminService.cancelNotification(notificationId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notification annulée'),
            backgroundColor: AppColors.success,
          ),
        );
        _loadNotifications();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _showCreateDialog() {
    _titleController.clear();
    _messageController.clear();
    _selectedType = 'info';
    _sendNow = true;
    _scheduledDate = null;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Nouvelle notification'),
          content: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Titre',
                      hintText: 'Ex: Alerte météo importante',
                    ),
                    validator: Validators.validateTitle,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _messageController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Message',
                      hintText: 'Votre message...',
                    ),
                    validator: Validators.validateMessage,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedType,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: const [
                      DropdownMenuItem(
                        value: 'info',
                        child: Text('Information'),
                      ),
                      DropdownMenuItem(
                        value: 'warning',
                        child: Text('Attention'),
                      ),
                      DropdownMenuItem(value: 'danger', child: Text('Danger')),
                      DropdownMenuItem(value: 'success', child: Text('Succès')),
                    ],
                    onChanged: (value) {
                      setDialogState(() => _selectedType = value!);
                    },
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('Envoyer maintenant'),
                    subtitle: Text(
                      _sendNow
                          ? 'Notification immédiate'
                          : 'Notification planifiée',
                    ),
                    value: _sendNow,
                    onChanged: (value) {
                      setDialogState(() => _sendNow = value);
                    },
                  ),
                  if (!_sendNow)
                    ListTile(
                      title: const Text('Date et heure'),
                      subtitle: Text(
                        _scheduledDate == null
                            ? 'Sélectionner une date'
                            : _formatDateTime(_scheduledDate!),
                      ),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now().add(
                            const Duration(days: 1),
                          ),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          ),
                        );
                        if (date != null && mounted) {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.now(),
                          );
                          if (time != null) {
                            setDialogState(() {
                              _scheduledDate = DateTime(
                                date.year,
                                date.month,
                                date.day,
                                time.hour,
                                time.minute,
                              );
                            });
                          }
                        }
                      },
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: _isLoading ? null : _createNotification,
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_sendNow ? 'Envoyer' : 'Planifier'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications globales'),
        actions: [
          IconButton(
            onPressed: _loadNotifications,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notifications.isEmpty
          ? const Center(child: Text('Aucune notification'))
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: _notifications.length,
              itemBuilder: (context, index) {
                final notification = _notifications[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: ListTile(
                    leading: _getTypeIcon(notification.type),
                    title: Text(
                      notification.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          notification.message,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              notification.isSent
                                  ? Icons.check_circle
                                  : Icons.schedule,
                              size: 12,
                              color: notification.isSent
                                  ? AppColors.success
                                  : AppColors.warning,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              notification.isSent
                                  ? 'Envoyée (${notification.sentCount ?? 0})'
                                  : notification.scheduledAt != null
                                  ? 'Planifiée: ${_formatDateTime(notification.scheduledAt!)}'
                                  : 'En attente',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!notification.isSent &&
                            notification.scheduledAt == null)
                          IconButton(
                            icon: const Icon(
                              Icons.send,
                              color: AppColors.success,
                            ),
                            onPressed: () =>
                                _sendNowNotification(notification.id!),
                          ),
                        if (!notification.isSent)
                          IconButton(
                            icon: const Icon(
                              Icons.cancel,
                              color: AppColors.error,
                            ),
                            onPressed: () =>
                                _cancelNotification(notification.id!),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateDialog,
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle notification'),
        backgroundColor: AppColors.warning,
      ),
    );
  }

  Widget _getTypeIcon(String type) {
    IconData icon;
    Color color;
    switch (type) {
      case 'warning':
        icon = Icons.warning;
        color = AppColors.warning;
        break;
      case 'danger':
        icon = Icons.error;
        color = AppColors.error;
        break;
      case 'success':
        icon = Icons.check_circle;
        color = AppColors.success;
        break;
      default:
        icon = Icons.info;
        color = AppColors.info;
    }
    return Icon(icon, color: color);
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} à ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
