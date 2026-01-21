import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class ImagePathPicker {

  XFile? pickedFile;
  String? imagePath; 

  Future<void> pickAndSaveImage() async {
    final picker = ImagePicker();
    pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      // Obtener el directorio de la aplicación
      final directory = await getApplicationDocumentsDirectory();
      final fileName = DateTime.now().millisecondsSinceEpoch.toString();
      imagePath = '${directory.path}/$fileName.png';

      // Guardar la imagen en el sistema de archivos
      final File newImage = File(pickedFile!.path);
      await newImage.copy(imagePath!);
      // Retornar la ruta del archivo
    }
  }

}