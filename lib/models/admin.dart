class Admin {
  final int? id;
  final String nom;
  final String email;
  final String role; // 'super_admin', 'admin', 'moderator'
  final DateTime? createdAt;
  final DateTime? lastLogin;
  final bool isActive;

  Admin({
    this.id,
    required this.nom,
    required this.email,
    this.role = 'admin',
    this.createdAt,
    this.lastLogin,
    this.isActive = true,
  });

  Admin copyWith({
    int? id,
    String? nom,
    String? email,
    String? role,
    DateTime? createdAt,
    DateTime? lastLogin,
    bool? isActive,
  }) {
    return Admin(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      email: email ?? this.email,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'nom': nom,
      'email': email,
      'role': role,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (lastLogin != null) 'lastLogin': lastLogin!.toIso8601String(),
      'isActive': isActive,
    };
  }

  factory Admin.fromJson(Map<String, dynamic> json) {
    return Admin(
      id: json['id'] as int?,
      nom: json['nom'] as String,
      email: json['email'] as String,
      role: json['role'] as String? ?? 'admin',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      lastLogin: json['lastLogin'] != null
          ? DateTime.parse(json['lastLogin'] as String)
          : null,
      isActive: json['isActive'] as bool? ?? true,
    );
  }
}

class AdminStats {
  final int totalUsers;
  final int totalAdmins;
  final int pendingRequests;
  final int totalParcels;
  final int totalAlerts;
  final int activeAlerts;
  final int totalAdvices;
  final int notificationsSent;
  final Map<String, int> usersByMonth;
  final Map<String, int> alertsByType;
  final Map<String, int> parcelsByCrop;
  final DateTime generatedAt;

  AdminStats({
    required this.totalUsers,
    required this.totalAdmins,
    required this.pendingRequests,
    required this.totalParcels,
    required this.totalAlerts,
    required this.activeAlerts,
    required this.totalAdvices,
    required this.notificationsSent,
    required this.usersByMonth,
    required this.alertsByType,
    required this.parcelsByCrop,
    required this.generatedAt,
  });

  factory AdminStats.fromJson(Map<String, dynamic> json) {
    return AdminStats(
      totalUsers: json['totalUsers'] as int? ?? 0,
      totalAdmins: json['totalAdmins'] as int? ?? 0,
      pendingRequests: json['pendingRequests'] as int? ?? 0,
      totalParcels: json['totalParcels'] as int? ?? 0,
      totalAlerts: json['totalAlerts'] as int? ?? 0,
      activeAlerts: json['activeAlerts'] as int? ?? 0,
      totalAdvices: json['totalAdvices'] as int? ?? 0,
      notificationsSent: json['notificationsSent'] as int? ?? 0,
      usersByMonth: Map<String, int>.from(json['usersByMonth'] as Map? ?? {}),
      alertsByType: Map<String, int>.from(json['alertsByType'] as Map? ?? {}),
      parcelsByCrop: Map<String, int>.from(json['parcelsByCrop'] as Map? ?? {}),
      generatedAt: json['generatedAt'] != null
          ? DateTime.parse(json['generatedAt'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalUsers': totalUsers,
      'totalAdmins': totalAdmins,
      'pendingRequests': pendingRequests,
      'totalParcels': totalParcels,
      'totalAlerts': totalAlerts,
      'activeAlerts': activeAlerts,
      'totalAdvices': totalAdvices,
      'notificationsSent': notificationsSent,
      'usersByMonth': usersByMonth,
      'alertsByType': alertsByType,
      'parcelsByCrop': parcelsByCrop,
      'generatedAt': generatedAt.toIso8601String(),
    };
  }
}

class GlobalNotification {
  final int? id;
  final String title;
  final String message;
  final String type; // 'info', 'warning', 'danger', 'success'
  final int? targetUserId; // null = tous les utilisateurs
  final int adminId;
  final DateTime createdAt;
  final DateTime? scheduledAt;
  final bool isSent;
  final int? sentCount;

  GlobalNotification({
    this.id,
    required this.title,
    required this.message,
    this.type = 'info',
    this.targetUserId,
    required this.adminId,
    required this.createdAt,
    this.scheduledAt,
    this.isSent = false,
    this.sentCount,
  });

  GlobalNotification copyWith({
    int? id,
    String? title,
    String? message,
    String? type,
    int? targetUserId,
    int? adminId,
    DateTime? createdAt,
    DateTime? scheduledAt,
    bool? isSent,
    int? sentCount,
  }) {
    return GlobalNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      targetUserId: targetUserId ?? this.targetUserId,
      adminId: adminId ?? this.adminId,
      createdAt: createdAt ?? this.createdAt,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      isSent: isSent ?? this.isSent,
      sentCount: sentCount ?? this.sentCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'message': message,
      'type': type,
      if (targetUserId != null) 'targetUserId': targetUserId,
      'adminId': adminId,
      'createdAt': createdAt.toIso8601String(),
      if (scheduledAt != null) 'scheduledAt': scheduledAt!.toIso8601String(),
      'isSent': isSent,
      if (sentCount != null) 'sentCount': sentCount,
    };
  }

  factory GlobalNotification.fromJson(Map<String, dynamic> json) {
    return GlobalNotification(
      id: json['id'] as int?,
      title: json['title'] as String,
      message: json['message'] as String,
      type: json['type'] as String? ?? 'info',
      targetUserId: json['targetUserId'] as int?,
      adminId: json['adminId'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
      scheduledAt: json['scheduledAt'] != null
          ? DateTime.parse(json['scheduledAt'] as String)
          : null,
      isSent: json['isSent'] as bool? ?? false,
      sentCount: json['sentCount'] as int?,
    );
  }
}
