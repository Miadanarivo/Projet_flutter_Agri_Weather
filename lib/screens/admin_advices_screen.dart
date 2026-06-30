import 'package:flutter/material.dart';
import '../services/admin_service.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';

class AdminAdvicesScreen extends StatefulWidget {
  final int adminId;
  final String token;

  const AdminAdvicesScreen({
    super.key,
    required this.adminId,
    required this.token,
  });

  @override
  State<AdminAdvicesScreen> createState() => _AdminAdvicesScreenState();
}

class _AdminAdvicesScreenState extends State<AdminAdvicesScreen> {
  List<dynamic> _advices = [];
  bool _isLoading = true;
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  String _selectedType = 'info';

  @override
  void initState() {
    super.initState();
    _loadAdvices();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _loadAdvices() async {
    setState(() => _isLoading = true);
    try {
      final advices = await AdminService.getAdvices();
      setState(() {
        _advices = advices;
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

  Future<void> _createAdvice() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await AdminService.createAdvice(
        _titleController.text.trim(),
        _messageController.text.trim(),
        _selectedType,
        widget.adminId,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Conseil créé avec succès'),
            backgroundColor: AppColors.success,
          ),
        );
        _titleController.clear();
        _messageController.clear();
        Navigator.of(context).pop();
        _loadAdvices();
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

  Future<void> _deleteAdvice(int adviceId) async {
    try {
      await AdminService.deleteAdvice(adviceId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Conseil supprimé'),
            backgroundColor: AppColors.success,
          ),
        );
        _loadAdvices();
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
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nouveau conseil'),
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
                    hintText: 'Ex: Prévention du mildiou',
                  ),
                  validator: Validators.validateTitle,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _messageController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Message',
                    hintText: 'Décrivez le conseil...',
                  ),
                  validator: Validators.validateMessage,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _selectedType,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: const [
                    DropdownMenuItem(value: 'info', child: Text('Information')),
                    DropdownMenuItem(
                      value: 'warning',
                      child: Text('Attention'),
                    ),
                    DropdownMenuItem(value: 'success', child: Text('Succès')),
                    DropdownMenuItem(value: 'danger', child: Text('Danger')),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedType = value!);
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
            onPressed: _isLoading ? null : _createAdvice,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Créer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des conseils'),
        actions: [
          IconButton(onPressed: _loadAdvices, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _advices.isEmpty
          ? const Center(child: Text('Aucun conseil disponible'))
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: _advices.length,
              itemBuilder: (context, index) {
                final advice = _advices[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: ListTile(
                    leading: _getTypeIcon(advice['type']),
                    title: Text(
                      advice['title'] ?? 'Sans titre',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          advice['message'] ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Créé le ${_formatDate(advice['createdAt'])}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.error,
                      ),
                      onPressed: () => _showDeleteDialog(advice['id']),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateDialog,
        icon: const Icon(Icons.add),
        label: const Text('Nouveau conseil'),
        backgroundColor: AppColors.conseils,
      ),
    );
  }

  Widget _getTypeIcon(String? type) {
    IconData icon;
    Color color;
    switch (type) {
      case 'warning':
        icon = Icons.warning;
        color = AppColors.warning;
        break;
      case 'success':
        icon = Icons.check_circle;
        color = AppColors.success;
        break;
      case 'danger':
        icon = Icons.error;
        color = AppColors.error;
        break;
      default:
        icon = Icons.info;
        color = AppColors.info;
    }
    return Icon(icon, color: color);
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'N/A';
    }
  }

  void _showDeleteDialog(int adviceId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le conseil'),
        content: const Text('Êtes-vous sûr de vouloir supprimer ce conseil ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _deleteAdvice(adviceId);
            },
            child: const Text(
              'Supprimer',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}
