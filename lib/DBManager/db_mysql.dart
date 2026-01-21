import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:kairosv1/models/producto.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:kairosv1/models/venta.dart';

class DB {

  static Future<Database> _openDB() async {
  return openDatabase(
    join(await getDatabasesPath(), 'productos.db'),
    onCreate: (db, version) async {
      await db.execute('DROP TABLE IF EXISTS productos');
        await db.execute('''
          CREATE TABLE productos (
            codigo INTEGER PRIMARY KEY AUTOINCREMENT,
            codigoBarras TEXT,
            nombre TEXT NOT NULL,
            descripcion TEXT NOT NULL,
            imagenUrl TEXT,
            precioVenta REAL NOT NULL,
            costoCompra REAL NOT NULL,
            fechaExpiracion TEXT,
            stockDisponible INTEGER NOT NULL,
            activo INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE venta (
            idVenta INTEGER PRIMARY KEY AUTOINCREMENT,
            totalVenta REAL NOT NULL,
            ganancia REAL NOT NULL,
            fechaVenta TEXT NOT NULL,
            lugarVenta TEXT,
            activo INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE ventaProducto (
            idVenta INTEGER NOT NULL,
            idProducto INTEGER NOT NULL,
            cantidad INTEGER NOT NULL,
            FOREIGN KEY (idVenta) REFERENCES venta (idVenta),
            FOREIGN KEY (idProducto) REFERENCES productos (codigo),
            PRIMARY KEY (idVenta, idProducto)
          )
        ''');
    },
    onUpgrade: (db, oldVersion, newVersion) async {
      // Eliminar la base de datos existente si la versión cambia
      if (oldVersion < newVersion) {
        await db.execute('DROP TABLE IF EXISTS productos');
        await db.execute('''
          CREATE TABLE productos (
            codigo INTEGER PRIMARY KEY AUTOINCREMENT,
            codigoBarras TEXT,
            nombre TEXT NOT NULL,
            descripcion TEXT NOT NULL,
            imagenUrl TEXT,
            precioVenta REAL NOT NULL,
            costoCompra REAL NOT NULL,
            fechaExpiracion TEXT,
            stockDisponible INTEGER NOT NULL,
            activo INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE venta (
            idVenta INTEGER PRIMARY KEY AUTOINCREMENT,
            totalVenta REAL NOT NULL,
            ganancia REAL NOT NULL,
            fechaVenta TEXT NOT NULL,
            lugarVenta TEXT,
            activo INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE ventaProducto (
            idVenta INTEGER NOT NULL,
            idProducto INTEGER NOT NULL,
            cantidad INTEGER NOT NULL,
            FOREIGN KEY (idVenta) REFERENCES venta (idVenta),
            FOREIGN KEY (idProducto) REFERENCES productos (codigo),
            PRIMARY KEY (idVenta, idProducto)
          )
        ''');

      }
    },
    version: 1, // Incrementa la versión  //last 4
  );
}

