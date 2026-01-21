class Branch {
  final int? id;
  final int companyId;
  final String name;
  final String? address;
  final DateTime? createdAt;
  final bool active;

  Branch({
    this.id,
    required this.companyId,
    required this.name,
    this.address,
    this.createdAt,
    this.active = true,
  });

  factory Branch.fromJson(Map<String, dynamic> json) {
    return Branch(
      id: json['tbranch_id'] as int?,
      companyId: json['tcompany_id'] as int,
      name: json['name'] as String,
      address: json['address'] as String?,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String) 
          : null,
      active: json['active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'tbranch_id': id,
      'tcompany_id': companyId,
      'name': name,
      'address': address,
      'created_at': createdAt?.toIso8601String(),
      'active': active,
    };
  }
}
