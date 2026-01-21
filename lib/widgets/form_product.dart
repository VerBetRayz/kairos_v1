import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;
import 'package:kairosv1/models/producto.dart';
import 'package:kairosv1/models/branch.dart';
import 'package:kairosv1/providers/barcode_provider.dart';
import 'package:kairosv1/providers/auth_provider.dart';
import 'package:kairosv1/widgets/text_and_date.dart';
import 'package:kairosv1/widgets/text_and_textboxfield.dart';
import 'package:kairosv1/DBManager/db_supabase.dart';

class FormProduct extends StatefulWidget {
  final TextEditingController nombreController;
  final TextEditingController codigoBarrasController;
  final TextEditingController precioController;
  final TextEditingController costoController;
  final TextEditingController stockController;
  final TextEditingController fechaController;
  final Producto? producto;
  final VoidCallback onDelete;
  final int? branchId;
  final List<Branch> branches;
  final Map<int, Map<int, int>>? inventarioPorBranch; // productId -> (branchId -> quantity)
  final Function(int branchId)? onBranchChanged;
  final Function(Producto producto)? onProductoExistente; // Callback cuando se encuentra un producto existente
  
  const FormProduct({
    super.key,
    required this.codigoBarrasController,
    required this.nombreController,
    required this.precioController,
    required this.costoController,
    required this.stockController,
    required this.fechaController,
    required this.onDelete,
    required this.branches,
    this.branchId,
    this.producto,
    this.inventarioPorBranch,
    this.onBranchChanged,
    this.onProductoExistente,
  });

  @override
  State<FormProduct> createState() => _FormProductState();
}

class _FormProductState extends State<FormProduct> {
  int? _selectedBranchId;

