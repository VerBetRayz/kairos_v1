# Migración de SQLite a Supabase - Guía de Configuración

## 🎯 Resumen de Cambios

Se ha reestructurado la aplicación para usar Supabase como backend en lugar de SQLite local.

## 📋 Pasos de Configuración

### 1. Configurar Credenciales de Supabase

Edita el archivo [lib/config/supabase_config.dart](lib/config/supabase_config.dart):

```dart
class SupabaseConfig {
  static const String supabaseUrl = 'https://tu-proyecto.supabase.co';
  static const String supabaseAnonKey = 'tu-clave-anonima-aqui';
  
  static const int defaultCompanyId = 1;
  static const int defaultBranchId = 1;
}
```

**¿Dónde encontrar estas credenciales?**
1. Ve a tu proyecto en [supabase.com](https://supabase.com)
2. Navega a Settings → API
3. Copia la `URL` y la `anon/public` key

### 2. Crear Datos Iniciales en Supabase

Después de crear las tablas, inserta los registros iniciales:

```sql
-- Insertar compañía por defecto
INSERT INTO tcompany (name, tax_id, active) 
VALUES ('Mi Empresa', 'RUC-123456789', true);

-- Insertar sede por defecto
INSERT INTO tbranch (tcompany_id, name, address, active) 
VALUES (1, 'Sede Principal', 'Dirección de la sede', true);
```

### 3. Instalar Dependencias

```bash
flutter pub get
```

### 4. Ejecutar la Aplicación

```bash
flutter run
```

## 🔄 Cambios Principales

### Archivos Nuevos

- **lib/config/supabase_config.dart**: Configuración de Supabase
- **lib/DBManager/db_supabase.dart**: Nuevo gestor de base de datos
- **lib/models/company.dart**: Modelo de compañía
- **lib/models/branch.dart**: Modelo de sede
- **lib/models/inventory.dart**: Modelo de inventario

### Archivos Modificados

- **lib/models/producto.dart**: Actualizado para usar nombres de Supabase
- **lib/models/venta.dart**: Actualizado con `VentaItem` y soporte Supabase
- **lib/providers/producto_provider.dart**: Usa `SupabaseDB` en lugar de `DB`
- **lib/providers/ventas_provider.dart**: Usa `SupabaseDB` en lugar de `DB`
- **lib/main.dart**: Inicializa Supabase al inicio
- **lib/screens/crud_producto.dart**: Actualizado para usar `SupabaseDB`
- **lib/screens/inventario.dart**: Actualizado para usar `SupabaseDB`
- **lib/screens/screen_listado_venta.dart**: Actualizado para usar `SupabaseDB`

### Archivos Obsoletos (pueden eliminarse)

- **lib/DBManager/db.dart**: Reemplazado por `db_supabase.dart`
- **lib/DBManager/db_mysql.dart**: Ya no se usa

## 🏗️ Estructura de Base de Datos

### Tablas Principales

1. **tcompany**: Compañías/Empresas
2. **tbranch**: Sedes o locales de venta
3. **tproduct**: Productos globales por compañía
4. **tinventory**: Inventario por sede (stock)
5. **tsale**: Ventas por sede
6. **tsale_item**: Detalle de productos en cada venta
7. **tprofile**: Perfiles de usuario (para autenticación)

### Mapeo de Campos

#### Producto
| SQLite (antiguo) | Supabase (nuevo) |
|------------------|------------------|
| codigo | tproduct_id |
| - | tcompany_id (nuevo) |
| codigoBarras | barcode |
| nombre | name |
| descripcion | description |
| imagenUrl | image_url |
| precioVenta | sale_price |
| costoCompra | purchase_cost |
| fechaExpiracion | expiry_date |
| stockDisponible | quantity (en tinventory) |
| activo | active |
| - | created_at (nuevo) |

#### Venta
| SQLite (antiguo) | Supabase (nuevo) |
|------------------|------------------|
| idVenta | tsale_id |
| - | tbranch_id (nuevo) |
| totalVenta | total_sale |
| ganancia | profit |
| fechaVenta | sale_date |
| lugarVenta | (eliminado) |
| activo | active |

## 🔑 Funcionalidades del DBManager

### Productos
- `getProductos()`: Obtiene todos los productos activos
- `getProductoByCodigo(int)`: Obtiene producto por ID
- `getProductoByBarcode(String)`: Obtiene producto por código de barras
- `insertProducto(Producto)`: Inserta nuevo producto
- `updateProducto(Producto)`: Actualiza producto existente
- `deleteProducto(int)`: Desactiva un producto
- `searchProductosByName(String)`: Busca productos por nombre

### Inventario
- `getInventario()`: Obtiene inventario de la sede actual
- `getStockProducto(int)`: Obtiene stock de un producto
- `updateStock(int, int)`: Actualiza stock
- `incrementStock(int, int)`: Aumenta stock
- `decrementStock(int, int)`: Disminuye stock

### Ventas
- `insertVenta(Venta)`: Registra nueva venta (automáticamente actualiza stock)
- `getVentas()`: Obtiene todas las ventas
- `getVentaItems(int)`: Obtiene productos de una venta
- `getVentasByDateRange(DateTime, DateTime)`: Ventas por período
- `deleteVenta(int)`: Desactiva una venta

### Estadísticas
- `getTotalVentasPeriodo(DateTime, DateTime)`: Total de ventas en período
- `getTotalGananciasPeriodo(DateTime, DateTime)`: Total de ganancias en período

## ⚠️ Consideraciones Importantes

### Multi-sede
La aplicación ahora soporta múltiples sedes. Por defecto usa:
- `defaultCompanyId = 1`
- `defaultBranchId = 1`

Para cambiar la sede, puedes pasar el parámetro `branchId` a las funciones.

### Stock por Sede
El stock ahora se maneja por sede en la tabla `tinventory`:
- Cada producto puede tener diferente stock en cada sede
- Las ventas automáticamente decrementan el stock de la sede

### Manejo de Imágenes
Las URLs de imágenes se almacenan como texto. Para usar Supabase Storage:

1. Sube la imagen a Supabase Storage
2. Obtén la URL pública
3. Guárdala en el campo `image_url`

### Códigos de Barras
- Ahora se almacenan en el campo `barcode`
- Son únicos por compañía (no por sede)

## 🚨 Solución de Problemas

### Error: "No client found"
Asegúrate de haber inicializado Supabase en `main.dart` y que las credenciales sean correctas.

### Error: "Row Level Security"
Si ves errores de permisos, revisa las políticas RLS en Supabase:

```sql
-- Permitir acceso público a las tablas (solo para desarrollo)
ALTER TABLE tproduct ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Enable read access for all users" ON tproduct FOR SELECT USING (true);
CREATE POLICY "Enable insert access for all users" ON tproduct FOR INSERT WITH CHECK (true);
CREATE POLICY "Enable update access for all users" ON tproduct FOR UPDATE USING (true);
CREATE POLICY "Enable delete access for all users" ON tproduct FOR DELETE USING (true);

-- Repite para las otras tablas: tbranch, tinventory, tsale, tsale_item
```

### Las funciones de importar/exportar no funcionan
Las funciones `uploadDataFromFile()` y `exportDataToFile()` del antiguo `DB` necesitan ser reimplementadas si son necesarias. Por ahora están comentadas.

## 📚 Próximos Pasos Opcionales

1. **Autenticación**: Implementar login con Supabase Auth
2. **Realtime**: Usar subscripciones de Supabase para actualizaciones en tiempo real
3. **Storage**: Migrar imágenes a Supabase Storage
4. **Multi-usuario**: Implementar roles y permisos por usuario
5. **Offline**: Implementar sincronización offline con SQLite local

## 🔗 Recursos

- [Documentación de Supabase Flutter](https://supabase.com/docs/reference/dart/introduction)
- [Guía de Row Level Security](https://supabase.com/docs/guides/auth/row-level-security)
- [Supabase Storage](https://supabase.com/docs/guides/storage)
