import 'package:flutter/material.dart';

class TextButtonCustom extends StatelessWidget {
  final VoidCallback functionOnPressed;
  final String text;
  const TextButtonCustom({
    super.key, 
    required this.functionOnPressed, 
    required this.text
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: functionOnPressed, 
      child: Container(
        decoration: BoxDecoration(
          color: Color(0xFF1C4A47),
          borderRadius: BorderRadius.circular(20)
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 10),
          child: Text(
            text, style: TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
            textScaler: TextScaler.noScaling,
          ),
        ),
      ),
    );
  }
}