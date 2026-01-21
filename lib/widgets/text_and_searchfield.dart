import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:searchfield/searchfield.dart';

class TextAndSearchField extends StatelessWidget {
  
  final List<SearchFieldListItem<String>> sugesstions;    //Lista de sugerencias de los searchfields
  final String tituloTxt;
  final TextEditingController controller;
  final Function(String)? onSuggestionTap;      //Para sincronizar los campos de codigo, nombre y precio
  final Function(String)? onSearchTextChanged;
  const TextAndSearchField({
    super.key,
    required this.tituloTxt,
    required this.sugesstions,
    required this.controller,
    this.onSuggestionTap,
    this.onSearchTextChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      //width: double.infinity,
      //height: MediaQuery.of(context).size.height * verticalAlignment,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Text(
              tituloTxt, 
              style: TextStyle(
                fontSize: 27.sp,
                color: Colors.blueGrey,
                fontWeight: FontWeight.bold,
              ),
              textScaler: TextScaler.noScaling
            ),
          ),
          Container(
            margin: EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  blurRadius: 10,
                  offset: Offset(0, 5),
                )
              ],
            ),
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
              child: SearchField(
                controller: controller,
                //itemHeight: 20.h,
                hint: tituloTxt.split(' ')[0],   //Separa la primera palabra del string
                //maxSuggestionBoxHeight: 25.h,
                suggestionStyle: TextStyle(fontSize: 14.sp,),
                searchInputDecoration: SearchInputDecoration(
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.blueGrey.shade200,
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.blueGrey.shade300,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                suggestions: sugesstions,    //Enviado de parametro
                onSuggestionTap: (SearchFieldListItem<String> suggestion) {
                  // Llamar a la función proporcionada cuando se selecciona una sugerencia
                  if (onSuggestionTap != null) {
                    onSuggestionTap!(suggestion.searchKey);
                  }
                },
                onSearchTextChanged: (text) {
                  // Aquí puedes filtrar las sugerencias en tiempo real
                  if (onSearchTextChanged != null) {
                    onSearchTextChanged!(text);
                  }
                  return sugesstions
                      .where((suggestion) => suggestion.searchKey
                          .toLowerCase()
                          .contains(text.toLowerCase()))
                      .toList(); // Filtra las sugerencias
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}