import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

Future<String> saveProductImage(XFile pickedImage) async {
  final directory = await getApplicationDocumentsDirectory();
  final extension = path.extension(pickedImage.path).isEmpty
      ? '.jpg'
      : path.extension(pickedImage.path);
  final fileName = 'product_${DateTime.now().microsecondsSinceEpoch}$extension';
  final savedFile = File(path.join(directory.path, fileName));
  await File(pickedImage.path).copy(savedFile.path);
  return savedFile.path;
}
