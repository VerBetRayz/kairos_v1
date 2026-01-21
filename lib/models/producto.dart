class Producto {
  int? codigo;
  int? companyId;
  String? codigoBarras;
  String nombre;
  String? descripcion;
  String? imagenUrl;
  double precioVenta;
  double? costoCompra;
  DateTime? fechaExpiracion;
  int? stockDisponible; // Ahora será manejado por tinventory
  bool activo;
  DateTime? createdAt;

  Producto({
    this.codigo, 
    this.companyId,
    this.codigoBarras,
    required this.nombre,
    this.descripcion, 
    this.imagenUrl,
    required this.precioVenta, 
    this.costoCompra,
    this.fechaExpiracion,
    this.stockDisponible,
    this.activo = true,
    this.createdAt,
  });

  // Para Supabase (conversión desde JSON)
  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      codigo: json['tproduct_id'] as int?,
      companyId: json['tcompany_id'] as int?,
      codigoBarras: json['barcode'] as String?,
      nombre: json['name'] as String,
      descripcion: json['description'] as String?,
      imagenUrl: json['image_url'] as String?,
      precioVenta: (json['sale_price'] as num).toDouble(),
      costoCompra: json['purchase_cost'] != null 
          ? (json['purchase_cost'] as num).toDouble() 
          : null,
      fechaExpiracion: json['expiry_date'] != null 
          ? DateTime.parse(json['expiry_date'] as String) 
          : null,
      stockDisponible: json['quantity'] as int?, // Puede venir del join con inventory
      activo: json['active'] as bool? ?? true,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String) 
          : null,
    );
  }

  // Para enviar a Supabase
  Map<String, dynamic> toJson() {
    return {
      if (codigo != null) 'tproduct_id': codigo,
      if (companyId != null) 'tcompany_id': companyId,
      'barcode': codigoBarras,
      'name': nombre,
      'description': descripcion,
      'image_url': imagenUrl,
      'sale_price': precioVenta,
      'purchase_cost': costoCompra,
      'expiry_date': fechaExpiracion?.toIso8601String().split('T')[0], // Solo fecha
      'active': activo,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  // Mantener compatibilidad con código antiguo
  Map<String, dynamic> toMap() {
    return toJson();
  }
}
