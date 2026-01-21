import 'package:flutter/material.dart';
import 'package:kairosv1/DBManager/db_supabase.dart';
import 'package:kairosv1/models/venta.dart';

class VentasProvider extends ChangeNotifier{
  
  List<Venta> ventas = [];
  int idVentaActual = 0;
  Map<int,int> productosXCantidad = {};    // It will fills according to idVentaActual
  double totalDeVentas = 0.0;
  double totalDeGanancias = 0.0;

  Future<void> getVentas({required int branchId}) async {
    double totalVentas = 0.0;
    double totalGanancias = 0.0;
    ventas = await SupabaseDB.getVentas(branchId: branchId);
    for(Venta venta in ventas) {
      totalVentas += venta.totalVenta;
      totalGanancias += venta.ganancia;
    }
    totalDeVentas = totalVentas;
    totalDeGanancias = totalGanancias;
    notifyListeners();
  }
  
  Future<void> getProductosByIdVenta() async {
    productosXCantidad = await SupabaseDB.getVentaItems(idVentaActual);
  }

  Future<void> agregarVenta(Venta venta, Map<int,int> productosXCantidad, {required int branchId}) async {
    venta.productosXCantidad = productosXCantidad;
    int idVenta = await SupabaseDB.insertVenta(venta, branchId: branchId);
    venta.idVenta = idVenta;
    ventas.add(venta);
    totalDeVentas += venta.totalVenta;
    totalDeGanancias += venta.ganancia;
    notifyListeners();              //Para actualizar todos los watch
  }
  
  void resetVentas() {
    ventas.clear();
    notifyListeners();
  }
}
