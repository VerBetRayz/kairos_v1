import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:kairosv1/DBManager/db_supabase.dart';
import 'package:kairosv1/models/image_picker.dart';
import 'package:kairosv1/models/producto.dart';
import 'package:kairosv1/models/branch.dart';
import 'package:kairosv1/providers/auth_provider.dart';
import 'package:kairosv1/widgets/form_product.dart';
import 'package:kairosv1/widgets/save_cancel_button.dart';

class CrudWindow extends StatefulWidget {
  final Producto? producto;

  const CrudWindow({
    super.key,
    this.producto,
  });

  @override
  State<CrudWindow> createState() => _CrudWindowState();
}

class _CrudWindowState extends State<CrudWindow> {
  String? _selectedPath;
  File? _selectedImage;
  final TextEditingController nombreController = TextEditingController();
  final TextEditingController codigoBarrasController = TextEditingController();
  final TextEditingController precioController = TextEditingController();
  final TextEditingController stockController = TextEditingController();
  final TextEditingController fechaController = TextEditingController();
  final TextEditingController descripcionController = TextEditingController();
  final TextEditingController costoController = TextEditingController();
  
  List<Branch> _branches = [];
  Map<int, Map<int, int>> _inventarioPorBranch = {};
  int? _selectedBranchId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final companyId = authProvider.companyId!;
    final branchId = authProvider.branchId!;
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      // Cargar todas las sucursales de la compañía
      final branches = await SupabaseDB.getBranchesByCompany(companyId: companyId);
      
      // Si estamos editando un producto, cargar todo el inventario
      Map<int, Map<int, int>> inventario = {};
      if (widget.producto != null) {
        inventario = await SupabaseDB.getInventarioByCompany(companyId: companyId);
      }
      
