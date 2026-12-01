// Prueba de integración contra el backend real: cliente nuevo con foto de la fachada y descuento por kg desde la app.
// Ejecutar con el servidor encendido:  flutter test test/customer_photo_discount_integration_test.dart --dart-define=API_URL=http://localhost:3001/api
// Necesita los tipos de cliente Broster (0.50) y Frial (0.20 y 0.10) que crea el seed.
@Tags(['integration'])
library;

import 'dart:convert';

import 'package:erp_preventa/core/api_client.dart';
import 'package:erp_preventa/core/local_db.dart';
import 'package:erp_preventa/core/sync_engine.dart';
import 'package:erp_preventa/core/workspace.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

const serverUrl = String.fromEnvironment('API_URL', defaultValue: 'http://localhost:3000/api');

/// JPEG mínimo (solo la firma y relleno): el servidor valida el formato y el tamaño, no decodifica la imagen.
String fakeJpeg(int bytes) => 'data:image/jpeg;base64,${base64Encode([0xff, 0xd8, 0xff, 0xe0, ...List.filled(bytes, 7)])}';

void main() {
  sqfliteFfiInit();
  late LocalDb db;
  late ApiClient online;
  late String device;

  setUpAll(() async {
    online = ApiClient(baseUrl: serverUrl);
    online.token = (await online.login('preventista', '3333'))['accessToken'] as String;
    device = 'flutter-test-${const Uuid().v4()}';
  });

  setUp(() async {
    db = await LocalDb.open(factory: databaseFactoryFfi, path: inMemoryDatabasePath);
  });

  tearDown(() => db.close());

  test('los tipos de cliente bajan con sus descuentos y el cliente nuevo sube con foto y descuento', () async {
    expect((await SyncEngine(db: db, api: online, deviceUuid: device).run()).pulled, isTrue);

    // Las opciones de descuento viajan en el catálogo y se guardan en la base local (versión 4).
    final types = await db.customerTypes();
    final frial = types.firstWhere((t) => t['name'] == 'Frial');
    final broster = types.firstWhere((t) => t['name'] == 'Broster');
    expect(frial['discountOptions'], '0.2,0.1');
    expect(broster['discountOptions'], '0.5');
    expect(types.firstWhere((t) => t['name'] == 'Mercado')['discountOptions'], '', reason: 'un tipo sin descuentos no ofrece ninguno');

    // Alta sin señal: foto y descuento van en la operación pendiente, no en la ficha local.
    final ws = Workspace(db);
    final customer = await ws.createCustomer(
      name: 'Frial Flutter Test',
      customerTypeId: frial['id']!,
      discountPerKg: 0.1,
      photoDataUrl: fakeJpeg(4000),
      address: 'Calle Comercio 12',
    );
    expect(customer.discountPerKg, 0.1);
    final op = (await db.outbox()).firstWhere((o) => o.type == 'CUSTOMER_CREATE');
    expect(op.payload['discountPerKg'], 0.1);
    expect(op.payload['photo'], startsWith('data:image/jpeg;base64,'));
    expect(jsonEncode(customer.toJson()), isNot(contains('base64')), reason: 'la foto no se guarda en la ficha local, solo viaja en la cola');

    final report = await SyncEngine(db: db, api: online, deviceUuid: device).run();
    expect(report.failed, 0);
    expect(await db.outbox(), isEmpty);

    // El servidor lo tiene con el descuento y la foto; la app lo recibe con "tiene foto".
    final boot = await online.bootstrap();
    final server = (boot['customers'] as List).firstWhere((c) => c['id'] == customer.id);
    expect(double.parse(server['discountPerKg'].toString()), 0.1);
    expect(server['hasPhoto'], isTrue);
    final local = (await db.customers()).firstWhere((c) => c.id == customer.id);
    expect(local.discountPerKg, closeTo(0.1, 0.0001));
    expect(local.hasPhoto, isTrue);
  });

  test('un descuento que no es del tipo se rechaza y queda en la cola con su motivo', () async {
    await SyncEngine(db: db, api: online, deviceUuid: device).run();
    final frial = (await db.customerTypes()).firstWhere((t) => t['name'] == 'Frial');
    final ws = Workspace(db);
    await ws.createCustomer(name: 'Frial descuento malo', customerTypeId: frial['id']!, discountPerKg: 0.5);

    final report = await SyncEngine(db: db, api: online, deviceUuid: device).run();
    expect(report.failed, 1);
    final op = (await db.outbox()).firstWhere((o) => o.type == 'CUSTOMER_CREATE');
    expect(op.state, 'review');
    expect(op.error, contains('no corresponde'));
    await ws.discard(op);
  });
}
