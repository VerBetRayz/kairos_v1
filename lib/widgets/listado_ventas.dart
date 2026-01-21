import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:kairosv1/models/venta.dart';
import 'package:kairosv1/providers/auth_provider.dart';
import 'package:kairosv1/providers/ventas_provider.dart';
import 'package:kairosv1/screens/sell_summary_view.dart';

class ListadoVentas extends StatefulWidget {
  const ListadoVentas({super.key});

  @override
  State<ListadoVentas> createState() => _ListadoVentasState();
}

class _ListadoVentasState extends State<ListadoVentas> {

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final ventasProvider = context.watch<VentasProvider>();
    final branchId = authProvider.branchId;
    
    if (branchId != null) {
      ventasProvider.getVentas(branchId: branchId);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: ListView.builder(
        itemCount: ventasProvider.ventas.length,
        itemBuilder: (BuildContext context, int index) {
          final Venta venta = ventasProvider.ventas[ventasProvider.ventas.length - index - 1];
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 2.0),
            child: ListTile(
              leading: Container(
                height: 80.h,
                width: 80.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.blueAccent,
                ),
                alignment: Alignment.center,
                child: Text(
                  venta.idVenta.toString(),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.normal
                  ),
                  //textScaler: TextScaler.noScaling
                ),
              ),
              title: Text(DateFormat('dd/MM/yyyy').format(venta.fechaVenta),textScaler: TextScaler.noScaling),
              subtitle: Text('+ ${venta.ganancia.toStringAsFixed(2)}',style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),textScaler: TextScaler.noScaling),
              onTap: () async {
                await Navigator.push(
                    context, 
                    MaterialPageRoute(builder: (context) => SellSummaryView(venta: venta,)),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
