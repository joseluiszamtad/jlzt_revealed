import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../database/db_helper.dart';
import '../../../models/registro_model.dart';

class AlbumViewModel {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String?> guardarAlbum({
    required String titulo,
    required String artista,
    required String descripcion,
  }) async {
    try {
      await _firestore.collection("albums").add({
        "titulo": titulo,
        "artista": artista,
        "descripcion": descripcion,
        "created_at": DateTime.now(),
      });
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> syncDesdeFirestore() async {
    try {
      final snapshot = await _firestore.collection("albums").get();

      for (var doc in snapshot.docs) {
        final data = doc.data();
        if (!data.containsKey("titulo")) continue;

        await DBHelper.insert(
          Registro(
            nombre: data["titulo"],
            artista: data["artista"] ?? "",
            genero: data["descripcion"] ?? "",
          ),
        );
      }

      print("✅ Sincronización completa Firestore → SQLite");
    } catch (e) {
      print("⚠️ Error al sincronizar: $e");
    }
  }

  /// ✅ Exportar respaldo a la carpeta Descargas (visible al usuario)
  Future<void> exportarRespaldoLocal(BuildContext context) async {
    try {
      // 1️⃣ Solicitar permisos de almacenamiento
      final status = await Permission.storage.request();
      if (!status.isGranted) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("Permiso denegado ❌"),
            content: const Text("No se concedió acceso al almacenamiento."),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cerrar"))
            ],
          ),
        );
        return;
      }

      // 2️⃣ Obtener los registros de la base local
      final registros = await DBHelper.getRegistros();

      final List<Map<String, dynamic>> data = registros.map((r) => {
            "nombre": r.nombre,
            "artista": r.artista,
            "genero": r.genero,
          }).toList();

      final jsonString = jsonEncode(data);

      // 3️⃣ Obtener ruta de Descargas
      final dir = await getDownloadsDirectory();
      if (dir == null) throw Exception("No se pudo acceder a la carpeta Descargas.");

      final file = File('${dir.path}/respaldo_albums.json');

      // 4️⃣ Guardar el archivo
      await file.writeAsString(jsonString);

      // 5️⃣ Mostrar confirmación
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Respaldo completado ✅"),
          content: Text("El archivo se guardó en:\n${file.path}"),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Aceptar")),
          ],
        ),
      );
    } catch (e) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Error ⚠️"),
          content: Text("Ocurrió un error al crear el respaldo:\n$e"),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cerrar")),
          ],
        ),
      );
    }
  }
}