  // Función para hacer web scraping y obtener el nombre del producto
  Future<String?> _obtenerNombreProducto(String codigoBarras) async {
    try {
      final url = Uri.parse('https://go-upc.com/search?q=$codigoBarras');
      
      // Headers para evitar ser bloqueado como robot
      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
          'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,*/*;q=0.8',
          'Accept-Language': 'es-ES,es;q=0.9,en;q=0.8',
          'Accept-Encoding': 'gzip, deflate, br',
          'Connection': 'keep-alive',
          'Upgrade-Insecure-Requests': '1',
        },
      ).timeout(
        Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Tiempo de espera agotado');
        },
      );

      if (response.statusCode == 200) {
        // Parsear el HTML
        final document = html_parser.parse(response.body);
        
        // Buscar la etiqueta <h1 class="product-name">
        final productNameElement = document.querySelector('h1.product-name');
        
        if (productNameElement != null) {
          final nombreProducto = productNameElement.text.trim();
          if (nombreProducto.isNotEmpty) {
            return nombreProducto;
          }
        }
        
        // Si no se encuentra el elemento, el producto no existe
        return null;
      } else {
        print('Error en la petición: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error obteniendo nombre del producto: $e');
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    // Establecer branch por defecto
    _selectedBranchId = widget.branchId ?? (widget.branches.isNotEmpty ? widget.branches.first.id : null);
    
    if (widget.producto != null) {
      if(widget.producto!.codigoBarras != null){
        widget.codigoBarrasController.text = widget.producto!.codigoBarras!;  //SOlo se carga el 
      }
      widget.nombreController.text = widget.producto!.nombre;
      widget.costoController.text = (widget.producto!.costoCompra! >= 0)
        ? widget.producto!.costoCompra.toString()
        : '' ;
      widget.precioController.text = widget.producto!.precioVenta.toString();
      
      // Actualizar stock según la branch seleccionada
      _updateStockForSelectedBranch();
      
      if (widget.producto!.fechaExpiracion != null) {
        final DateFormat outputFormat = DateFormat('dd/MM/yyyy');
        //print('MOSTRANDO: '+ outputFormat.format(widget.producto!.fechaExpiracion!));
        widget.fechaController.text = outputFormat.format(widget.producto!.fechaExpiracion!);
      }
    }
  }

  void _updateStockForSelectedBranch() {
    if (widget.producto != null && _selectedBranchId != null && widget.inventarioPorBranch != null) {
      final productId = widget.producto!.codigo;
      if (productId != null && widget.inventarioPorBranch!.containsKey(productId)) {
        final stockPorBranch = widget.inventarioPorBranch![productId]!;
        final stock = stockPorBranch[_selectedBranchId] ?? 0;
        widget.stockController.text = stock.toString();
      } else {
        widget.stockController.text = '0';
      }
    }
  }

  void onDetect(BarcodeCapture barcodeCapture) async {
    //final context = screenKey.currentContext; 
    final List<Barcode> barcodes = barcodeCapture.barcodes;
    if (barcodes.isNotEmpty) {
      String codigo = barcodes.last.rawValue ?? "";
      if (codigo.isEmpty) return;
      print('Código escaneado: $codigo');
      widget.codigoBarrasController.text = codigo;
      
      // Si estamos en modo "Nuevo Producto" (widget.producto == null),
      // verificar si el producto ya existe en la base de datos
      if (widget.producto == null && widget.onProductoExistente != null) {
        try {
          final authProvider = Provider.of<AuthProvider>(context, listen: false);
          final companyId = authProvider.companyId!;
          
          // Buscar si ya existe un producto con este código de barras
          final productoExistente = await SupabaseDB.getProductoByBarcode(
            codigo,
            companyId: companyId,
          );
          
          if (productoExistente != null) {
            // El producto ya existe, notificar al padre
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.warning, color: Colors.white),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text('Este producto ya está registrado. Cambiando a modo edición...'),
                      ),
                    ],
                  ),
                  duration: Duration(seconds: 2),
                  backgroundColor: Colors.orange,
                ),
              );
              
              // Llamar al callback para cambiar a modo edición
              widget.onProductoExistente!(productoExistente);
            }
            return; // Salir de la función
          }
        } catch (e) {
          print('Error verificando producto existente: $e');
        }
      }
      
      // Solo hacer scraping si el campo de nombre está vacío
      if (widget.nombreController.text.isEmpty) {
        // Mostrar indicador de carga
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  SizedBox(width: 15),
                  Text('Buscando información del producto...'),
                ],
              ),
              duration: Duration(seconds: 2),
              backgroundColor: Colors.blue,
            ),
          );
        }
        
        // Hacer scraping
        final nombreProducto = await _obtenerNombreProducto(codigo);
        
        if (nombreProducto != null) {
          setState(() {
            widget.nombreController.text = nombreProducto;
          });
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.white),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text('Producto encontrado: $nombreProducto'),
                    ),
                  ],
                ),
                duration: Duration(seconds: 3),
                backgroundColor: Colors.green,
              ),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.white),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text('No se encontró información del producto en la base de datos online'),
                    ),
                  ],
                ),
                duration: Duration(seconds: 3),
                backgroundColor: Colors.orange,
              ),
            );
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final barcodeProvider = context.watch<BarcodeProvider>();
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextAndTextBoxField(
                tituloTxt: 'Codigo', 
                controller: widget.codigoBarrasController,
                type: TextInputType.number,
              ),
            ),
            (widget.producto!= null)
              ? Container(
                  width: 200.w,
                  height: 110.h,
                  padding: EdgeInsets.only(right: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: Icon(Icons.delete,size: 40,),onPressed: widget.onDelete,),
                      
                    ]
                  ),
                )
              : //SizedBox(width: 200.w,),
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
        TextAndTextBoxField(
          tituloTxt: 'Nombre', 
          controller: widget.nombreController,
          type: TextInputType.text,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: TextAndTextBoxField(
                tituloTxt: 'Costo de compra', 
                controller: widget.costoController,
                type: TextInputType.number,
              ),
            ),
            Expanded(
              child: TextAndTextBoxField(
                tituloTxt: 'Precio de venta', 
                controller: widget.precioController,
                type: TextInputType.number,
              ),
            ),
          ],
        ),
        // Divisor antes del campo de Local
        Padding(
          padding: EdgeInsets.symmetric(vertical: 15.h),
          child: Divider(
            color: Colors.grey[400],
            thickness: 1,
          ),
        ),
        // Campo de Local / Sucursal (selector)
        Container(
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey[400]!),
          ),
          child: Row(
            children: [
              Icon(
                Icons.store,
                color: Color(0xFF1C4A47),
                size: 24.sp,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Local / Sucursal',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    DropdownButton<int>(
                      value: _selectedBranchId,
                      isExpanded: true,
                      underline: SizedBox(),
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: Colors.grey[800],
                        fontWeight: FontWeight.bold,
                      ),
                      items: widget.branches.map((branch) {
                        return DropdownMenuItem<int>(
                          value: branch.id,
                          child: Text(branch.name),
                        );
                      }).toList(),
                      onChanged: (newBranchId) {
                        setState(() {
                          _selectedBranchId = newBranchId;
                          _updateStockForSelectedBranch();
                          if (widget.onBranchChanged != null && newBranchId != null) {
                            widget.onBranchChanged!(newBranchId);
                          }
                        });
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 15.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: TextAndTextBoxField(
                tituloTxt: 'Stock disponible', 
                controller: widget.stockController,
                type: TextInputType.number,
              ),
            ),
            Expanded(
              child: TextAndDateField(
                tituloTxt: 'Fecha de expiración', 
                controller: widget.fechaController,
              ),
            ),
          ],
        ),
      ],
    );
  }
}