import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kairosv1/providers/barcode_provider.dart';
import 'package:kairosv1/screens/inventario.dart';
import 'package:kairosv1/screens/screen_listado_venta.dart';
import 'package:kairosv1/screens/stats_view.dart';
import 'package:kairosv1/screens/profile_screen.dart';

class MainMenu extends StatefulWidget {
  const MainMenu({super.key});

  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> {
  int selectedIndex = 0;
  final List<Widget> screens = [
    ListadoVentaScreen(key: listadoVentaKey),
    InventarioView(key: inventarioKey),
    StatsView(),
    ProfileScreen(),
  ];
  @override
  Widget build(BuildContext context) {
    final barcodeProvider = context.watch<BarcodeProvider>();
    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: selectedIndex,
        selectedItemColor: Colors.orangeAccent,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        onTap: (value) async { 
          setState(() {
            selectedIndex = value;
          });
          if (value == 0) {
            await barcodeProvider.startScanner();
            // Recargar productos cuando vuelve a la pantalla de ventas
            listadoVentaKey.currentState?.cargarProductos();
          } else {
            await barcodeProvider.stopScanner();
          }
        },
        elevation: 0,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.shopping_cart_outlined),
            activeIcon: const Icon(Icons.shopping_cart_rounded),
            label: 'Venta'
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.store_mall_directory_outlined),
            activeIcon: const Icon(Icons.store_mall_directory_rounded),
            label: 'Inventario'
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.query_stats),
            activeIcon: const Icon(Icons.query_stats_rounded),
            label: 'Estadística'
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            activeIcon: const Icon(Icons.person),
            label: 'Perfil'
          ),
        ],
      ),
    );
  }
}