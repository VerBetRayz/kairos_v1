// ============================================================
// EJEMPLOS DE USO DE LA API DE SUPABASE
// ============================================================

import 'package:kairosv1/DBManager/db_supabase.dart';
import 'package:kairosv1/models/producto.dart';
import 'package:kairosv1/models/venta.dart';

// ============================================================
// PRODUCTOS
// ============================================================

void ejemplosProductos() async {
  // 1. Obtener todos los productos
  List<Producto> productos = await SupabaseDB.getProductos();
  print('Total de productos: ${productos.length}');

  // 2. Buscar producto por código de barras
  Producto? producto = await SupabaseDB.getProductoByBarcode('7501234567890');
  if (producto != null) {
    print('Producto encontrado: ${producto.nombre}');
  }

  // 3. Insertar un nuevo producto
  Producto nuevoProducto = Producto(
    nombre: 'Coca Cola 2L',
    descripcion: 'Bebida gaseosa',
    precioVenta: 25.50,
    costoCompra: 18.00,
    codigoBarras: '7501234567890',
    stockDisponible: 0, // El stock se maneja en tinventory
    activo: true,
  );
  int productoId = await SupabaseDB.insertProducto(nuevoProducto);
  print('Producto insertado con ID: $productoId');

  // 4. Actualizar un producto
  nuevoProducto.codigo = productoId;
  nuevoProducto.precioVenta = 27.00;
  await SupabaseDB.updateProducto(nuevoProducto);
  print('Producto actualizado');

  // 5. Buscar productos por nombre
  List<Producto> resultados = await SupabaseDB.searchProductosByName('coca');
  print('Productos encontrados: ${resultados.length}');

  // 6. Desactivar un producto
  await SupabaseDB.deleteProducto(productoId);
  print('Producto desactivado');
}

// ============================================================
// INVENTARIO
// ============================================================

void ejemplosInventario() async {
  // 1. Obtener todo el inventario de la sede
  List<Producto> inventario = await SupabaseDB.getInventario();
  for (var prod in inventario) {
    print('${prod.nombre}: ${prod.stockDisponible} unidades');
  }

  // 2. Consultar stock de un producto específico
  int productId = 1;
  int stock = await SupabaseDB.getStockProducto(productId);
  print('Stock actual: $stock');

  // 3. Actualizar stock (establecer cantidad específica)
  await SupabaseDB.updateStock(productId, 50);
  print('Stock actualizado a 50 unidades');

  // 4. Incrementar stock (agregar cantidad)
  await SupabaseDB.incrementStock(productId, 20);
  print('Se agregaron 20 unidades');

  // 5. Decrementar stock (restar cantidad)
  await SupabaseDB.decrementStock(productId, 5);
  print('Se restaron 5 unidades');

  // 6. Inventario de una sede específica
  List<Producto> inventarioSede2 = await SupabaseDB.getInventario(branchId: 2);
  print('Inventario sede 2: ${inventarioSede2.length} productos');
}

// ============================================================
// VENTAS
// ============================================================

void ejemplosVentas() async {
  // 1. Crear una nueva venta
  Map<int, int> productosVendidos = {
    1: 2,  // Producto ID 1, cantidad 2
    3: 1,  // Producto ID 3, cantidad 1
  };

  Venta nuevaVenta = Venta(
    totalVenta: 100.50,
    ganancia: 30.00,
    fechaVenta: DateTime.now(),
    productosXCantidad: productosVendidos,
    activo: true,
  );

  // La función insertVenta automáticamente:
  // - Inserta la venta en tsale
  // - Inserta los items en tsale_item
  // - Decrementa el stock en tinventory
  int ventaId = await SupabaseDB.insertVenta(nuevaVenta);
  print('Venta registrada con ID: $ventaId');

  // 2. Obtener todas las ventas
  List<Venta> ventas = await SupabaseDB.getVentas();
  print('Total de ventas: ${ventas.length}');

  // 3. Obtener productos de una venta específica
  Map<int, int> items = await SupabaseDB.getVentaItems(ventaId);
  print('Items en la venta:');
  items.forEach((productId, cantidad) {
    print('  Producto $productId: $cantidad unidades');
  });

  // 4. Ventas en un rango de fechas
  DateTime inicio = DateTime(2024, 1, 1);
  DateTime fin = DateTime(2024, 12, 31);
  List<Venta> ventasDelAno = await SupabaseDB.getVentasByDateRange(inicio, fin);
  print('Ventas del año: ${ventasDelAno.length}');

  // 5. Desactivar una venta
  await SupabaseDB.deleteVenta(ventaId);
  print('Venta desactivada');
}

// ============================================================
// ESTADÍSTICAS
// ============================================================

