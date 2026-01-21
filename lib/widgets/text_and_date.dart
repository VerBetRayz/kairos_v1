import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class TextAndDateField extends StatelessWidget {
  final String tituloTxt;
  final TextEditingController controller;

  const TextAndDateField({
    super.key,
    required this.tituloTxt,
    required this.controller,
  });

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      // Formatear la fecha como desees (por ejemplo, 'yyyy-MM-dd')
      controller.text = DateFormat('dd/MM/yyyy').format(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
            textScaler: TextScaler.noScaling,
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
            child: TextField(
              controller: controller,
              readOnly: true, // Evita que el usuario escriba manualmente
              decoration: InputDecoration(
                hintText: "Seleccione ${tituloTxt.toLowerCase()}",
                contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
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
                suffixIcon: IconButton(
                  icon: Icon(Icons.calendar_today, color: Colors.blueGrey),
                  onPressed: () => _selectDate(context),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}