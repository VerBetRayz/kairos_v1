import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:kairosv1/providers/ventas_provider.dart';
import 'package:kairosv1/widgets/listado_ventas.dart';

class StatsView extends StatelessWidget {
  const StatsView({super.key});

  @override
  Widget build(BuildContext context) {
    final ventasProvider = context.watch<VentasProvider>();
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(15),
              ),
              child: getContentOfSummary(context),
            ),
            SizedBox(height: 10,),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,     //Revisar
              childAspectRatio: 1.4,
              children: [
                _buildStatCard(
                  context,
                  title: 'Total de ventas',
                  value: 'S/. ${ventasProvider.totalDeVentas.toStringAsFixed(2)}',
                  icon: Icons.sell_rounded,
                  color: Colors.blueAccent,
                ),
                _buildStatCard(
                  context,
                  title: 'Total de ganancias',
                  value: 'S/. ${ventasProvider.totalDeGanancias.toStringAsFixed(2)}',
                  icon: Icons.attach_money_rounded,
                  color: Color(0xFF4CAF50),
                ),
              ],
            ),
            SizedBox(height: 10,),
            // Card(
            //   elevation: 4,
            //   shape: RoundedRectangleBorder(
            //     borderRadius: BorderRadius.circular(15)
            //   ),
            //   child: Padding(
            //     padding: const EdgeInsets.all(16.0),
            //     child: Column(
            //       crossAxisAlignment: CrossAxisAlignment.start,
            //       children: [
            //         Row(
            //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //           children: [
            //             Text(
            //               'Resumen de ventas y ganancias',
            //               style: TextStyle(
            //                 color: const Color.fromARGB(255, 60, 8, 137),
            //                 fontSize: 16.sp,
            //                 fontWeight: FontWeight.bold
            //               ),
            //             ),
            //             TextButton(
            //               onPressed: (){},
            //               child: Text(
            //                 'ÚLTIMOS 7 DÍAS',
            //                 style: TextStyle(
            //                   color: const Color.fromARGB(255, 18, 178, 50),
            //                   fontSize: 16.sp,
            //                   fontWeight: FontWeight.bold
            //                 ),
            //               ),
            //             ),
            //           ],
            //         ),
            //         SizedBox(height: 10,),
            //         LineChartGraph(), //Widget that generates line chart for sells and gains
            //       ],
            //     ),
            //   ),
            // ),
            SizedBox(height: 10,),
            Card(  //for list of sellings
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15)
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Ventas recientes',
                          style: TextStyle(
                            color: const Color.fromARGB(255, 60, 8, 137),
                            fontSize: 16,
                            fontWeight: FontWeight.bold
                          ),
                          textScaler: TextScaler.noScaling
                        ),
                        TextButton(
                          onPressed: (){},
                          child: Text(
                            'Ver todas',
                            style: TextStyle(
                              color: const Color.fromARGB(255, 18, 178, 50),
                              fontSize: 16,
                              fontWeight: FontWeight.bold
                            ),
                            textScaler: TextScaler.noScaling
                          ),
                        ),
                      ]
                    ),
                    SizedBox(height: 10,),
                    //AQUI NECESITO PONER MI LISTADO
                    SizedBox(
                      height: 400,
                      child: ListadoVentas(),
                    ),
                  ]
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget getContentOfSummary(BuildContext context){
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bienvenido de nuevo, Admin!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20.sp,
                fontWeight: FontWeight.bold
              ),
              textScaler: TextScaler.noScaling
            ),
            SizedBox(height: 8,),
            Text(
              'Aquí está un resumen de tus ventas',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.normal
              ),
              textScaler: TextScaler.noScaling
            ),
          ],
        ),
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white24,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.auto_graph_rounded,
            color: Colors.white,
            size: MediaQuery.of(context).size.width * 0.065,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(BuildContext context, {
    required String title, 
    required String value, 
    required IconData icon, 
    required Color color,
  })
  {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[color, color.withOpacity(0.7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -20.w,
              top: -20.h,
              child: Opacity(
                opacity: 0.3, 
                child: Icon(
                  icon, 
                  size: 100.h,
                  color: Colors.white,
                ),
              ),
            ),  //Makes the icons out of box
            Padding(
              padding: EdgeInsets.all(16.h),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, color: Colors.white, size: 30.h),
                  SizedBox(height: 10.h,),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.white70,
                    ),
                    textScaler: TextScaler.noScaling
                  ),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 30.sp,
                      color: Colors.white70,
                      fontWeight: FontWeight.bold,
                    ),
                    textScaler: TextScaler.noScaling
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

}