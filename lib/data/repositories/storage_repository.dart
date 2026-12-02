import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

/// Sube imágenes de productos a Firebase Storage y devuelve su URL de descarga.
class StorageRepository {
  static const _collection = 'products';
  static const _maxBytes = 5 * 1024 * 1024;

  bool get firebaseDisponible => Firebase.apps.isNotEmpty;

  Future<String> subirImagenProducto(XFile archivo) async {
    if (!firebaseDisponible) {
      throw StateError('Firebase no está inicializado.');
    }

    final bytes = await archivo.readAsBytes();
    if (bytes.isEmpty) {
      throw StateError('La imagen seleccionada está vacía.');
    }
    if (bytes.lengthInBytes > _maxBytes) {
      throw StateError('La imagen supera el límite de 5 MB.');
    }

    final nombreSeguro = archivo.name.replaceAll(
      RegExp(r'[^A-Za-z0-9._-]'),
      '_',
    );
    final ruta =
        '$_collection/${DateTime.now().millisecondsSinceEpoch}_$nombreSeguro';
    final ref = FirebaseStorage.instance.ref(ruta);

    await ref.putData(
      bytes,
      SettableMetadata(
        contentType: archivo.mimeType ?? _mimePorExtension(nombreSeguro),
      ),
    );

    return ref.getDownloadURL();
  }

  String _mimePorExtension(String nombre) {
    final lower = nombre.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.gif')) return 'image/gif';
    return 'image/jpeg';
  }
}
