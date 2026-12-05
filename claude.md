# JAMIL — ERP de Pollos

Sistema integral para gestión de ventas, logística, cobranza e inventario de pollo. Panel web (Mantine + React) + app móvil (Flutter).

## Estado del Proyecto

**Versión:** app 1.0.8+8 (`mobile/pubspec.yaml`) | web latest
**Última actualización:** 2026-12-05

### Fases Completadas

- ✅ **Fase A-E:** Usuarios, productos, catálogos, cajas y cierres.
- ✅ **Fase F-I:** Ventas, compras, logística, entregas, cobros.
- ✅ **Fase J-M:** FEFO, anulaciones, reportes, tema y UI.
- ✅ **Fase N:** Venta por canastillo, precios por sucursal, sugerencia de ascenso de rango, tema claro y colorido.
- ✅ **Ingreso por usuario + PIN de 4 dígitos** (ya no hay contraseñas largas).
- ✅ **Compra y recepción en un solo paso**, canastillos en "Mis cobros".
- ✅ **Pollos por canastilla y clases por tamaño** (Sofia 105–109, Pío por cinta), pollos por línea y en reportes.
- ✅ **Vida útil por producto**, **descuento en Bs/kg por tipo de cliente**, **foto de la fachada**, **tara y canastillos propios** en la central.

### Features Activos

- **Ventas:** por kg, por canastillo (con peso real), despiece. Cada línea guarda `chickens` = canastillos × `unitsPerCrate` al vender.
- **Venta en la central:** el cliente trae sus canastillos por defecto (`cratesToCustomer=false`; en sucursal por defecto sí). **Tara** por línea: `weightKg` es el NETO que se cobra y sale del stock; `tareKg` solo documenta (bruto = neto + tara).
- **Vida útil:** `shelfLifeMin/MaxDays` (pollo 3–5). La recepción propone vencimiento = hoy + máxima; "por vencer" en los últimos (máx − mín) días.
- **Descuento Bs/kg:** el tipo de cliente define opciones (`discountOptions`: Broster 0.50; Frial 0.20 / 0.10), el cliente tiene una (`discountPerKg`). Se aplica solo al facturar y **se suma** al % del rango. En la web lo asigna Administración; en la app también el preventista al crear el cliente. Las preventas no lo muestran en su total.
- **Foto de fachada:** una vigente por cliente (opcional), JPEG comprimido en la tabla `customer_photos` (no en carpeta), solo con sesión. El preventista pone la primera; cambiarla es de Administración.
- **Precios:** central y por sucursal (en pantalla del lote: fijar, cambiar, quitar).
- **Clientes:** rangos con descuento y límite de crédito, sugerencia automática de ascenso.
- **Inventario:** FEFO, movimientos de canastillos, alertas de vencimiento.
- **Logística:** rutas, entregas con crates, devolución de canastillos vacíos.
- **Reportes:** rentabilidad (con canastillos y pollos), sucursales, logística, compras, clientes, canastillos, merma, deudas.
- **UI:** tema claro forzado, naranja + ámbar, blanco, gris muy claro; módulos con color distintivo en menú.
- **Impresión:** térmica (80/58 mm) y Bluetooth desde app; nota de venta, entrega, recibo, cierre.

## Stack

**Backend:** NestJS, Prisma 6, PostgreSQL 17.
**Web:** React 19, Mantine, TypeScript, Vite (proxy `/api` -> `localhost:3000`).
**Móvil:** Flutter (Dart), modo sin señal con SQLite (`sqflite`) + `shared_preferences` (NO Hive/Isar).
**Pruebas:** golden e integración Flutter (los de integración necesitan backend: `--dart-define=API_URL=...`). Los golden `ingreso` y `estado_cola` ya fallaban por diferencias mínimas de render.
**Deploy:** Docker (`docker-compose.yml`: db + backend + web con Caddy + respaldo diario) o sin Docker (ver abajo).

## Base de Datos

