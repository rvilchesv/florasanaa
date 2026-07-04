import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/tflite_service.dart';
import '../db/database_helper.dart';
import '../models/models.dart';
import '../main.dart'; // Para acceder a PlantDetailScreen si está allí, o mejor moverlo

class PlantIdScreen extends StatefulWidget {
  final UserProfile profile;
  const PlantIdScreen({super.key, required this.profile});

  @override
  State<PlantIdScreen> createState() => _PlantIdScreenState();
}

class _PlantIdScreenState extends State<PlantIdScreen> {
  File? _image;
  bool _loading = false;
  String _result = "";
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadModel();
  }

  Future<void> _loadModel() async {
    await TfLiteService.loadModel();
  }

  @override
  void dispose() {
    TfLiteService.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(source: source);
      if (pickedFile != null) {
        setState(() {
          _image = File(pickedFile.path);
          _loading = true;
          _result = "";
        });
        _identifyPlant();
      }
    } catch (e) {
      debugPrint('Error seleccionando imagen: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al seleccionar imagen: $e')),
        );
      }
    }
  }

  Future<void> _identifyPlant() async {
    if (_image == null) return;

    final results = await TfLiteService.runModelOnImage(_image!);
    if (results != null && results.isNotEmpty) {
      // El resultado suele ser [{confidence: 0.99, index: 0, label: "0 ALOE"}]
      final String labelWithIndex = results[0]['label'];
      // Extraer solo el nombre (después del índice)
      final parts = labelWithIndex.split(' ');
      final plantName = parts.length > 1 ? parts.sublist(1).join(' ') : labelWithIndex;

      final plant = await DatabaseHelper.instance.getPlantByName(plantName);

      if (mounted) {
        setState(() {
          _loading = false;
          _result = plantName;
        });

        if (plant != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PlantDetailScreen(plant: plant),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Planta "$plantName" identificada pero no encontrada en el catálogo local.')),
          );
        }
      }
    } else {
      if (mounted) {
        setState(() {
          _loading = false;
          _result = "No se pudo identificar la planta";
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F7F0),
      appBar: AppBar(
        title: const Text('Identificar Planta'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: 300,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFC8E6C9)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: _image != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.file(_image!, fit: BoxFit.cover),
                    )
                  : const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt_outlined, size: 64, color: Color(0xFF2D5A27)),
                          SizedBox(height: 16),
                          Text(
                            'Toma una foto para identificar',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 32),
            if (_loading)
              const CircularProgressIndicator()
            else if (_result.isNotEmpty)
              Text(
                'Resultado: $_result',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D5A27),
                ),
              ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Cámara'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Galería'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF2D5A27),
                      side: const BorderSide(color: Color(0xFF2D5A27)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Asegúrate de que la planta esté bien iluminada y centrada para mejores resultados.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
