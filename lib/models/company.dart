class Company {
  final int? id;
  final String name;
  final String? taxId;
  final DateTime? createdAt;
  final bool active;

  Company({
    this.id,
    required this.name,
    this.taxId,
    this.createdAt,
    this.active = true,
  });

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      id: json['tcompany_id'] as int?,
      name: json['name'] as String,
      taxId: json['tax_id'] as String?,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String) 
          : null,
      active: json['active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'tcompany_id': id,
      'name': name,
      'tax_id': taxId,
      'created_at': createdAt?.toIso8601String(),
      'active': active,
    };
  }
}
