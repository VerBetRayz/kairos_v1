import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kairosv1/models/producto.dart';
import 'package:kairosv1/models/venta.dart';
import 'package:kairosv1/models/branch.dart';

class SupabaseDB {
  static final SupabaseClient _client = Supabase.instance.client;

  // ==================== BRANCHES ====================
  
  /// Obtiene todas las sucursales (branches) de una compañía
  static Future<List<Branch>> getBranchesByCompany({required int companyId}) async {
    try {
      final cid = companyId;
      final response = await _client
          .from('tbranch')
          .select()
          .eq('tcompany_id', cid)
          .eq('active', true)
          .order('name');

      return (response as List).map((json) => Branch.fromJson(json)).toList();
    } catch (e) {
      print('Error obteniendo sucursales: $e');
      throw Exception('Error al obtener sucursales: $e');
    }
  }

  // ==================== PRODUCTOS ====================
  
  /// Obtiene todos los productos activos de la compañía
  static Future<List<Producto>> getProductos({required int companyId}) async {
    try {
      final cid = companyId;
      final response = await _client
          .from('tproduct')
          .select('''
            tproduct_id,
            tcompany_id,
            barcode,
            name,
            description,
            image_url,
            sale_price,
            purchase_cost,
            expiry_date,
            active,
            created_at
          ''')
          .eq('tcompany_id', cid)
          .eq('active', true)
          .order('name');

      return (response as List).map((json) => Producto.fromJson(json)).toList();
    } catch (e) {
      print('Error obteniendo productos: $e');
      throw Exception('Error al obtener productos: $e');
    }
  }

  /// Obtiene todos los productos con su stock de la sede especificada
  static Future<List<Producto>> getProductosConStock({required int companyId, required int branchId}) async {
    try {
      final cid = companyId;
      final bid = branchId;
      
      final response = await _client
          .from('tproduct')
          .select('''
            tproduct_id,
            tcompany_id,
            barcode,
            name,
            description,
            image_url,
            sale_price,
            purchase_cost,
            expiry_date,
            active,
            created_at,
            tinventory!left(quantity)
          ''')
          .eq('tcompany_id', cid)
          .eq('active', true)
          .eq('tinventory.tbranch_id', bid)
          .order('name');

      return (response as List).map((json) {
        final producto = Producto.fromJson(json);
        // Obtener el stock del inventario (si existe)
        if (json['tinventory'] != null && (json['tinventory'] as List).isNotEmpty) {
          producto.stockDisponible = json['tinventory'][0]['quantity'] as int? ?? 0;
        } else {
          producto.stockDisponible = 0;
        }
        return producto;
      }).toList();
    } catch (e) {
      print('Error obteniendo productos con stock: $e');
      throw Exception('Error al obtener productos con stock: $e');
    }
  }

  /// Obtiene un producto por su código (ID)
  static Future<Producto?> getProductoByCodigo(int codigo) async {
    try {
      final response = await _client
          .from('tproduct')
          .select()
          .eq('tproduct_id', codigo)
          .maybeSingle();

      return response != null ? Producto.fromJson(response) : null;
    } catch (e) {
      print('Error obteniendo producto: $e');
      return null;
    }
  }

  /// Obtiene un producto por su código de barras
  static Future<Producto?> getProductoByBarcode(String barcode, {required int companyId}) async {
    try {
      final cid = companyId;
      final response = await _client
          .from('tproduct')
          .select()
          .eq('tcompany_id', cid)
          .eq('barcode', barcode)
          .eq('active', true)
          .maybeSingle();

      return response != null ? Producto.fromJson(response) : null;
    } catch (e) {
      print('Error obteniendo producto por barcode: $e');
      return null;
    }
  }

  /// Inserta un nuevo producto
  static Future<int> insertProducto(Producto producto) async {
    try {
      final data = producto.toJson();
      if (producto.companyId == null) {
        throw Exception('El producto debe tener un companyId asignado');
      }
      data['tcompany_id'] = producto.companyId;
      data.remove('tproduct_id'); // El ID se genera automáticamente

      final response = await _client
          .from('tproduct')
          .insert(data)
          .select('tproduct_id')
          .single();

      return response['tproduct_id'] as int;
    } catch (e) {
      print('Error insertando producto: $e');
      throw Exception('Error al insertar producto: $e');
    }
  }

