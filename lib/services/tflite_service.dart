import 'dart:io';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

class TfLiteService {
  static Interpreter? _interpreter;
  static List<String>? _labels;

  static Future<void> loadModel() async {
    try {
      _interpreter = await Interpreter.fromAsset('assets/model_unquant.tflite');
      final labelsData = await rootBundle.loadString('assets/labels.txt');
      _labels = labelsData.split('\n').where((s) => s.isNotEmpty).toList();
      print("Modelo de precisión cargado exitosamente");
    } catch (e) {
      print("Error cargando el modelo: $e");
    }
  }

  static Future<List<dynamic>?> runModelOnImage(File imageFile) async {
    if (_interpreter == null) await loadModel();
    if (_interpreter == null) return null;

    try {
      final imageBytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(imageBytes);
      if (image == null) return null;

      // REDIMENSIONADO MANUAL DE ALTA PRECISIÓN (224x224)
      img.Image resizedImage = img.copyResize(image, width: 224, height: 224);

      // PREPARACIÓN DE BUFFER [1, 224, 224, 3]
      var input = List.generate(
        1,
        (index) => List.generate(
          224,
          (index) => List.generate(
            224,
            (index) => List.filled(3, 0.0),
          ),
        ),
      );

      // NORMALIZACIÓN SEGÚN EL ESTÁNDAR DE TEACHABLE MACHINE
      for (var y = 0; y < 224; y++) {
        for (var x = 0; x < 224; x++) {
          var pixel = resizedImage.getPixel(x, y);
          // pixel.r, pixel.g, pixel.b están en el rango 0-255
          input[0][y][x][0] = (pixel.r / 127.5) - 1.0;
          input[0][y][x][1] = (pixel.g / 127.5) - 1.0;
          input[0][y][x][2] = (pixel.b / 127.5) - 1.0;
        }
      }

      // PREPARACIÓN DE SALIDA
      var output = List.filled(1 * _labels!.length, 0.0).reshape([1, _labels!.length]);

      // EJECUCIÓN
      _interpreter!.run(input, output);

      // BÚSQUEDA DEL MEJOR RESULTADO
      double maxScore = -1.0;
      int bestIndex = -1;
      for (var i = 0; i < _labels!.length; i++) {
        if (output[0][i] > maxScore) {
          maxScore = output[0][i];
          bestIndex = i;
        }
      }

      if (bestIndex != -1 && maxScore > 0.15) { // Bajamos el umbral para ser más sensibles
        return [
          {
            'label': _labels![bestIndex],
            'confidence': maxScore,
          }
        ];
      }
    } catch (e) {
      print("Error en la identificación: $e");
    }
    return [];
  }

  static void dispose() {
    _interpreter?.close();
    _interpreter = null;
  }
}
