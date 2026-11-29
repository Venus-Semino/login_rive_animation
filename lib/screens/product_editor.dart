import 'package:flutter/material.dart';

import '../models/catalog.dart';
import '../services/api_service.dart';
import '../widgets/ambient_background.dart';

class ProductEditor extends StatefulWidget {
  const ProductEditor({super.key, required this.api, this.game});
  final ApiService api;
  final Game? game;
  @override
  State<ProductEditor> createState() => _ProductEditorState();
}

class _ProductEditorState extends State<ProductEditor> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.game?.title ?? '');
  late final _price = TextEditingController(
    text: widget.game?.price.toString() ?? '',
  );
  late final _stock = TextEditingController(
    text: widget.game?.stock.toString() ?? '',
  );
  late final _category = TextEditingController(
    text: widget.game?.category ?? '',
  );
  late final _image = TextEditingController(text: widget.game?.imageUrl ?? '');
  late int? _consoleId = widget.game?.consoleId;
  List<Map<String, dynamic>> _consoles = [];
  bool _loading = true, _saving = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _loadConsoles();
  }

  Future<void> _loadConsoles() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final consoles = await widget.api.getConsoles();
      if (!mounted) return;
      setState(() {
        _consoles = consoles;
        if (!consoles.any((c) => c['consoleId'] == _consoleId)) {
          _consoleId = null;
        }
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'No se pudieron cargar las plataformas.';
        });
      }
    }
  }

  String? _required(String? v) =>
      v == null || v.trim().isEmpty ? 'Campo obligatorio' : null;
  Future<void> _save() async {
    if (!_form.currentState!.validate() || _saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.api.saveGame({
        'title': _title.text.trim(),
        'price': double.parse(_price.text.replaceAll(',', '.')),
        'stock': int.parse(_stock.text),
        'category': _category.text.trim(),
        'consoleId': _consoleId,
        'imageUrl': _image.text.trim().isEmpty ? null : _image.text.trim(),
      }, id: widget.game?.id);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = e is ApiException ? e.message : 'No se pudo guardar. Comprueba la conexión e inténtalo de nuevo.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: Scaffold(
      appBar: AppBar(
        title: Text(
          widget.game == null ? 'Registrar videojuego' : 'Editar videojuego',
        ),
      ),
      body: AmbientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Administración · Catálogo',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _title,
                    enabled: !_saving,
                    maxLength: 255,
                    validator: _required,
                    decoration: const InputDecoration(
                      labelText: 'Nombre del videojuego',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _price,
                    enabled: !_saving,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (v) {
                      final value = double.tryParse(
                        (v ?? '').replaceAll(',', '.'),
                      );
                      return value == null ||
                              !value.isFinite ||
                              value < 0 ||
                              value > 99999999.99
                          ? 'Ingresa un precio válido'
                          : null;
                    },
                    decoration: const InputDecoration(
                      labelText: 'Precio',
                      prefixText: '\$ ',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _stock,
                    enabled: !_saving,
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      return n == null || n < 0 || n > 2147483647
                          ? 'Ingresa existencias válidas'
                          : null;
                    },
                    decoration: const InputDecoration(labelText: 'Existencias'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _category,
                    enabled: !_saving,
                    maxLength: 120,
                    validator: _required,
                    decoration: const InputDecoration(labelText: 'Categoría'),
                  ),
                  const SizedBox(height: 12),
                  if (_loading)
                    const LinearProgressIndicator()
                  else
                    DropdownButtonFormField<int>(
                      initialValue: _consoleId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Plataforma',
                      ),
                      items: _consoles
                          .map(
                            (c) => DropdownMenuItem(
                              value: (c['consoleId'] as num).toInt(),
                              child: Text(c['name'] as String),
                            ),
                          )
                          .toList(),
                      onChanged: _saving ? null : (v) => _consoleId = v,
                      validator: (v) => v == null
                          ? 'Selecciona una plataforma existente'
                          : null,
                    ),
                  if (!_loading && _consoles.isEmpty)
                    TextButton(
                      onPressed: _loadConsoles,
                      child: const Text('Recargar plataformas'),
                    ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _image,
                    enabled: !_saving,
                    maxLength: 2048,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'URL pública de la portada',
                      helperText: 'Portada del bucket productos de Supabase.',
                      helperMaxLines: 2,
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return null;
                      final uri = Uri.tryParse(v.trim());
                      final path = uri?.normalizePath().path ?? '';
                      return uri == null ||
                              uri.scheme != 'https' ||
                              !uri.host.endsWith('.supabase.co') ||
                              uri.userInfo.isNotEmpty ||
                              uri.hasQuery ||
                              uri.hasFragment ||
                              !path.startsWith(
                                '/storage/v1/object/public/productos/',
                              ) ||
                              path.endsWith('/productos/')
                          ? 'Usa una URL pública válida del bucket productos.'
                          : null;
                    },
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _saving || _loading || _consoles.isEmpty
                        ? null
                        : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Guardar videojuego'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  @override
  void dispose() {
    for (final ctrl in [_title, _price, _stock, _category, _image]) {
      ctrl.dispose();
    }
    super.dispose();
  }
}
