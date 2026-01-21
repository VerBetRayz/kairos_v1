import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class LineChartGraph extends StatefulWidget {
  const LineChartGraph({super.key});

  @override
  State<LineChartGraph> createState() => _LineChartGraphState();
}

class _LineChartGraphState extends State<LineChartGraph> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 250,
      child: LineChart(
        LineChartData(
          lineBarsData: [
            LineChartBarData(
              spots: [
                FlSpot(1, 3),
                FlSpot(2, 2),
                FlSpot(3, 5),
                FlSpot(4, 3.1),
                FlSpot(5, 4),
                FlSpot(6, 3),
                FlSpot(7, 4)
              ],
              isCurved: true,
              gradient: LinearGradient(colors: <Color>[
                const Color.fromARGB(255, 60, 8, 137),
                const Color.fromARGB(255, 18, 178, 50),
              ]),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: <Color>[
                    const Color.fromARGB(255, 60, 8, 137).withOpacity(0.3),
                    const Color.fromARGB(255, 18, 178, 50).withOpacity(0.2),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ],
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 1,
          ),
          titlesData: FlTitlesData(
            // Ocultar títulos del eje derecho y superior
            rightTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            // Personalizar títulos del eje X (días de la semana)
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  // Asignar los días de la semana a los valores del eje X
                  switch (value.toInt()) {
                    case 1:
                      return const Text('L');
                    case 2:
                      return const Text('M');
                    case 3:
                      return const Text('MI');
                    case 4:
                      return const Text('J');
                    case 5:
                      return const Text('V');
                    case 6:
                      return const Text('S');
                    case 7:
                      return const Text('D');
                    default:
                      return const Text('');
                  }
                },
                reservedSize: 30, // Espacio reservado para los títulos
                interval: 1,
              ),
            ),
            // Personalizar títulos del eje Y (izquierda)
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40, // Espacio reservado para los títulos
              ),
            ),
          ),
        ),
      ),
    );
  }
}