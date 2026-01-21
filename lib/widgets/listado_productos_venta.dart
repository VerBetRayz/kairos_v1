import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kairosv1/providers/producto_provider.dart';
import 'package:kairosv1/widgets/pop_up.dart';


class ListadoProductosVenta extends StatefulWidget {
  const ListadoProductosVenta({super.key});

  @override
  State<ListadoProductosVenta> createState() => _ListadoProductosVentaState();
}

class _ListadoProductosVentaState extends State<ListadoProductosVenta> {

  @override
  Widget build(BuildContext context) {
    final productoProvider = context.watch<ProductoProvider>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ListView.builder(
        itemCount: productoProvider.productos.length,
        itemBuilder: (BuildContext context, int index) {
          final DetalleProducto detalleProducto = productoProvider.productos[index];
      
          return GestureDetector(    //Detecta click encima
            //VoidCallback que llama a la funcion de mostrar el pop up
            onTap: () {
              showDialog(
                context: context, 
                builder: (context) => PopUpInfo(
                  context: context, 
                  imagenUrl: 'https://img.freepik.com/vector-gratis/icono-rojo-frutas-manzana-frescas_24877-83537.jpg',
                  producto: detalleProducto.producto,
                )
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      detalleProducto.producto.nombre,
                      style: TextStyle(
                        fontSize: 16,
                        color: (detalleProducto.producto.stockDisponible != null && 
                                detalleProducto.cantidad > detalleProducto.producto.stockDisponible!)
                            ? Colors.red.shade900
                            : Colors.black,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      "x${detalleProducto.cantidad}",
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 16,
                        color: (detalleProducto.producto.stockDisponible != null && 
                                detalleProducto.cantidad > detalleProducto.producto.stockDisponible!)
                            ? Colors.red.shade900
                            : Colors.black,
                      ),
                    ),
                  ),
                  SizedBox(width: 14,),
                  Expanded(
                    child: Text(
                      "S/.${detalleProducto.subtotal.toStringAsFixed(2)}",
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 16, 
                        fontWeight: FontWeight.bold,
                        color: (detalleProducto.producto.stockDisponible != null && 
                                detalleProducto.cantidad > detalleProducto.producto.stockDisponible!)
                            ? Colors.red.shade900
                            : Colors.black,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.blueAccent),
                    onPressed: () => productoProvider.eliminarProducto(index,detalleProducto.cantidad),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