**Usuarios:** usuario, PIN hasheado, rol, sucursal, activo.
**Productos:** nombre, categoría, vida útil (mín/máx días), stock mínimo, kg_per_crate, units_per_crate (pollos por canastilla).
**Tipos de cliente:** nombre, opciones de descuento Bs/kg.
**Lotes:** producto, sucursal, costo, precio central, precio_por_sucursal.
**Ventas/Preventas:** cliente, artículos con crates y peso, forma de pago.
**Clientes:** nombre, deuda, crédito disponible, rango, descuento por kg, foto, teléfono, ubicación.
**Rutas/Entregas:** paradas con peso real, canastillos, motivos, firma.
**Canastillos:** saldo por cliente, movimientos (DELIVERY/RETURN).
**Auditoría:** usuario, fecha, tabla, operación, antes/después.

## Archivos Clave

**Web:**
- `src/theme.css` — colores, encabezado, tableros.
- `src/main.tsx` — modo claro forzado, defaults Mantine.
- `src/components/AppLayout.tsx` — menú con color por módulo.
- `src/pages/sales/SaleNewPage.tsx` — venta por canastillo, tara, canastillos propios.
- `src/pages/customers/CustomerPhoto.tsx` — foto de fachada (comprime a 1024 px).
- `src/pages/lots/LotDetailPage.tsx` — precios por sucursal.
- `src/pages/customers/RankSuggestions.tsx` — sugerencia de ascenso.

**App:**
- `lib/theme.dart` — tema claro, naranja, Material 3.
- `lib/screens/login_screen.dart` — ingreso; botón "Servidor" para cambiar la URL de la API.
- `lib/state/app_state.dart` — estado, URL de API (`API_URL` por `--dart-define`, o la guardada).
- `lib/screens/presale_form_screen.dart` — crates y peso.
- `lib/screens/customer_form_screen.dart` — alta de cliente con descuento y foto (`image_picker`).
- `lib/core/local_db.dart` — SQLite versión 4.
- `lib/screens/driver/delivery_form_screen.dart` — canastillos en entrega.
- `lib/printing/receipt_doc.dart` — formato canastillos en recibos.
- `test/screens_golden_test.dart` — capturas de prueba.

**Backend:**
- `src/sales/sales.service.ts` — crates, movimientos de canastillos.
- `src/customers/customers.service.ts` — rankSuggestions, updateRank.
- `src/lots/lots.service.ts` — precios por sucursal, ventana "por vencer".
- `src/customers/discount.ts`, `src/customers/photo.ts` — validación de descuento y de foto.
- `src/auth/login-attempts.ts` — freno de intentos, desactivable.
- `src/reports/` — rentabilidad, sucursales, logística, clientes, canastillos.
- `prisma/seed.ts` — roles, sucursales, productos, usuarios (modo demo o `SEED_MODE=production`).
- `scripts/demo-data.ts` — 30 días de operación con todos los productos (usa la API; `--reset` borra operaciones).
- `scripts/demo-pollo.ts` — demo corta (5 días) solo con pollo entero Sofia (`PE-SOF`) y Pio (`PE-PIO`): 8 clientes, lotes, ventas por kg/canastillo, preventas, rutas, cobros del cobrador. `--append` agrega sin borrar; `--reset` limpia operaciones antes.

**Docs:**
- `docs/guia-del-sistema.md` — explicación completa del sistema (negocio, datos, módulos, cómo correrlo).
- `docs/guia-servidor-jamil.pdf` — paso a paso para instalar/encender el servidor y conectar celulares.
- `docs/despliegue.md` — Docker, variables de entorno.
- `docs/manual-usuario.md` — roles, flujos, operaciones día a día (aún dice "contraseña" donde el código usa PIN).
- `docs/decisiones-tecnicas.md` — arquitectura, decisiones de diseño.
- `docs/guion-demo.md`, `docs/plan-demo.md` — demostración.
- `docs/capacitacion.md`, `docs/cobertura-alcance.md`, `docs/requerimientos-del-sistema.pdf`.

## Datos de Prueba (seed en modo demo)

**Usuarios (PIN de 4 dígitos):**

| Usuario | PIN | Rol |
|---|---|---|
| `admin` | 1234 | Administrador |
| `vcentral` | 1111 | Vendedor central |
| `vsucursal` | 2222 | Vendedor sucursal |
| `preventista` | 3333 | Preventista |
| `contador` | 4444 | Contador |
| `chofer` | 5555 | Chofer |
| `cobrador` | 6666 | Cobrador |

