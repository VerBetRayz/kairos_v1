import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:searchfield/searchfield.dart';
import 'package:kairosv1/DBManager/db_supabase.dart';
import 'package:kairosv1/models/producto.dart';
import 'package:kairosv1/providers/auth_provider.dart';
import 'package:kairosv1/screens/crud_producto.dart';
import 'package:kairosv1/widgets/item_dashboard.dart';
import 'package:kairosv1/widgets/text_and_searchfield.dart';

class InventarioView extends StatefulWidget {
  const InventarioView({super.key,});
  @override
  State<InventarioView> createState() => _InventarioViewState();
}

// GlobalKey para acceder al estado desde fuera
final GlobalKey<_InventarioViewState> inventarioKey = GlobalKey<_InventarioViewState>();

class _InventarioViewState extends State<InventarioView> {
  
  final TextEditingController nombreController = TextEditingController();
  List<SearchFieldListItem<String>> listadoDeNombres = [];
  List<Producto> productos = [];
  List<Producto> productosFiltrados = [];
  @override
  void initState() {
    super.initState();
    cargarProductos();
    filtrarProductos('');
  }

  void cargarProductos() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final companyId = authProvider.companyId;
    final branchId = authProvider.branchId;
    
    if (companyId == null || branchId == null) {
      print('Error: Usuario no autenticado correctamente');
      return;
    }
    
    // Obtener todos los productos con su stock en una sola consulta optimizada
    List<Producto> productosDB = await SupabaseDB.getProductosConStock(
      companyId: companyId,
      branchId: branchId,
    );
    //List<Producto> productosDB = await SupabaseDB.getInventarioByCompany();
    
    setState(() {
      productos = productosDB;
      productosFiltrados = productos;
      listadoDeNombres = productos.map((prod) => SearchFieldListItem<String>(prod.nombre)).toList();
    });
  }

  void filtrarProductos(String nombre){
    setState(() {
      if (nombre.isEmpty) {
        productosFiltrados = productos;
      } else {
        productosFiltrados = productos
            .where((prod) => prod.nombre.toLowerCase().contains(nombre.toLowerCase()))
            .toList(); // Filtra por nombre
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: getBody()
    );
  }

  void agregarProducto() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CrudWindow()),
    );
    cargarProductos();
  }

  Widget getBody(){
    return Column(
      children: [
        Search(
          nombreController: nombreController,
          items: listadoDeNombres,
          onSuggestionTap: filtrarProductos,
          agregarProducto: agregarProducto,
          cargarProductos: cargarProductos,
        ),
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 30),
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: MediaQuery.of(context).size.width * 0.05,
              mainAxisSpacing: MediaQuery.of(context).size.height * 0.025,
              childAspectRatio: 0.9,
              children: productosFiltrados.map((prod) => ItemDashboard(
                title: prod.nombre, 
                imagenUrl: prod.imagenUrl, 
                background: Colors.orangeAccent, 
                onTap: () async {
                  await Navigator.push(
                    context, 
                    MaterialPageRoute(builder: (context) => CrudWindow(producto: prod,)),
                  );
                  cargarProductos();   //Para actualizar despues de hacer pop
                },
                hasCost: (prod.costoCompra!>0)?true:false,
              )).toList(),
            ),
          ),
        ),
      ],
    );
  }

}

class Search extends StatefulWidget {
  final TextEditingController nombreController;
  final List<SearchFieldListItem<String>> items;
  final Function(String)? onSuggestionTap;
  final VoidCallback agregarProducto;
  final VoidCallback cargarProductos;
  const Search({
    super.key,
    required this.nombreController,
    required this.items,
    required this.onSuggestionTap,
    required this.agregarProducto,
    required this.cargarProductos,
  });

  @override
  State<Search> createState() => _SearchState();
}

class _SearchState extends State<Search> {
  @override
  Widget build(BuildContext context) {
    return Container(
      //color: Colors.blue,
      padding: EdgeInsets.only(right: 20),
      child: Row(
        children: [
          Expanded(
            child: TextAndSearchField(
              tituloTxt: 'Nombre del producto', 
              sugesstions: widget.items, 
              controller: widget.nombreController,
              onSearchTextChanged: widget.onSuggestionTap,  
            )
          ),
          SizedBox(
            height: 115,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Row(
                  //mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: widget.agregarProducto,
                      icon: Icon(Icons.add),
                    ),
                    // TODO: Reimplementar importar/exportar con Supabase
                    // IconButton(
                    //   onPressed: () async {
                    //     await SupabaseDB.uploadDataFromFile();
                    //     widget.cargarProductos();
                    //   },
                    //   icon: Icon(Icons.file_open_sharp),
                    // ),
                    // Padding(
                    //   padding: const EdgeInsets.only(right: 10),
                    //   child: IconButton(
                    //     onPressed: () async => await SupabaseDB.exportDataToFile(),
                    //     icon: Icon(Icons.file_download),
                    //   ),
                    // ),
                  ],
                ),
              ],
            ),
          )
        ],
      )
    );
  }
}