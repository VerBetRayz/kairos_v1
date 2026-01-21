class Venta {
  int? _idVenta;
  int? _branchId;
  double _totalVenta;
  double _ganancia;
  DateTime _fechaVenta;
  Map<int, int>? _productosXCantidad; // productId -> cantidad
  bool _activo;

  Venta({
    int? idVenta,
    int? branchId,
    required double totalVenta,
    required double ganancia,
    required DateTime fechaVenta,
    Map<int, int>? productosXCantidad,
    bool activo = true,
  })  : _idVenta = idVenta,
        _branchId = branchId,
        _totalVenta = totalVenta,
        _ganancia = ganancia,
        _fechaVenta = fechaVenta,
        _productosXCantidad = productosXCantidad,
        _activo = activo;

  int? get idVenta => _idVenta;
  int? get branchId => _branchId;
  double get totalVenta => _totalVenta;
  double get ganancia => _ganancia;
  DateTime get fechaVenta => _fechaVenta;
  Map<int, int>? get productosXCantidad => _productosXCantidad;
  bool get activo => _activo;

  set idVenta(int? idVenta) => _idVenta = idVenta;
  set branchId(int? branchId) => _branchId = branchId;
  set totalVenta(double totalVenta) => _totalVenta = totalVenta;
  set ganancia(double ganancia) => _ganancia = ganancia;
  set fechaVenta(DateTime fechaVenta) => _fechaVenta = fechaVenta;
  set productosXCantidad(Map<int, int>? productosXCantidad) =>
      _productosXCantidad = productosXCantidad;
  set activo(bool activo) => _activo = activo;

  // Para Supabase (conversión desde JSON)
  factory Venta.fromJson(Map<String, dynamic> json) {
    return Venta(
      idVenta: json['tsale_id'] as int?,
      branchId: json['tbranch_id'] as int?,
      totalVenta: (json['total_sale'] as num).toDouble(),
      ganancia: (json['profit'] as num).toDouble(),
      fechaVenta: DateTime.parse(json['sale_date'] as String),
      activo: json['active'] as bool? ?? true,
    );
  }

  // Para enviar a Supabase
  Map<String, dynamic> toJson() {
    return {
      if (_idVenta != null) 'tsale_id': _idVenta,
      if (_branchId != null) 'tbranch_id': _branchId,
      'total_sale': _totalVenta,
      'profit': _ganancia,
      'sale_date': _fechaVenta.toIso8601String(),
      'active': _activo,
    };
  }

  // Mantener compatibilidad con código antiguo
  Map<String, dynamic> toMap() {
    return {
      'totalVenta': _totalVenta,
      'ganancia': _ganancia,
      'fechaVenta': _fechaVenta.toIso8601String(),
      'activo': _activo,
    };
  }
}

class VentaItem {
  final int? saleId;
  final int productId;
  final int quantity;
  final double priceAtSale;

  VentaItem({
    this.saleId,
    required this.productId,
    required this.quantity,
    required this.priceAtSale,
  });

  factory VentaItem.fromJson(Map<String, dynamic> json) {
    return VentaItem(
      saleId: json['tsale_id'] as int?,
      productId: json['tproduct_id'] as int,
      quantity: json['quantity'] as int,
      priceAtSale: (json['price_at_sale'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (saleId != null) 'tsale_id': saleId,
      'tproduct_id': productId,
      'quantity': quantity,
      'price_at_sale': priceAtSale,
    };
  }
}