**Productos del seed:** pollo entero Sofia (`PE-SOF`) y Pio (`PE-PIO`); despiece y menudencia por kilo. **Tipos con descuento:** Broster y Frial.
**En la base local del desarrollador** (no en el seed) los genéricos están desactivados y hay 10 productos por clase: `PE-SOF-105..109` (15/12/12/10/10 pollos por canastilla) y `PE-PIO-AMA/AZU/NEG/BLA/EXT` (12 c/u). Los scripts demo necesitan `PE-SOF`/`PE-PIO` activos.
**Ojo:** el seed NO fija `kg_per_crate`; lo hacen `demo-data.ts` / `demo-pollo.ts` o se configura en Productos. Sin eso no hay venta por canastillo en una instalación nueva.

## Correr en local

Con Docker (todo): `cp .env.production.example .env` -> completar -> `docker compose up -d --build` -> `docker compose exec backend npx prisma db seed`.

Sin Docker (Postgres local, `DATABASE_URL` en `backend/.env`):

```bash
cd backend && npm install && npx prisma generate && npx prisma migrate deploy && npx prisma db seed
cd backend && npm run start:dev     # API en http://localhost:3000/api (health: /api/health)
cd web && npm install && npm run dev  # panel en http://localhost:5173
flutter run                          # app, en emulador o device
```

Con npm 11, los scripts `postinstall` de Prisma y esbuild no corren solos: ejecutar `npx prisma generate` en backend y `node node_modules/esbuild/install.js` en web.
En PowerShell con la ejecución de scripts bloqueada, usar `npx.cmd` en vez de `npx`.

**APK actual:** compilar con `flutter build apk --release --split-per-abi --target-platform android-arm64` (subir el número de versión para actualizar sobre la instalada). `dist/PreventaPollos.apk` es de octubre y está desactualizado.
**Si Gradle falla con `PKIX path building failed`:** es el escaneo HTTPS de Avast; excluir `repo.maven.apache.org` en Avast.
 No hace falta recompilar para cambiar de servidor: en el login, botón **Servidor**, escribir `http://IP:3000/api`.

## Conectar un celular

- **Misma WiFi:** IP de la PC con `ipconfig` -> `http://IP:3000/api`. En Windows abrir el puerto: `New-NetFirewallRule -DisplayName "JAMIL API 3000" -Direction Inbound -Protocol TCP -LocalPort 3000 -Action Allow -Profile Any`. Probar `http://IP:3000/api/health` en el navegador del celular. Redes públicas o con aislamiento (empresa/universidad) bloquean.
- **Por cable USB** (depuración activada): `adb reverse tcp:3000 tcp:3000` y en la app `http://localhost:3000/api`.
- **Otra red:** `ngrok http 3000` -> `https://xxxx.ngrok-free.app/api`. La URL cambia cada vez que se reinicia ngrok; el plan gratis permite una sola sesión por cuenta; deja la API abierta a internet (cambiar PIN demo). Usar el ngrok actual (3.39+); el de `winget` puede ser viejo y no leer la config.

Rutas de ngrok y acceso a la PC remota: en `CLAUDE.local.md` (privado, fuera de git).

## Próximos Pasos (Opcional)

- Testing en impresora térmica real por Bluetooth.
- Probar en el device real: venta con las clases nuevas, tara y cámara; APK contra la PC remota.
- Respaldo periódico de la base local (hoy no hay automático sin Docker).
- Corregir `docs/manual-usuario.md` (contraseña -> PIN) y la nota de canastillos en el seed.
- Docker full local build + push a registry.

## Notas

- **Pruebas sin tocar datos reales:** usar otra base y otro puerto, y verificar a qué base apunta antes de escribir (5173/5174 suelen ser el panel del desarrollador). `demo-*.ts` usan Prisma con el `DATABASE_URL` de `.env`, aunque `API_URL` apunte a otro servidor.
- **Auditoría completa:** todo cambio queda registrado con usuario, fecha, datos antes/después.
- **Sin eliminaciones:** todo se anula con motivo; el historial permanece.
- **Determinismo en tests:** AppState inyecta reloj; golden tests fijos a 2026-10-06.
- **Freno de login desactivable:** `LOGIN_MAX_FAILURES=0` en `.env` local.
- **Sincronización:** app sin señal registra localmente, envía al reconectar.
- **Seguridad:** no guardar contraseñas, tokens ni URLs de ngrok en este archivo; los PIN de demo son públicos y deben cambiarse si el servidor se expone.
