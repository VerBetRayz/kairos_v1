import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:searchfield/searchfield.dart';
import 'package:kairosv1/DBManager/db_supabase.dart';
import 'package:kairosv1/models/producto.dart';
import 'package:kairosv1/models/venta.dart';
import 'package:kairosv1/providers/auth_provider.dart';
import 'package:kairosv1/providers/barcode_provider.dart';
import 'package:kairosv1/providers/producto_provider.dart';
import 'package:kairosv1/providers/ventas_provider.dart';
import 'package:kairosv1/widgets/boton_texto.dart';
import 'package:kairosv1/widgets/listado_productos_venta.dart';
import 'package:kairosv1/widgets/text_and_searchfield.dart';
import 'package:kairosv1/widgets/text_and_textboxfield.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:kairosv1/screens/inventario.dart';

class ListadoVentaScreen extends StatefulWidget {
  final MobileScannerController? controller;
  const ListadoVentaScreen({
    super.key,
    this.controller,
  });
  @override
  State<ListadoVentaScreen> createState() => _ListadoVentaScreenState();
}

// GlobalKey para acceder al estado desde fuera
final GlobalKey<_ListadoVentaScreenState> listadoVentaKey = GlobalKey<_ListadoVentaScreenState>();

class _ListadoVentaScreenState extends State<ListadoVentaScreen> {
  final GlobalKey screenKey = GlobalKey();
  final TextEditingController codigoBarrasController = TextEditingController();
  final TextEditingController nombreController = TextEditingController();
  final TextEditingController cantidadController = TextEditingController();
  final TextEditingController precioController = TextEditingController();
  // final MobileScannerController controller = MobileScannerController(
  //  detectionSpeed: DetectionSpeed.normal,
  //  detectionTimeoutMs: 1000,
  // );

  List<SearchFieldListItem<String>> listaDeCodigosBarras = [];
  List<SearchFieldListItem<String>> listadoDeNombres = [];
  List<Producto> productos = [];

  final player = AudioPlayer();

  @override
  void initState(){
    super.initState();
    cargarProductos();
    //widget.controller.start();
  }
  
  @override
  void dispose(){
    //widget.controller.stop();
    super.dispose();
  }

  void onDetect(BarcodeCapture barcodeCapture) async {
    //final context = screenKey.currentContext; 
    final List<Barcode> barcodes = barcodeCapture.barcodes;
    if (barcodes.isNotEmpty) {
      String codigo = barcodes.last.rawValue ?? "";
      if (codigo.isEmpty) return;
      print(codigo);
      if ( productos.where((prod)=> ((prod.codigoBarras!=null)?prod.codigoBarras:'!')==codigo).isEmpty ) {
          playFail();
          return;
      }
      actualizarNombreDesdeCodigoBarras(codigo);
      cantidadController.text = '1';
      codigoBarrasController.text = codigo;
      final productoProvider = Provider.of<ProductoProvider>(context, listen: false);
      agregarProducto(productoProvider);
      //FlutterBeep.beep();
      playBeep();
    }
  }

  void playBeep() async {
    await player.play(AssetSource('beep.mp3'));
  }
  void playFail() async {
    await player.play(AssetSource('fail.mp3'));
  }

  void cargarProductos() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final companyId = authProvider.companyId;
    final branchId = authProvider.branchId;
    
    if (companyId == null || branchId == null) {
      print('Error: Usuario no autenticado correctamente');
      return;
    }
    
