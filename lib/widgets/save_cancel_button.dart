import 'package:flutter/material.dart';

class SaveCancelButton extends StatelessWidget {
  final VoidCallback onGuardar;
  final VoidCallback onCancelar;

  const SaveCancelButton({
    super.key,
    required this.onGuardar,
    required this.onCancelar,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center, // Alinea los botones a la derecha
      children: [
        // Botón de Cancelar
        TextButton(
          onPressed: onCancelar,
          style: TextButton.styleFrom(
            padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
            side: BorderSide(color: Colors.blueAccent, width: 1), // Borde delineado
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8), // Bordes redondeados
            ),
          ),
          child: Text(
            'Cancelar',
            style: TextStyle(
              color: Colors.blueAccent, // Color del texto
              fontSize: 20,
            ),
            textScaler: TextScaler.noScaling,
          ),
        ),
        SizedBox(width: 20), // Espacio entre los botones
        // Botón de Guardar
        ElevatedButton(
          onPressed: onGuardar,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.lightBlue, // Fondo azul-celeste
            padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8), // Bordes redondeados
            ),
          ),
          child: Text(
            'Guardar',
            style: TextStyle(
              color: Colors.white, // Color del texto
              fontSize: 20,
            ),
            textScaler: TextScaler.noScaling,
          ),
        ),
      ],
    );
  }
}