  /// Actualiza un producto existente
  static Future<int> updateProducto(Producto producto) async {
    try {
      if (producto.codigo == null) {
        throw Exception('El producto debe tener un código para actualizar');
      }

      final data = producto.toJson();
      data.remove('tproduct_id');
      data.remove('created_at');

      await _client
          .from('tproduct')
          .update(data)
          .eq('tproduct_id', producto.codigo!);

      return 1;
    } catch (e) {
      print('Error actualizando producto: $e');
      throw Exception('Error al actualizar producto: $e');
    }
  }

  /// Elimina (desactiva) un producto
  static Future<int> deleteProducto(int codigo) async {
    try {
      await _client
          .from('tproduct')
          .update({'active': false})
          .eq('tproduct_id', codigo);

      return 1;
    } catch (e) {
      print('Error eliminando producto: $e');
      throw Exception('Error al eliminar producto: $e');
    }
  }

  // ==================== INVENTARIO ====================

  /// Obtiene el inventario de una sede
  static Future<List<Producto>> getInventario({required int branchId}) async {
    try {
      final bid = branchId;
      final response = await _client
          .from('tinventory')
          .select('''
            quantity,
            tproduct:tproduct_id (
              tproduct_id,
              tcompany_id,
              barcode,
              name,
              description,
              image_url,
              sale_price,
              purchase_cost,
              expiry_date,
              active,
              created_at
            )
          ''')
          .eq('tbranch_id', bid);

      return (response as List).map((item) {
        final productData = item['tproduct'] as Map<String, dynamic>;
        final producto = Producto.fromJson(productData);
        producto.stockDisponible = item['quantity'] as int;
        return producto;
      }).toList();
    } catch (e) {
      print('Error obteniendo inventario: $e');
      throw Exception('Error al obtener inventario: $e');
    }
  }

  /// Obtiene todo el inventario de una compañía (todos los productos en todas las sucursales)
  /// Retorna un Map donde la clave es el productId y el valor es otro Map con branchId -> cantidad
  static Future<Map<int, Map<int, int>>> getInventarioByCompany({required int companyId}) async {
    try {
      final cid = companyId;
      
      // Estrategia: obtener productos de la compañía y luego su inventario
      // Paso 1: Obtener todos los productos de la compañía
      final productsResponse = await _client
          .from('tproduct')
          .select('tproduct_id')
          .eq('tcompany_id', cid)
          .eq('active', true);
      
      if (productsResponse.isEmpty) {
        return {}; // No hay productos para esta compañía
      }
      
      // Extraer los IDs de productos
      final productIds = <int>[];
      for (var item in productsResponse as List) {
        productIds.add(item['tproduct_id'] as int);
      }
      
      // Paso 2: Obtener el inventario para esos productos
      final inventoryResponse = await _client
          .from('tinventory')
          .select('tbranch_id, tproduct_id, quantity');
      
      // Organizamos los datos en un mapa: productId -> (branchId -> quantity)
      Map<int, Map<int, int>> inventario = {};
      
      for (var item in inventoryResponse as List) {
        final productId = item['tproduct_id'] as int;
        
        // Solo incluir si el producto pertenece a la compañía
        if (!productIds.contains(productId)) continue;
        
        final branchId = item['tbranch_id'] as int;
        final quantity = item['quantity'] as int;
        
        if (!inventario.containsKey(productId)) {
          inventario[productId] = {};
        }
        inventario[productId]![branchId] = quantity;
      }
      
      return inventario;
    } catch (e) {
      print('Error obteniendo inventario completo: $e');
      throw Exception('Error al obtener inventario completo: $e');
    }
  }

  /// Obtiene la cantidad en stock de un producto en una sede
  static Future<int> getStockProducto(int productId, {required int branchId}) async {
    try {
      final bid = branchId;
      final response = await _client
          .from('tinventory')
          .select('quantity')
          .eq('tbranch_id', bid)
          .eq('tproduct_id', productId)
          .maybeSingle();

      return response?['quantity'] as int? ?? 0;
    } catch (e) {
      print('Error obteniendo stock: $e');
      return 0;
    }
  }

