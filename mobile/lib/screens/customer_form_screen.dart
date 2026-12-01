import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../core/workspace.dart';
import '../state/app_state.dart';

class CustomerFormScreen extends StatefulWidget {
  const CustomerFormScreen({super.key});

  @override
  State<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends State<CustomerFormScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _doc = TextEditingController();
  final _label = TextEditingController(text: 'Tienda');
  final _address = TextEditingController();
  String? _typeId;
  double _discount = 0; // descuento en Bs por kg elegido entre las opciones del tipo (0 = ninguno)
  Uint8List? _photo; // foto de la fachada ya comprimida (JPEG), opcional
  GeoPoint? _location;
  bool _locating = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _locate(); // el preventista suele registrar al cliente en su local: se captura la ubicación de entrada
  }

  Future<void> _locate() async {
    setState(() => _locating = true);
    final p = await context.read<AppState>().location.current();
    if (mounted) {
      setState(() {
        _location = p;
        _locating = false;
      });
    }
  }

  /// Abre la cámara; la propia captura reduce la foto a ~1000 px y calidad 70 (unos 100–250 KB).
  Future<void> _takePhoto() async {
    try {
      final shot = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 1024, maxHeight: 1024, imageQuality: 70);
      if (shot == null) return;
      final bytes = await shot.readAsBytes();
      if (mounted) setState(() => _photo = bytes);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No se pudo abrir la cámara')));
    }
  }

  /// Descuentos permitidos para el tipo elegido (ej. Broster 0.50; Frial 0.20 o 0.10).
  List<double> _discountOptions(List<Map<String, String>> types) {
    final raw = types.where((t) => t['id'] == _typeId).map((t) => t['discountOptions'] ?? '').firstOrNull ?? '';
    return raw.isEmpty ? [] : raw.split(',').map(double.parse).toList();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final c = await context.read<AppState>().createCustomer(
          name: _name.text,
          customerTypeId: _typeId!,
          phone: _phone.text,
          documentId: _doc.text,
          discountPerKg: _discount,
          photoDataUrl: _photo == null ? null : 'data:image/jpeg;base64,${base64Encode(_photo!)}',
          addressLabel: _label.text.trim().isEmpty ? 'Principal' : _label.text.trim(),
          address: _address.text,
          location: _location,
        );
    if (mounted) Navigator.pop(context, c);
  }

  @override
  Widget build(BuildContext context) {
    final types = context.watch<AppState>().customerTypes;
    final discountOptions = _discountOptions(types);
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo cliente')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nombre o razón comercial *', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'El nombre es obligatorio' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _typeId,
              decoration: const InputDecoration(labelText: 'Tipo de cliente *', border: OutlineInputBorder()),
              items: types.map((t) => DropdownMenuItem(value: t['id'], child: Text(t['name']!))).toList(),
              onChanged: (v) => setState(() {
                _typeId = v;
                // Con un solo descuento posible (ej. Broster) se propone; con varios, se elige.
                final options = _discountOptions(types);
                _discount = options.length == 1 ? options.first : 0;
              }),
              validator: (v) => v == null ? 'Elija el tipo' : null,
            ),
            if (discountOptions.isNotEmpty) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<double>(
                key: ValueKey('discount-$_typeId'),
                initialValue: _discount,
                decoration: const InputDecoration(
                  labelText: 'Descuento por kg',
                  helperText: 'Se aplica solo en cada venta de este cliente',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem(value: 0.0, child: Text('Sin descuento')),
                  for (final d in discountOptions) DropdownMenuItem(value: d, child: Text('${d.toStringAsFixed(2)} Bs por kg')),
                ],
                onChanged: (v) => setState(() => _discount = v ?? 0),
              ),
            ],
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: TextFormField(controller: _phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Teléfono', border: OutlineInputBorder()))),
              const SizedBox(width: 12),
              Expanded(child: TextFormField(controller: _doc, decoration: const InputDecoration(labelText: 'CI / NIT', border: OutlineInputBorder()))),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              SizedBox(width: 120, child: TextFormField(controller: _label, decoration: const InputDecoration(labelText: 'Etiqueta', border: OutlineInputBorder()))),
              const SizedBox(width: 12),
              Expanded(child: TextFormField(controller: _address, decoration: const InputDecoration(labelText: 'Dirección', border: OutlineInputBorder()))),
            ]),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: Icon(_location == null ? Icons.location_off_outlined : Icons.location_on, color: _location == null ? null : Colors.green.shade700),
                title: Text(_locating
                    ? 'Obteniendo ubicación…'
                    : _location == null
                        ? 'Sin ubicación GPS'
                        : '${_location!.latitude.toStringAsFixed(5)}, ${_location!.longitude.toStringAsFixed(5)}'),
                subtitle: Text(_location?.accuracy == null
                    ? 'Se guarda como ubicación principal del cliente'
                    : 'Precisión ±${_location!.accuracy!.toStringAsFixed(0)} m · ubicación principal del cliente'),
                trailing: _locating ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : IconButton(onPressed: _locate, icon: const Icon(Icons.my_location)),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(children: [
                if (_photo != null) Image.memory(_photo!, height: 180, width: double.infinity, fit: BoxFit.cover),
                ListTile(
                  leading: const Icon(Icons.storefront_outlined),
                  title: Text(_photo == null ? 'Foto de la fachada (opcional)' : 'Foto de la fachada'),
                  subtitle: Text(_photo == null ? 'Ayuda al chofer a encontrar el negocio' : '${(_photo!.length / 1024).round()} KB'),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (_photo != null) IconButton(onPressed: () => setState(() => _photo = null), icon: const Icon(Icons.delete_outline), tooltip: 'Quitar foto'),
                    IconButton(onPressed: _takePhoto, icon: Icon(_photo == null ? Icons.photo_camera : Icons.refresh), tooltip: 'Tomar foto'),
                  ]),
                ),
              ]),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              icon: const Icon(Icons.save),
              label: const Text('Guardar cliente'),
            ),
          ],
        ),
      ),
    );
  }
}
