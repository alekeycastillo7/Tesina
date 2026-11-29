# Capturas de pantalla — J&P Technical Service (móvil)

Capturas tomadas el 23/11/2026 en el emulador Android `Medium_Phone_API_37.0`
(API 37, 1080×2400, densidad 420), con el backend activo en
`http://10.0.2.2:3000/api` y la app compilada en modo debug.

Las imágenes reproducen el flujo real de la aplicación contra la API: sucursales,
productos, pedidos, solicitudes de servicio, citas, chats y perfiles son datos
existentes en la base de datos de pruebas.

## Estructura (48 capturas)

| Carpeta | Contenido |
|---|---|
| `autenticacion/` (9) | Splash, tipo de cuenta, login, registros, verificación de código y recuperación de contraseña. |
| `cliente/` (23) | Inicio, sucursales, catálogo, carrito, checkout, pedido confirmado, historial, detalle de pedido, solicitud de servicio, resumen, búsqueda de técnico, citas, chat, perfil, direcciones, ayuda, notificaciones y calificación. |
| `tecnico/` (7) | Inicio, perfil, billetera, bolsa de solicitudes, detalle de cita, liberación de trabajo y chat. |
| `sucursal/` (7) | Inicio, inventario, agregar producto, pedidos, agenda, mensajes y perfil. |
| `compartidas/` (2) | Servicios IT disponibles y marketplace. |
| `administrador/` | Sin capturas: el rol administrativo existe únicamente en la web; la app móvil solo contempla cliente, técnico y sucursal. |

## Sesiones utilizadas

| Rol | Correo | Clave |
|---|---|---|
| Cliente | `carlos.mendoza@gmail.com` | `123456` |
| Técnico | `roberto.senati@gmail.com` | `123456` |
| Sucursal | `sucursal.miraflores@jyp.com` | `123456` |

## Notas

- Para capturar el carrito y el checkout se precargaron dos productos reales de la
  sucursal 1 en el estado del carrito; para el pedido confirmado se usó el pedido
  `JYP-ORD-494655-897` (id 3); para el resumen de servicio se precargó un borrador
  de ejemplo. El resto de las pantallas muestran datos consultados a la API.
- Los puentes temporales de navegación/autologin usados para generar las capturas
  (`jyp_route.txt`, `/__auth` y el deep link `jyp://screen`) fueron retirados del
  código al terminar; las imágenes corresponden a la app funcional sin esos atajos.
