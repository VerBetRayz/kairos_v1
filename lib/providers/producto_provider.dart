import 'package:flutter/material.dart';
import 'package:kairosv1/DBManager/db_supabase.dart';
import 'package:kairosv1/models/producto.dart';

class ProductoProvider extends ChangeNotifier{
  
  List<DetalleProducto> productos = [];
  double totalVenta = 0;
  double ganancia = 0;

  Future<void> agregarProducto(DetalleProducto detalleProducto) async {
    Iterable<DetalleProducto> detallesRepetidos = productos.where(
      (detalle) => detalle.producto.codigo == detalleProducto.producto.codigo
    );
    int indexRepetido;
    if(detallesRepetidos.isNotEmpty) {
      indexRepetido = productos.indexOf(
        detallesRepetidos.first
      );
    } else {
      indexRepetido = -1;
    }
    //print('Index repetido: ' + indexRepetido.toString());
    if (indexRepetido != -1) {
      //se debe aumentar en el detalle de indexRepetidos
      productos[indexRepetido].cantidad += detalleProducto.cantidad;
      productos[indexRepetido].subtotal += detalleProducto.subtotal;
    } else {
      productos.add(detalleProducto);
    }
    totalVenta += detalleProducto.subtotal;
    ganancia += (detalleProducto.producto.costoCompra! >= 0)
      ? (detalleProducto.producto.precioVenta - detalleProducto.producto.costoCompra!)*detalleProducto.cantidad
      : 0 ;
    //print(totalVenta);
    //print(ganancia);
    notifyListeners();           //Para actualizar todos los watch
  }
  Future<void> eliminarProducto(int index,int cantidad) async {
    totalVenta -= productos[index].subtotal;
    ganancia -= (productos[index].producto.costoCompra != null)
      ? (productos[index].producto.precioVenta - productos[index].producto.costoCompra!) * cantidad
      : 0 ;
    productos.removeAt(index);
    notifyListeners();           //Para actualizar todos los watch
  }
  Future<void> resetProductos() async {
    productos.clear();
    totalVenta = 0;
    ganancia = 0;
    notifyListeners();
  }

  Future<Producto?> getProductoByIdProducto(int idProducto) async {
    return await SupabaseDB.getProductoByCodigo(idProducto);
  }

  Map<int, int> convertListToMap() {
    return {
      for (DetalleProducto detalle in productos) 
        if (detalle.producto.codigo != null) // Verifica que el código no sea nulo
          detalle.producto.codigo! : detalle.cantidad
    };
  }
}

class DetalleProducto {
  Producto producto;
  int cantidad;
  double subtotal;
  DetalleProducto({required this.producto, required this.cantidad , required this.subtotal });
}