    List<Producto> productosDB = await SupabaseDB.getProductosConStock(
      companyId: companyId,
      branchId: branchId,
    );
    setState(() {
      productos = productosDB;
      listaDeCodigosBarras = productos
        .where((prod) => prod.codigoBarras != null) // Filtrar productos con codigoBarras no nulo
        .map((prod) => SearchFieldListItem<String>(prod.codigoBarras!.toString()))
        .toList();
      listadoDeNombres = productos.map((prod) => SearchFieldListItem<String>(prod.nombre)).toList();
    });
  }

  void actualizarNombreDesdeCodigoBarras(String codigoBarras) {
    Producto? producto = productos.firstWhere((prod) => prod.codigoBarras.toString() == codigoBarras.toString());
    nombreController.text = producto.nombre;
    precioController.text = producto.precioVenta.toString();     //Verificar el caso de null
  }
  void actualizarCodigoBarrasDesdeNombre(String nombre) {
    Producto? producto = productos.firstWhere((prod) => prod.nombre == nombre.toString());
    codigoBarrasController.text = producto.codigoBarras!=null? producto.codigoBarras!:'-';     //Verificar el caso de null
    precioController.text = producto.precioVenta.toString();  
  }

  Future<void> agregarProducto(ProductoProvider productoProvider) async {
    if ( (listaDeCodigosBarras.contains(SearchFieldListItem<String>(codigoBarrasController.text)) || codigoBarrasController.text == '-') && 
          int.parse(cantidadController.text) > 0 ){
      Producto productoGuardar = (codigoBarrasController.text!='-')
        ? productos.where((producto) => producto.codigoBarras == codigoBarrasController.text).first
        : productos.where((producto) => producto.nombre == nombreController.text).first;
      productoProvider.agregarProducto(DetalleProducto(
        producto: productoGuardar,
        cantidad: int.parse(cantidadController.text), 
        subtotal: productoGuardar.precioVenta * int.parse(cantidadController.text)
        )
      );  //Llama al notify listeners
    }
  }

  @override
  Widget build(BuildContext context) {
    final productoProvider = context.watch<ProductoProvider>();     //Para agregar los productos a la lista
    final barcodeProvider = context.watch<BarcodeProvider>();
    final ventasProvider = context.watch<VentasProvider>();
    //barcodeProvider.startScanner();
    return SafeArea(
      //key: screenKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Nueva Venta',
                    style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold),
                    textScaler: TextScaler.noScaling,
                  ),
                  IconButton(
                    icon: Icon(Icons.refresh, size: 28.sp),
                    onPressed: () {
                      cargarProductos();
                    },
                    tooltip: 'Recargar productos',
                  ),
                ],
              ),
            ),
            Row(
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.55,
                  child: TextAndSearchField(
                    sugesstions: listaDeCodigosBarras,
                    tituloTxt: 'Código de barras del producto',
                    controller: codigoBarrasController,
                    onSuggestionTap: actualizarNombreDesdeCodigoBarras,
                  ),
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.4,
                  height: MediaQuery.of(context).size.height * 0.18,
                  child: MobileScanner(
                    controller: barcodeProvider.controller,
                    fit: BoxFit.cover,
                    onDetect: onDetect,
                  ),
                ),
              ],
            ),
            SizedBox(height: 5.h),
            TextAndSearchField(
              sugesstions: listadoDeNombres,
              tituloTxt: 'Nombre del producto',
              controller: nombreController,
              onSuggestionTap: actualizarCodigoBarrasDesdeNombre,
            ),
            SizedBox(height: 5.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: TextAndTextBoxField(
                    tituloTxt: 'Cantidad',
                    controller: cantidadController,
                    type: TextInputType.number,
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: TextAndTextBoxField(
                    tituloTxt: 'Precio',
                    controller: precioController,
                    type: TextInputType.number,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20.h),
            TextButtonCustom(
              functionOnPressed: () async {
                //controller.stop();
                //await barcodeProvider.stopScanner();
                agregarProducto(productoProvider);
                //540 print("Screen width: ${MediaQuery.of(context).size.width}");
                //960 print("Screen height: ${MediaQuery.of(context).size.height}");
              },
              text: 'AGREGAR PRODUCTO',
            ),
            SizedBox(height: 20.h),
            _Header(),
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.25,
              child: ListadoProductosVenta()
            ),
            SizedBox(height: 10.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 25.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'TOTAL: ${productoProvider.totalVenta.toStringAsFixed(2)}',
                    style: TextStyle(fontSize: 32.sp, fontWeight: FontWeight.bold),
                    textScaler: TextScaler.noScaling,
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      if(productoProvider.productos.isNotEmpty){
                        try {
                          final authProvider = Provider.of<AuthProvider>(context, listen: false);
                          final branchId = authProvider.branchId;
                          
                          if (branchId == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error: No se pudo obtener la información de la sucursal'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }
                          
                          double totalVenta = productoProvider.totalVenta;
                          double ganancia = productoProvider.ganancia;
                          final Venta venta = Venta(totalVenta: totalVenta, ganancia: ganancia, fechaVenta: DateTime.now(),activo: true); 
                          await ventasProvider.agregarVenta(venta, productoProvider.convertListToMap(), branchId: branchId);
                          await ventasProvider.getVentas(branchId: branchId);   //Actualice the list of sellings
                          
                          // Recargar inventario después de venta exitosa
                          inventarioKey.currentState?.cargarProductos();
                          
                          // Recargar productos de venta también
                          cargarProductos();
                          
                          productoProvider.resetProductos();
                          
                          // Mostrar mensaje de éxito
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Venta realizada con éxito'),
                                backgroundColor: Colors.green,
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        } catch (e) {
                          // Manejar error de stock insuficiente
                          final errorMsg = e.toString().replaceFirst('Exception: ', '');
                          if (context.mounted) {
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return AlertDialog(
                                  title: Row(
                                    children: [
                                      Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 32.sp),
                                      SizedBox(width: 10.w),
                                      Text('Error en la venta'),
                                    ],
                                  ),
                                  content: SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          errorMsg,
                                          style: TextStyle(fontSize: 16.sp),
                                        ),
                                      ],
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.of(context).pop(),
                                      child: Text('Entendido', style: TextStyle(fontSize: 16.sp)),
                                    ),
                                  ],
                                );
                              },
                            );
                          }
                        }
                      }
                      //await DB.exportDataToFile();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.lightBlue, // Fondo azul-celeste
                      padding: EdgeInsets.symmetric(horizontal: 30.w, vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r), // Bordes redondeados
                      ),
                    ),
                    child: Text(
                      'Vender',
                      style: TextStyle(
                        color: Colors.white, // Color del texto
                        fontSize: 20.sp,
                      ),
                      textScaler: TextScaler.noScaling,
                    ),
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

class _Header extends StatelessWidget {
  //const _Header({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Text(
              'DESCRIPCIÓN',
              style: TextStyle(fontSize: 22.sp,fontWeight: FontWeight.bold),
              textScaler: TextScaler.noScaling,
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Text(
              'CANTIDAD',
              style: TextStyle(fontSize: 22.sp,fontWeight: FontWeight.bold),
              textScaler: TextScaler.noScaling,
            ),
          ),
        ),
        Expanded(
            child: Text(
              'SUB-TOT',
              style: TextStyle(fontSize: 22.sp,fontWeight: FontWeight.bold),
              textScaler: TextScaler.noScaling,
            ),
        ),
      ],
    );
  }
}
