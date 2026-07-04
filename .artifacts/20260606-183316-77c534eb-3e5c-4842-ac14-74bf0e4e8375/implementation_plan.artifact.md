# Implementación de Identificación de Plantas con Cámara

Este plan detalla los pasos para integrar la identificación de plantas utilizando una fotografía y un modelo de Google Teachable Machine (TensorFlow Lite).

## User Review Required

> [!IMPORTANT]
> Para que esta funcionalidad sea operativa, el usuario DEBE proporcionar los archivos `model.tflite` y `labels.txt` exportados desde Teachable Machine y colocarlos en la carpeta `assets/`.

- **Modelo TFLite**: Se asume que el modelo se llamará `model.tflite` y las etiquetas `labels.txt`.
- **Compatibilidad**: Se utilizará el paquete `tflite_v2` que es común para modelos de Teachable Machine en Flutter.

## Proposed Changes

### Dependencias y Configuración

#### [pubspec.yaml](file:///C:/Users/rovil/StudioProjects/florasana/pubspec.yaml)

- Agregar `image_picker` para capturar fotos.
- Agregar `tflite_v2` para la inferencia del modelo.
- Configurar la sección de `assets` para incluir el modelo y las etiquetas.

---

### Capa de Datos y Servicios

#### [database_helper.dart](file:///C:/Users/rovil/StudioProjects/florasana/lib/db/database_helper.dart)

- Agregar método `getPlantByName(String name)` para buscar la planta identificada en la base de datos local y mostrar sus detalles.

#### [NEW] [tflite_service.dart](file:///C:/Users/rovil/StudioProjects/florasana/lib/services/tflite_service.dart)

- Clase para cargar el modelo TFLite y realizar predicciones sobre imágenes.

---

### Interfaz de Usuario (UI)

#### [main.dart](file:///C:/Users/rovil/StudioProjects/florasana/lib/main.dart)

- Agregar una nueva tarjeta de menú en `HomeScreen` llamada "Identificar planta".
- Importar la nueva pantalla de identificación.

#### [NEW] [plant_id_screen.dart](file:///C:/Users/rovil/StudioProjects/florasana/lib/screens/plant_id_screen.dart)

- Pantalla con botones para "Tomar Foto" o "Elegir de Galería".
- Visualización de la imagen capturada.
- Botón para iniciar la identificación.
- Navegación a `PlantDetailScreen` si se encuentra una coincidencia.

---

## Verification Plan

### Automated Tests
No se incluyen tests automáticos por ahora, ya que dependen de la presencia física de los archivos del modelo.

### Manual Verification
1. **Compilación**: Verificar que el proyecto compile correctamente tras agregar las dependencias.
2. **Navegación**: Comprobar que el botón "Identificar planta" abre la nueva pantalla.
3. **Cámara/Galería**: Probar que se puede abrir la cámara y seleccionar una foto.
4. **Identificación (Simulada o Real)**:
   - Si los archivos `.tflite` están presentes, verificar que la identificación arroje un resultado.
   - Verificar que al identificar una planta (ej: "Boldo"), se abra la pantalla de detalle correspondiente.