      setState(() {
        _branches = branches;
        _inventarioPorBranch = inventario;
        _selectedBranchId = branchId;
        _isLoading = false;
      });
    } catch (e) {
      print('Error cargando datos: $e');
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar datos: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void guardarProductos() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final branchId = _selectedBranchId ?? authProvider.branchId!;
    final companyId = authProvider.companyId!;
    
    // Si estamos insertando un nuevo producto (widget.producto == null),
    // verificar si ya existe un producto con el mismo código de barras
    if (widget.producto == null && codigoBarrasController.text.isNotEmpty) {
      try {
        final productoExistente = await SupabaseDB.getProductoByBarcode(
          codigoBarrasController.text,
          companyId: companyId,
        );
        
        if (productoExistente != null) {
          // El producto ya existe, mostrar mensaje y no continuar
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.white),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Este producto ya está registrado: ${productoExistente.nombre}. '
                        'Ve a la pantalla de edición para modificarlo.',
                      ),
                    ),
                  ],
                ),
                duration: Duration(seconds: 4),
                backgroundColor: Colors.red,
                action: SnackBarAction(
                  label: 'Editar',
                  textColor: Colors.white,
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CrudWindow(producto: productoExistente),
                      ),
                    );
                  },
                ),
              ),
            );
          }
          return; // No continuar con el guardado
        }
      } catch (e) {
        print('Error verificando producto existente: $e');
      }
    }
    
    Producto nuevoProducto = Producto(
      codigo: (widget.producto!=null)
        ? widget.producto!.codigo:-1,    //Default codigo that will be ignored
      companyId: companyId,
      activo: true,
      nombre: nombreController.text,
      codigoBarras: (codigoBarrasController.text.isNotEmpty)
        ? codigoBarrasController.text 
        : null,
      costoCompra: (costoController.text.isNotEmpty && costoController.text != '')
        ? double.parse(costoController.text)
        : -1,               //Costo de compra unreal that will never be evaluated
      precioVenta: double.parse(precioController.text),
      stockDisponible: (stockController.text.isNotEmpty)
        ? int.parse(stockController.text)
        : 0,
      fechaExpiracion: fechaController.text.isNotEmpty
        ? DateTime.parse(formatDate(fechaController.text))
        : null,
      descripcion: '-',
      imagenUrl: (_selectedPath!=null)
        ?_selectedPath            //First try with new path
        :(widget.producto!=null)  //Else try with old path
          ?widget.producto!.imagenUrl
          :null                   //Else is null
    );

    try {
      int productId;
      if (widget.producto != null) {
        // Actualizar producto existente
        await SupabaseDB.updateProducto(nuevoProducto);
        productId = widget.producto!.codigo!;
        
        // Actualizar stock en tinventory
        await SupabaseDB.updateStock(
          productId,
          nuevoProducto.stockDisponible ?? 0,
          branchId: branchId,
        );
      } else {
        // Insertar nuevo producto
        productId = await SupabaseDB.insertProducto(nuevoProducto);
        
        // Insertar stock inicial en tinventory
        await SupabaseDB.updateStock(
          productId,
          nuevoProducto.stockDisponible ?? 0,
          branchId: branchId,
        );
      }
      
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      print('Error guardando producto: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar producto: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void eliminarProducto() async {
    final pageDialog = Navigator.of(context);
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Eliminar producto'),
          content: Text(
            'Estás a punto de eliminar el producto ${widget.producto!.nombre}. ¿Estás seguro?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Cierra el diálogo
              },
              child: Text('Cancelar', style: TextStyle(color: Colors.blueAccent)),
            ),
            TextButton(
              onPressed: () async {
                // Lógica para eliminar el producto
                final navigatorDialog = Navigator.of(context);
                await SupabaseDB.deleteProducto(widget.producto!.codigo!);
                navigatorDialog.pop(); // Cierra el dialogo
                pageDialog.pop(); // Regresa a la pantalla anterior
              },
              child: Text('Aceptar', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  String formatDate(String inputDate) {
    try {
      final DateFormat inputFormat = DateFormat('dd/MM/yyyy');
      final DateTime dateTime = inputFormat.parse(inputDate);
      final DateFormat outputFormat = DateFormat('yyyy-MM-dd');
      return outputFormat.format(dateTime);
    } catch (e) {
      //print('Error formateando la fecha: $e');
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 80,
        leading: Container(
          //color: Colors.red,
          margin: EdgeInsets.only(left: 30),
          child: IconButton(
            onPressed: (){
              Navigator.pop(context);
            }, 
            icon: Icon(Icons.arrow_back_ios,color: Color(0xFF1C4A47),)
          ),
        ),
        //backgroundColor: Colors.blueAccent,
        title: Text(
          (widget.producto!=null)?widget.producto!.nombre:'NUEVO PRODUCTO', 
          style: TextStyle(color: Color(0xFF1C4A47),fontWeight: FontWeight.bold,fontSize: 26.sp),  
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(  //Scrolleable
        child: Container(
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              FormProduct(
                codigoBarrasController: codigoBarrasController,
                nombreController: nombreController,
                costoController: costoController,
                precioController: precioController,
                stockController: stockController,
                fechaController: fechaController,
                producto: widget.producto,
                onDelete: eliminarProducto,
                branchId: _selectedBranchId,
                branches: _branches,
                inventarioPorBranch: _inventarioPorBranch,
                onBranchChanged: (branchId) {
                  setState(() {
                    _selectedBranchId = branchId;
                  });
                },
                onProductoExistente: (productoExistente) {
                  // Cerrar la ventana actual y abrir el modo edición con el producto existente
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CrudWindow(producto: productoExistente),
                    ),
                  );
                },
              ),
              SizedBox(height: 40,),
              GestureDetector(
                child: Container(
                  height: 300,
                  width: 400,
                  decoration: BoxDecoration(
                    shape: BoxShape.rectangle,
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.grey[200],
                  ),
                  child: (_selectedImage!=null || (widget.producto!=null && widget.producto!.imagenUrl!=null))
                    ? (_selectedImage!=null)
                      ?Image.file(_selectedImage!)
                      :Image.file(File(widget.producto!.imagenUrl!))
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'Seleccionar una imagen',
                            style: TextStyle(
                              color: Colors.black, 
                              fontSize: 28.sp,
                            ),
                            textScaler: TextScaler.noScaling,
                          ),
                          const Icon(Icons.upload),
                        ]
                    ),
                ),
                onTap: () => _pickImageFromGallery(),
              ),
              SizedBox(height: 30,),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.only(bottom: 30, top: 20),
        child: SaveCancelButton(
          onCancelar: () => Navigator.pop(context), 
          onGuardar:  guardarProductos,
        ),
      ),
    );
  }

  Future<void> _pickImageFromGallery() async {
    final ImagePathPicker imagePicker = ImagePathPicker();
    await imagePicker.pickAndSaveImage();
    //final returnedImage = await ImagePicker().pickImage(source: ImageSource.gallery);
    setState((){
      _selectedImage = File(imagePicker.pickedFile!.path);
      _selectedPath = imagePicker.imagePath!;
    });
  }

}