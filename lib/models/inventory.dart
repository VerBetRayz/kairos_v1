class Inventory {
  final int? id;
  final int branchId;
  final int productId;
  int quantity;

  Inventory({
    this.id,
    required this.branchId,
    required this.productId,
    required this.quantity,
  });

  factory Inventory.fromJson(Map<String, dynamic> json) {
    return Inventory(
      id: json['tinventory_id'] as int?,
      branchId: json['tbranch_id'] as int,
      productId: json['tproduct_id'] as int,
      quantity: json['quantity'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'tinventory_id': id,
      'tbranch_id': branchId,
      'tproduct_id': productId,
      'quantity': quantity,
    };
  }
}