  static Future<int> insertProducto(Producto producto) async {
    Database database = await _openDB();
    //print('Insertando producto con codigo: '+producto.codigo.toString());
    //print('Insertando producto con codigo de barras: ' + producto.codigoBarras!);
    int rowsUpdated = await database.insert(
      'productos', 
      producto.toMap()
    );
    //print('FILAS AAFECTADAS: ' + rowsUpdated.toString());
    return rowsUpdated;
  }
  static Future<int> delete(int codigo) async {
    Database database = await _openDB();
    return database.delete('productos', where: 'codigo =?', whereArgs: [codigo]);
  }
  static Future<int> update(Producto producto) async {
    //print(producto.codigoBarras.toString() + producto.nombre);
    Database database = await _openDB();
    int rowsUpdated = await database.update(
      'productos',
      producto.toMap(),
      where: 'codigo = ?',
      whereArgs: [producto.codigo],
    );
    //print('FILAS AAFECTADAS: ' + rowsUpdated.toString());
    return rowsUpdated;
  }
  static Future<List<Producto>> getAllProductos() async {
    Database database = await _openDB();
    final List<Map<String,dynamic>> productosMap = await database.query('productos');
    return List.generate(productosMap.length, 
      (i) => Producto(
        codigo: productosMap[i]['codigo'],
        codigoBarras: productosMap[i]['codigoBarras'],
        nombre: productosMap[i]['nombre'],
        descripcion: productosMap[i]['descripcion'],
        imagenUrl: productosMap[i]['imagenUrl'],
        precioVenta: productosMap[i]['precioVenta'],
        costoCompra: productosMap[i]['costoCompra'],
        fechaExpiracion: productosMap[i]['fechaExpiracion'] != null 
          ? DateTime.parse(productosMap[i]['fechaExpiracion']) 
          : null,
        stockDisponible: productosMap[i]['stockDisponible'],
        activo: productosMap[i]['activo'] == 1? true : false,
      ));
  }
  static Future<Producto> getProductoByIdProducto(int idProducto) async {
    Database database = await _openDB();
    final List<Map<String,dynamic>> productosMap = await database.rawQuery(
      'SELECT * FROM productos WHERE codigo = ?',[idProducto]
    );
    return (productosMap.isNotEmpty)
      ? Producto(
        codigo: productosMap[0]['codigo'],
        codigoBarras: productosMap[0]['codigoBarras'],
        nombre: productosMap[0]['nombre'],
        descripcion: productosMap[0]['descripcion'],
        imagenUrl: productosMap[0]['imagenUrl'],
        precioVenta: productosMap[0]['precioVenta'],
        costoCompra: productosMap[0]['costoCompra'],
        fechaExpiracion: productosMap[0]['fechaExpiracion'] != null 
          ? DateTime.parse(productosMap[0]['fechaExpiracion']) 
          : null,
        stockDisponible: productosMap[0]['stockDisponible'],
        activo: productosMap[0]['activo'] == 1? true : false,
      )
      :Producto(nombre: '-', descripcion: '-', precioVenta: -1, stockDisponible: -1, activo: false);
  }
  static Future<List<Producto>> getByBarCode(String barCode) async {
    Database database = await _openDB();
    final List<Map<String,dynamic>> productosMap = await database.query('productos');
    return List.generate(productosMap.length, 
      (i) => Producto(
        codigo: productosMap[i]['codigo'],
        codigoBarras: productosMap[i]['codigoBarras'],
        nombre: productosMap[i]['nombre'],
        descripcion: productosMap[i]['descripcion'],
        imagenUrl: productosMap[i]['imagenUrl'],
        precioVenta: productosMap[i]['precioVenta'],
        costoCompra: productosMap[i]['costoCompra'],
        fechaExpiracion: productosMap[i]['fechaExpiracion'] != null 
          ? DateTime.parse(productosMap[i]['fechaExpiracion']) 
          : null,
        stockDisponible: productosMap[i]['stockDisponible'],
        activo: productosMap[i]['activo'] == 1? true : false,
      ));
  }
  //For table venta
  static Future<int> insertVenta(Venta venta) async {
    Database database = await _openDB();
    int idVenta = await database.insert('venta',venta.toMap());
    return idVenta;
  }
  static Future<List<Venta>> getAllVentas() async {
    Database database = await _openDB();
    final List<Map<String,dynamic>> ventasMap = await database.query('venta');
    return List.generate(ventasMap.length,
      (i) {  
        return Venta(
          idVenta: ventasMap[i]['idVenta'],
          totalVenta: ventasMap[i]['totalVenta'],
          ganancia: ventasMap[i]['ganancia'],
          fechaVenta: DateTime.parse(ventasMap[i]['fechaVenta']),
          //lugarVenta: ventasMap[i]['lugarVenta'],
          activo: ventasMap[i]['activo'] == 1? true : false,
        );
      }
    );
  }
  //For table ventaProducto
  static Future<int> insertVentaProducto(int idVenta, MapEntry<int,int> productoXCantidad) async {
    Database database = await _openDB();
    int rowsUpdated = await database.insert(
      'ventaProducto', 
      {
        'idVenta' : idVenta,
        'idProducto' : productoXCantidad.key,
        'cantidad' : productoXCantidad.value,
      }
    );
    return rowsUpdated;
  }
  static Future<Map<int,int>> getProductosByIdVenta(int idVenta) async {
    Database database = await _openDB();
    final List<Map<String,dynamic>> productosVentaMap = await database.rawQuery(
      'SELECT idProducto, cantidad FROM ventaProducto WHERE idVenta = ?',[idVenta]
    );
    return { 
      for (Map<String,dynamic> producto in productosVentaMap) 
        producto['idProducto'] as int: producto['cantidad'] as int
    };
  }
  static Future<void> hardReset()async{
    Database database = await _openDB();
    await database.execute('DELETE FROM venta');
    await database.execute('DELETE FROM ventaProducto');
    await database.execute('DELETE FROM sqlite_sequence WHERE name="venta"');
  }
  static Future<void> exportDataToFile() async {
    
    String? selectedDirectory = await FilePicker.platform.getDirectoryPath();
    if (selectedDirectory != null) {
      Database database = await _openDB();
      // Obtener los datos de la tabla (por ejemplo, 'productos')
      List<Map<String, dynamic>> productos = await database.query('productos');
      // productos = productos.map((producto) {
      //   producto['imagenUrl'] = null;
      //   return producto;
      // }).toList();
      // for(var prod in productos){
      //   print(prod);
      // }
      // Convertir los datos a JSON
      String jsonString = jsonEncode(productos);

      String filePath = '$selectedDirectory/backup.json';
      File file = File(filePath);
      await file.writeAsString(jsonString);
      //print("✅ Archivo guardado en: $filePath");
    } 
    // else {
    //   print("❌ No se seleccionó ninguna carpeta.");
    // }
  }
  static Future<void> uploadDataFromFile() async {
    // Seleccionar el archivo JSON
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result != null) {
      Database database = await _openDB();
      File file = File(result.files.single.path!);
      String jsonString = await file.readAsString();
      // Convertir el JSON en una lista de mapas
      List<dynamic> jsonList = jsonDecode(jsonString);
      for (var item in jsonList) {
        Map<String, dynamic> producto = item as Map<String, dynamic>;
        await database.insert('productos',
          {
            'codigoBarras': producto['codigoBarras'],
            'nombre': producto['nombre'],
            'descripcion': producto['descripcion'],
            'imagenUrl': null,
            'precioVenta': producto['precioVenta'],
            'costoCompra': producto['costoCompra'],
            'fechaExpiracion': producto['fechaExpiracion'] != null
              ? DateTime.parse(producto['fechaExpiracion']).toIso8601String()
              : null,
            'stockDisponible': producto['stockDisponible'],
            'activo': producto['activo']
          }
        );
      }
      //print("✅ Datos importados exitosamente.");
    } 
    // else {
    //   print("❌ No se seleccionó ningún archivo.");
    // }
  }
}