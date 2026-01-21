# 🚀 Guía Rápida de Inicio - Migración a Supabase

## ⚡ Configuración Rápida (5 minutos)

### 1. Actualiza las credenciales de Supabase

Edita `lib/config/supabase_config.dart`:

```dart
static const String supabaseUrl = 'https://xxxx.supabase.co';
static const String supabaseAnonKey = 'eyJhbG...';
```

### 2. Ejecuta las políticas de seguridad

En tu proyecto de Supabase (SQL Editor), ejecuta:

```bash
supabase_policies.sql
```

### 3. Inserta datos iniciales

```sql
-- Compañía
INSERT INTO tcompany (name, tax_id) VALUES ('Mi Empresa', 'RUC-123');

-- Sede
INSERT INTO tbranch (tcompany_id, name, address) VALUES (1, 'Sede Principal', 'Av. Principal 123');
```

### 4. Ejecuta la app

```bash
flutter pub get
flutter run
```

## 📝 Cambios Importantes

### ✅ Migrado a Supabase
- ✅ Productos en la nube
- ✅ Ventas sincronizadas
- ✅ Inventario por sede
- ✅ Multi-empresa

### 🔄 Cambios en el Código

**Antes (SQLite):**
```dart
import 'package:kairosv1/DBManager/db.dart';
await DB.getAllProductos();
await DB.insertProducto(producto);
```

**Ahora (Supabase):**
```dart
import 'package:kairosv1/DBManager/db_supabase.dart';
await SupabaseDB.getInventario();
await SupabaseDB.insertProducto(producto);
```

## 📚 Documentación Completa

- [MIGRACION_SUPABASE.md](MIGRACION_SUPABASE.md) - Guía completa de migración
- [lib/test/ejemplos_supabase.dart](lib/test/ejemplos_supabase.dart) - Ejemplos de código
- [supabase_policies.sql](supabase_policies.sql) - Políticas de seguridad

## 🆘 Problemas Comunes

### Error: "No client found"
→ Verifica las credenciales en `lib/config/supabase_config.dart`

### Error: "new row violates row-level security"
→ Ejecuta `supabase_policies.sql` en tu proyecto de Supabase

### Los productos no aparecen
→ Verifica que `defaultCompanyId` y `defaultBranchId` coincidan con tus datos

## 🎯 Próximos Pasos

1. [ ] Configurar autenticación con Supabase Auth
2. [ ] Implementar sincronización en tiempo real
3. [ ] Migrar imágenes a Supabase Storage
4. [ ] Añadir soporte offline

---

**¿Necesitas ayuda?** Revisa [MIGRACION_SUPABASE.md](MIGRACION_SUPABASE.md) para más detalles.
