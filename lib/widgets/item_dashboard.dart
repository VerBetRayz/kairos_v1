import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ItemDashboard extends StatelessWidget {
  
  final String title;
  //final IconData iconData;
  final String? imagenUrl;
  final Color background;
  final VoidCallback? onTap;
  final bool hasCost;

  const ItemDashboard({
    super.key,
    required this.title,
    required this.imagenUrl,
    required this.background,
    required this.onTap,
    required this.hasCost,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              offset: const Offset(0, 5),
              color: Theme.of(context).primaryColor.withOpacity(.2),
              spreadRadius: 2,
              blurRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            (imagenUrl != null)
              ? Container(
                  height: 100,
                  width: 200,
                  child: Image.file(File(imagenUrl!))
                )
              : Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: background,
                    shape: BoxShape.circle
                  ),
                  child: Icon(CupertinoIcons.bag,color: Colors.white),
                ),
            const SizedBox(height: 8,),
            SizedBox(
              child: Text(
                title, 
                overflow: TextOverflow.ellipsis, // Agrega "..."
                maxLines: 3, // Máximo una línea
                textScaler: TextScaler.noScaling , 
                style: TextStyle(fontSize: 16.sp,fontWeight: FontWeight.w500, color: (hasCost)? Colors.black : Colors.redAccent), 
                textAlign: TextAlign.center,
              )
            ),
          ]
        )
      ),
    );
  }
}