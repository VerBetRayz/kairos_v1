import 'package:kairosv1/models/producto.dart';

final class Almacen {
  int codigo;
  List<Producto> productos;
  List<String> vecinos;
  
  Almacen({
    required this.codigo,
    required this.productos, 
    required this.vecinos
  });

}