  /// Actualiza el stock de un producto
  static Future<void> updateStock(int productId, int quantity, {required int branchId}) async {
    try {
      final bid = branchId;
      
      // Verificar si existe el registro
      final existing = await _client
          .from('tinventory')
          .select('tinventory_id')
          .eq('tbranch_id', bid)
          .eq('tproduct_id', productId)
          .maybeSingle();

      if (existing != null) {
        // Actualizar
        await _client
            .from('tinventory')
            .update({'quantity': quantity})
            .eq('tbranch_id', bid)
            .eq('tproduct_id', productId);
      } else {
        // Insertar nuevo registro
        await _client.from('tinventory').insert({
          'tbranch_id': bid,
          'tproduct_id': productId,
          'quantity': quantity,
        });
      }
    } catch (e) {
      print('Error actualizando stock: $e');
      throw Exception('Error al actualizar stock: $e');
    }
  }

  /// Aumenta el stock de un producto
  static Future<void> incrementStock(int productId, int cantidad, {required int branchId}) async {
    try {
      final currentStock = await getStockProducto(productId, branchId: branchId);
      await updateStock(productId, currentStock + cantidad, branchId: branchId);
    } catch (e) {
      print('Error incrementando stock: $e');
      throw Exception('Error al incrementar stock: $e');
    }
  }

  /// Disminuye el stock de un producto
  static Future<void> decrementStock(int productId, int cantidad, {required int branchId}) async {
    try {
      final currentStock = await getStockProducto(productId, branchId: branchId);
      final newStock = currentStock - cantidad;
      if (newStock < 0) {
        throw Exception('Stock insuficiente');
      }
      await updateStock(productId, newStock, branchId: branchId);
    } catch (e) {
      print('Error decrementando stock: $e');
      throw Exception('Error al decrementar stock: $e');
    }
  }

  // ==================== VENTAS ====================

  /// Inserta una nueva venta con sus items
  static Future<int> insertVenta(Venta venta, {required int branchId}) async {
    try {
      final bid = branchId;
      
      // VALIDAR STOCK ANTES DE INSERTAR LA VENTA
      if (venta.productosXCantidad != null && venta.productosXCantidad!.isNotEmpty) {
        final productosInsuficientes = <Map<String, dynamic>>[];
        
        for (var entry in venta.productosXCantidad!.entries) {
          final productId = entry.key;
          final cantidadSolicitada = entry.value;
          
          // Verificar stock disponible
          final stockActual = await getStockProducto(productId, branchId: bid);
          
          if (stockActual < cantidadSolicitada) {
            // Obtener el nombre del producto para el mensaje
            final producto = await getProductoByCodigo(productId);
            productosInsuficientes.add({
              'producto': producto?.nombre ?? 'Producto #$productId',
              'solicitado': cantidadSolicitada,
              'disponible': stockActual,
            });
          }
        }
        
        // Si hay productos sin stock suficiente, lanzar excepción con detalles
        if (productosInsuficientes.isNotEmpty) {
          final detalles = productosInsuficientes.map((p) => 
            '${p['producto']}: solicitado ${p['solicitado']}, disponible ${p['disponible']}'
          ).join('\n');
          throw Exception('Stock insuficiente:\n$detalles');
        }
      }
      
      // Insertar la venta (solo si hay stock suficiente)
      final ventaData = venta.toJson();
      ventaData['tbranch_id'] = bid;
      ventaData.remove('tsale_id');

      final saleResponse = await _client
          .from('tsale')
          .insert(ventaData)
          .select('tsale_id')
          .single();

      final saleId = saleResponse['tsale_id'] as int;

      // Insertar los items de la venta y decrementar stock
      if (venta.productosXCantidad != null && venta.productosXCantidad!.isNotEmpty) {
        final items = <Map<String, dynamic>>[];
        
        for (var entry in venta.productosXCantidad!.entries) {
          final productId = entry.key;
          final cantidad = entry.value;
          
          // Obtener el precio del producto
          final producto = await getProductoByCodigo(productId);
          if (producto != null) {
            items.add({
              'tsale_id': saleId,
              'tproduct_id': productId,
              'quantity': cantidad,
              'price_at_sale': producto.precioVenta,
            });

            // Decrementar el stock
            await decrementStock(productId, cantidad, branchId: bid);
          }
        }

        if (items.isNotEmpty) {
          await _client.from('tsale_item').insert(items);
        }
      }

      return saleId;
    } catch (e) {
      print('Error insertando venta: $e');
      rethrow; // Re-lanzar la excepción para que sea manejada por el llamador
    }
  }

