import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:kairosv1/models/producto.dart';
import 'package:kairosv1/models/venta.dart';
import 'package:kairosv1/providers/producto_provider.dart';
import 'package:kairosv1/providers/ventas_provider.dart';

class SellSummaryView extends StatefulWidget {
  final Venta venta;
  const SellSummaryView({
    super.key,
    required this.venta,
  });

  @override
  State<SellSummaryView> createState() => _SellSummaryViewState();
}

class _SellSummaryViewState extends State<SellSummaryView> {

  List<MapEntry<int,int>> listaProductosXCantidad = [];
  List<Producto> productos = [];
  double totalGanancia = 0;
  @override
  void initState() {
    final ventasProvider = context.read<VentasProvider>();
    getProductsXCantidad(ventasProvider);
    
    super.initState();
  }
  
  Future<void> getProductsXCantidad(VentasProvider ventasProvider) async {
    ventasProvider.idVentaActual = widget.venta.idVenta!;
    final productoProvider = context.read<ProductoProvider>();
    await ventasProvider.getProductosByIdVenta();
    List<Producto> productosAux = [];
    for(MapEntry<int,int> prodXCantidad in ventasProvider.productosXCantidad.entries){
      Producto? prod = await productoProvider.getProductoByIdProducto(prodXCantidad.key);
      if(prod != null) productosAux.add(prod);
    }
    setState(() {
      listaProductosXCantidad = ventasProvider.productosXCantidad.entries.toList();
      productos = productosAux;
    });
    double ganancia = 0;
    for(Producto prod in productos){
      ganancia += (prod.costoCompra! < 0)
        ? 0
        : (prod.precioVenta-prod.costoCompra!);
    }
    setState(() {
      totalGanancia = ganancia;
    });
  }

  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'PRODUCTOS VENDIDOS', 
          style: TextStyle(color: Color(0xFF1C4A47),fontWeight: FontWeight.bold,fontSize: 26.sp),
          textScaler: TextScaler.noScaling,
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            SizedBox(height: 20.h,),
            _buildTableHeader(),
            SizedBox(
              height: 680.h,
              child: ListView.builder(
                itemCount: listaProductosXCantidad.length,
                itemBuilder: (BuildContext context, int index) {
                  final MapEntry<int,int> productoXCantidad = listaProductosXCantidad[index];
                  totalGanancia += (productos[index].costoCompra! < 0)
                            ? 0
                            : (productos[index].precioVenta-productos[index].costoCompra!);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 2.0),
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(color: Color(0xFFB1D2DB))),
                      ),
                      child: ListTile(
                        leading: Container(
                          height: 40.h,
                          width: 40.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.rectangle,
                            color: Color(0xff007261),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            (index+1).toString(),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20.sp,
                              fontWeight: FontWeight.normal
                            ),
                            textScaler: TextScaler.noScaling,
                          ),
                        ),
                        title: _buildTableRow(
                          productos[index].nombre, 
                          productoXCantidad.value.toString(), 
                          (productos[index].costoCompra! < 0)
                            ? 0.toStringAsFixed(2)
                            : (productos[index].precioVenta-productos[index].costoCompra!).toStringAsFixed(2),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 20.h,),
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text('Ganancia total: S/.${totalGanancia.toStringAsFixed(2)}.', style: titleTableStyle(size: 36),textScaler: TextScaler.noScaling),
            ),
          ],
        ),
      )
    );
  }

  TextStyle titleTableStyle({required double size}){
    return TextStyle(color: Color(0xFF1C4A47),fontWeight: FontWeight.bold,fontSize: size.sp,);
  }
  TextStyle rowTableStyle(){
    return TextStyle(color: Color(0xFF1C4A47),fontWeight: FontWeight.normal,fontSize: 20.sp);
  }
  
  Widget _buildTableHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFB1D2DB))),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(width: 60.w,),
            Text('Nombre', style: titleTableStyle(size: 24),textScaler: TextScaler.noScaling),
            SizedBox(width: 50.w,),
            Text('Cantidad', style: titleTableStyle(size: 24),textScaler: TextScaler.noScaling),
            SizedBox(width: 20.w,),
            Text('Ganancia', style: titleTableStyle(size: 24),textScaler: TextScaler.noScaling)
          ],
        ),
      ),
    );
  }

  Widget _buildTableRow(String nombre, String cantidad, String ganancia) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(nombre, style: rowTableStyle(),textScaler: TextScaler.noScaling)),
          SizedBox(width: 80.w, child: Text(cantidad, style: rowTableStyle(),textAlign: TextAlign.end,textScaler: TextScaler.noScaling)),
          SizedBox(width: 135.w, child: Text(ganancia, style: rowTableStyle(),textAlign: TextAlign.end,textScaler: TextScaler.noScaling)),
          SizedBox(width: 15.w,),
        ],
      ),
    );
  }

}