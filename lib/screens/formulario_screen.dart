import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/registro_model.dart';
import '../screens/viewmodel/album_viewmodel.dart';

class FormularioScreen extends StatefulWidget {
  const FormularioScreen({super.key});

  @override
  State<FormularioScreen> createState() => _FormularioScreenState();
}

class _FormularioScreenState extends State<FormularioScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _artistaController = TextEditingController();
  final TextEditingController _generoController = TextEditingController();

  final AlbumViewModel albumVM = AlbumViewModel();

  List<Registro> _registros = [];
  Registro? _registroEditando;

  @override
  void initState() {
    super.initState();
    _cargarRegistros();
    albumVM.syncDesdeFirestore(); // 👈 Sincroniza Firestore → SQLite al iniciar
  }

  Future<void> _cargarRegistros() async {
    final data = await DBHelper.getRegistros();
    setState(() => _registros = data);
  }

  Future<void> _guardarRegistro() async {
    if (_formKey.currentState!.validate()) {
      final nombre = _nombreController.text.trim();
      final artista = _artistaController.text.trim();
      final genero = _generoController.text.trim();

      if (_registroEditando == null) {
        await DBHelper.insert(
          Registro(nombre: nombre, artista: artista, genero: genero),
        );

        final error = await albumVM.guardarAlbum(
          titulo: nombre,
          artista: artista,
          descripcion: genero,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error != null
                ? "Error al guardar en Firestore: $error"
                : 'Álbum agregado y sincronizado ✅'),
          ),
        );
      } else {
        await DBHelper.updateRegistro(
          Registro(
            id: _registroEditando!.id,
            nombre: nombre,
            artista: artista,
            genero: genero,
          ),
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registro actualizado ✅')),
        );

        _registroEditando = null;
      }

      _nombreController.clear();
      _artistaController.clear();
      _generoController.clear();

      await _cargarRegistros();
    }
  }

  Future<void> _editarRegistro(Registro registro) async {
    setState(() {
      _registroEditando = registro;
      _nombreController.text = registro.nombre;
      _artistaController.text = registro.artista;
      _generoController.text = registro.genero;
    });
  }

  Future<void> _eliminarRegistro(int id) async {
    await DBHelper.deleteRegistro(id);
    await _cargarRegistros();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Registro eliminado 🗑️')),
    );
  }

  /// ✅ Exportar respaldo JSON (llama al método del ViewModel)
  Future<void> _exportarRespaldo() async {
    await albumVM.exportarRespaldoLocal(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Formulario - Disquera"),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.backup),
            tooltip: 'Exportar respaldo JSON',
            onPressed: _exportarRespaldo,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nombreController,
                    decoration:
                        const InputDecoration(labelText: "Nombre del Álbum"),
                    validator: (value) =>
                        value!.isEmpty ? "Campo obligatorio" : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _artistaController,
                    decoration: const InputDecoration(labelText: "Artista"),
                    validator: (value) =>
                        value!.isEmpty ? "Campo obligatorio" : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _generoController,
                    decoration:
                        const InputDecoration(labelText: "Género Musical"),
                    validator: (value) =>
                        value!.isEmpty ? "Campo obligatorio" : null,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _guardarRegistro,
                    child: Text(
                        _registroEditando == null ? "Agregar" : "Actualizar"),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: _registros.length,
                itemBuilder: (context, index) {
                  final item = _registros[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      title: Text(item.nombre),
                      subtitle: Text(
                          "Artista: ${item.artista} | Género: ${item.genero}"),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => _editarRegistro(item),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _eliminarRegistro(item.id!),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
