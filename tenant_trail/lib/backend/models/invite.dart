class Invite {
  const Invite({
    required this.id,
    required this.code,
    required this.unitId,
    required this.tenantEmail,
    required this.expiresAt,
    this.usedAt,
    this.usedBy,
  });

  factory Invite.fromJson(Map<String, dynamic> json) {
    return Invite(
      id: (json['id'] as String?) ?? '',
      code: json['code'] as String,
      unitId: json['unit_id'] as String,
      tenantEmail: (json['tenant_email'] as String?) ?? '',
      expiresAt: DateTime.parse(json['expires_at'] as String),
      usedAt: json['used_at'] == null
          ? null
          : DateTime.parse(json['used_at'] as String),
      usedBy: json['used_by'] as String?,
    );
  }

  final String id;
  final String code;
  final String unitId;
  final String tenantEmail;
  final DateTime expiresAt;
  final DateTime? usedAt;
  final String? usedBy;

  bool get isUsed => usedAt != null;
  bool get isExpired => DateTime.now().toUtc().isAfter(expiresAt.toUtc());

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'unit_id': unitId,
      'tenant_email': tenantEmail,
      'expires_at': expiresAt.toUtc().toIso8601String(),
      'used_at': usedAt?.toUtc().toIso8601String(),
      'used_by': usedBy,
    };
  }
}