  /// Obtiene todas las ventas activas
  static Future<List<Venta>> getVentas({required int branchId}) async {
    try {
      final bid = branchId;
      final response = await _client
          .from('tsale')
          .select()
          .eq('tbranch_id', bid)
          .eq('active', true)
          .order('sale_date', ascending: false);

      return (response as List).map((json) => Venta.fromJson(json)).toList();
    } catch (e) {
      print('Error obteniendo ventas: $e');
      throw Exception('Error al obtener ventas: $e');
    }
  }

  /// Obtiene los items de una venta específica
  static Future<Map<int, int>> getVentaItems(int saleId) async {
    try {
      final response = await _client
          .from('tsale_item')
          .select('tproduct_id, quantity')
          .eq('tsale_id', saleId);

      final Map<int, int> items = {};
      for (var item in response as List) {
        items[item['tproduct_id'] as int] = item['quantity'] as int;
      }
      return items;
    } catch (e) {
      print('Error obteniendo items de venta: $e');
      return {};
    }
  }

  /// Obtiene ventas dentro de un rango de fechas
  static Future<List<Venta>> getVentasByDateRange(
    DateTime startDate,
    DateTime endDate, {
    required int branchId,
  }) async {
    try {
      final bid = branchId;
      final response = await _client
          .from('tsale')
          .select()
          .eq('tbranch_id', bid)
          .eq('active', true)
          .gte('sale_date', startDate.toIso8601String())
          .lte('sale_date', endDate.toIso8601String())
          .order('sale_date', ascending: false);

      return (response as List).map((json) => Venta.fromJson(json)).toList();
    } catch (e) {
      print('Error obteniendo ventas por fecha: $e');
      throw Exception('Error al obtener ventas por fecha: $e');
    }
  }

  /// Elimina (desactiva) una venta
  static Future<int> deleteVenta(int saleId) async {
    try {
      await _client
          .from('tsale')
          .update({'active': false})
          .eq('tsale_id', saleId);

      return 1;
    } catch (e) {
      print('Error eliminando venta: $e');
      throw Exception('Error al eliminar venta: $e');
    }
  }

  // ==================== BÚSQUEDA ====================

  /// Busca productos por nombre
  static Future<List<Producto>> searchProductosByName(String query, {required int companyId}) async {
    try {
      final cid = companyId;
      final response = await _client
          .from('tproduct')
          .select()
          .eq('tcompany_id', cid)
          .eq('active', true)
          .ilike('name', '%$query%')
          .order('name');

      return (response as List).map((json) => Producto.fromJson(json)).toList();
    } catch (e) {
      print('Error buscando productos: $e');
      return [];
    }
  }

  // ==================== ESTADÍSTICAS ====================

  /// Obtiene el total de ventas en un período
  static Future<double> getTotalVentasPeriodo(
    DateTime startDate,
    DateTime endDate, {
    required int branchId,
  }) async {
    try {
      final ventas = await getVentasByDateRange(startDate, endDate, branchId: branchId);
      return ventas.fold(0.0, (sum, venta) => (sum as double) + venta.totalVenta);
    } catch (e) {
      print('Error calculando total de ventas: $e');
      return 0.0;
    }
  }

  /// Obtiene el total de ganancias en un período
  static Future<double> getTotalGananciasPeriodo(
    DateTime startDate,
    DateTime endDate, {
    required int branchId,
  }) async {
    try {
      final ventas = await getVentasByDateRange(startDate, endDate, branchId: branchId);
      return ventas.fold(0.0, (sum, venta) => (sum as double) + venta.ganancia);
    } catch (e) {
      print('Error calculando total de ganancias: $e');
      return 0.0;
    }
  }
}
