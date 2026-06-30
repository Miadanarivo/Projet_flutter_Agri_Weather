import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/admin.dart';
import '../services/admin_storage_service.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

class AdminDashboardShell extends StatefulWidget {
  final Map<String, dynamic> adminData;
  final String token;
  const AdminDashboardShell({
    super.key,
    required this.adminData,
    required this.token,
  });
  @override
  State<AdminDashboardShell> createState() => _AdminDashboardShellState();
}

class _AdminDashboardShellState extends State<AdminDashboardShell> {
  late Admin _admin;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _admin = Admin.fromJson(widget.adminData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.adminBackground,
      body: Row(children: []),
    );
  }
}
