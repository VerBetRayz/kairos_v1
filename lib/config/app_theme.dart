import 'package:flutter/material.dart';

//const Color _customColor = Color.fromARGB(0, 183, 6, 41);

const List<Color> _colorThemes = [
  Colors.blue,
  Colors.green,
  Colors.yellow,
  Colors.orange,
  Colors.purple,
  Colors.pink,
  Colors.teal,
  Colors.deepOrange,
  Colors.indigo,
  Colors.deepPurple,
  Colors.brown,
  Colors.grey,
  Colors.blueGrey,
  Colors.amber,
  Colors.cyan
];

class AppTheme{
  final int selectedColor;
  AppTheme({this.selectedColor=0})
    :assert(selectedColor>=0 && selectedColor<_colorThemes.length, 'El numero debe ser de 0 a ${_colorThemes.length-1}');
  ThemeData theme(){  //Metodo de la clase AppTheme
    return ThemeData(
      colorSchemeSeed: _colorThemes[selectedColor],
      //brightness: Brightness.dark
    );
  }
}