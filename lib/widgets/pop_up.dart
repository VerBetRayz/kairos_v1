import 'package:flutter/material.dart';
import 'package:kairosv1/models/producto.dart';

class PopUpInfo extends StatelessWidget {
  final BuildContext context;
  final String imagenUrl;
  final Producto producto;
  const PopUpInfo({
    super.key,
    required this.context, 
    required this.imagenUrl,
    required this.producto, 
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Container(
          decoration: BoxDecoration(
            //color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,   //Minimo de tamaño requerido
            children: [
              Text(
                producto.nombre.toUpperCase(),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: Colors.grey[800],fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Image.network(
                imagenUrl,
                fit: BoxFit.cover,
                height: 200,
              ),
              SizedBox(height: 10),
              
              Text(
                producto.descripcion!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey[800]),
              ),
              SizedBox(height: 10),
              Text(
                'Precio de venta: ${producto.precioVenta}',
                textAlign: TextAlign.start,
                style: TextStyle(fontSize: 16, color: Colors.grey[800]),
              ),
              SizedBox(height: 10),
              Text(
                'Costo de compra: ${producto.costoCompra}',
                textAlign: TextAlign.start,
                style: TextStyle(fontSize: 16, color: Colors.grey[800]),
              ),
              SizedBox(height: 10),
              Text(
                'Stock disponible: ${producto.stockDisponible}',
                textAlign: TextAlign.start,
                style: TextStyle(fontSize: 16, color: Colors.grey[800]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}