void ejemplosEstadisticas() async {
  // 1. Total de ventas del mes
  DateTime inicioMes = DateTime(2024, 1, 1);
  DateTime finMes = DateTime(2024, 1, 31);
  
  double totalVentas = await SupabaseDB.getTotalVentasPeriodo(inicioMes, finMes);
  print('Total de ventas del mes: \$$totalVentas');

  // 2. Total de ganancias del mes
  double totalGanancias = await SupabaseDB.getTotalGananciasPeriodo(inicioMes, finMes);
  print('Total de ganancias del mes: \$$totalGanancias');

  // 3. Estadísticas de hoy
  DateTime hoy = DateTime.now();
  DateTime inicioHoy = DateTime(hoy.year, hoy.month, hoy.day);
  DateTime finHoy = inicioHoy.add(Duration(days: 1));
  
  double ventasHoy = await SupabaseDB.getTotalVentasPeriodo(inicioHoy, finHoy);
  double gananciasHoy = await SupabaseDB.getTotalGananciasPeriodo(inicioHoy, finHoy);
  
  print('Ventas de hoy: \$$ventasHoy');
  print('Ganancias de hoy: \$$gananciasHoy');
}

// ============================================================
// MULTI-SEDE
// ============================================================

void ejemplosMultiSede() async {
  // Todas las funciones aceptan un parámetro opcional branchId
  // Si no se proporciona, se usa el defaultBranchId de la configuración

  // 1. Inventario de diferentes sedes
  List<Producto> inventarioSede1 = await SupabaseDB.getInventario(branchId: 1);
  List<Producto> inventarioSede2 = await SupabaseDB.getInventario(branchId: 2);
  
  print('Sede 1: ${inventarioSede1.length} productos');
  print('Sede 2: ${inventarioSede2.length} productos');

  // 2. Ventas por sede
  List<Venta> ventasSede1 = await SupabaseDB.getVentas(branchId: 1);
  List<Venta> ventasSede2 = await SupabaseDB.getVentas(branchId: 2);
  
  print('Ventas sede 1: ${ventasSede1.length}');
  print('Ventas sede 2: ${ventasSede2.length}');

  // 3. Transferir stock entre sedes
  int productId = 1;
  int cantidadTransferir = 10;
  
  // Decrementar stock en sede origen
  await SupabaseDB.decrementStock(productId, cantidadTransferir, branchId: 1);
  
  // Incrementar stock en sede destino
  await SupabaseDB.incrementStock(productId, cantidadTransferir, branchId: 2);
  
  print('Transferencia completada');
}

// ============================================================
// MANEJO DE ERRORES
// ============================================================

void ejemploManejoErrores() async {
  try {
    // Intentar insertar un producto
    Producto producto = Producto(
      nombre: 'Test',
      precioVenta: 10.0,
      activo: true,
    );
    int id = await SupabaseDB.insertProducto(producto);
    print('Producto insertado: $id');
    
  } catch (e) {
    // Capturar cualquier error
    print('Error: $e');
    
    // Puedes manejar diferentes tipos de errores
    if (e.toString().contains('connection')) {
      print('Error de conexión con Supabase');
    } else if (e.toString().contains('permission')) {
      print('Error de permisos - Revisar RLS');
    } else {
      print('Error desconocido');
    }
  }
}

// ============================================================
// FLUJO COMPLETO: VENTA
// ============================================================

void ejemploVentaCompleta() async {
  print('=== PROCESO COMPLETO DE VENTA ===');
  
  // 1. Cliente escanea código de barras
  String codigoBarras = '7501234567890';
  
  // 2. Buscar producto
  Producto? producto = await SupabaseDB.getProductoByBarcode(codigoBarras);
  
  if (producto == null) {
    print('Producto no encontrado');
    return;
  }
  
  print('Producto: ${producto.nombre}');
  print('Precio: \$${producto.precioVenta}');
  
  // 3. Verificar stock
  int stock = await SupabaseDB.getStockProducto(producto.codigo!);
  print('Stock disponible: $stock');
  
  int cantidadVender = 2;
  if (stock < cantidadVender) {
    print('Stock insuficiente');
    return;
  }
  
  // 4. Calcular totales
  double subtotal = producto.precioVenta * cantidadVender;
  double costo = (producto.costoCompra ?? 0) * cantidadVender;
  double ganancia = subtotal - costo;
  
  print('Subtotal: \$$subtotal');
  print('Ganancia: \$$ganancia');
  
  // 5. Registrar venta
  Map<int, int> items = {
    producto.codigo!: cantidadVender,
  };
  
  Venta venta = Venta(
    totalVenta: subtotal,
    ganancia: ganancia,
    fechaVenta: DateTime.now(),
    productosXCantidad: items,
    activo: true,
  );
  
  try {
    int ventaId = await SupabaseDB.insertVenta(venta);
    print('✓ Venta registrada con éxito (ID: $ventaId)');
    print('✓ Stock actualizado automáticamente');
    
    // 6. Verificar nuevo stock
    int nuevoStock = await SupabaseDB.getStockProducto(producto.codigo!);
    print('Nuevo stock: $nuevoStock');
    
  } catch (e) {
    print('✗ Error al registrar venta: $e');
  }
}
