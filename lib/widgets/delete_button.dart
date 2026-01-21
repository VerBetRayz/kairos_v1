import 'package:flutter/material.dart';

class DeleteButton extends StatelessWidget {
  final VoidCallback onEliminar;

  const DeleteButton({
    super.key,
    required this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.delete), 
      onPressed: onEliminar,
    );
  }
}