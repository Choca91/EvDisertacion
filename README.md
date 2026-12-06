# Profe Héctor — Evaluación de trabajos con rúbrica

Prototipo web responsive para docentes. Incluye:
- Rúbricas reutilizables con criterios y puntajes máximos.
- Evaluación de cualquier trabajo asociado a una rúbrica (disertación, informe, proyecto, trabajo práctico, maqueta, guía, otro).
- Modalidad individual o grupal: en grupal se agregan los integrantes y cada uno recibe su registro con el mismo puntaje.
- Cursos en lista desplegable: 3° Programación, 4° Programación, 3° Administración y 3° Operaciones Portuarias.
- Título o tema del trabajo con sugerencias de los temas usados antes.
- Cursos y estudiantes: se pega la lista de nombres de cada curso (uno por línea) y al evaluar se buscan escribiendo parte del nombre (texto predictivo).
- Registro de puntajes y observaciones por estudiante.
- Cálculo automático de nota chilena 1,0–7,0, con 60 % de exigencia predeterminada.
- Historial con filtros, edición y eliminación.
- Dashboard en Historial e informes: indicadores de rojo a verde según la nota (promedio general, aprobación, mejor tipo y tipo a reforzar), promedio por tipo de evaluación y tabla curso × tipo de evaluación; respeta los filtros.
- Exportación CSV compatible con Excel (separador `;` y BOM UTF-8).
- Persistencia local de respaldo en el navegador.
- Integración opcional con Supabase para sincronizar el espacio de trabajo entre dispositivos.

## Ejecutar localmente

1. Descomprime el archivo.
2. Abre `index.html` en Chrome, Edge o Firefox.
3. La aplicación funciona en modo local para probar sus funciones. Los datos quedan guardados en ese navegador mediante `localStorage`.
4. Para datos de prueba, ve a **Configuración → Cargar datos de ejemplo**.

Para una publicación estática, también puedes subir `index.html` a GitHub Pages, Cloudflare Pages o un hosting HTTPS. No publiques datos reales de estudiantes en un repositorio público.

## Inicio de sesión y Supabase

La app abre con una pantalla de login y ya trae incluida la conexión con el proyecto de Supabase (constantes `SUPABASE_URL` y `SUPABASE_ANON_KEY` al inicio del script), así que no hay que configurarla en cada dispositivo. La sesión queda recordada en cada navegador hasta que se cierra desde **Configuración → Cerrar sesión**.

1. En Supabase, **SQL Editor**, ejecuta `supabase.sql`. Crea la tabla `teacher_workspaces` (datos de cada docente) y la tabla `usuarios` (nombre de usuario y rol `admin` o `docente`).
2. Para crear un usuario: **Authentication → Users → Add user → Create new user**, con correo `usuario@profehector.app` y marcando *Auto Confirm User*. La fila en `usuarios` se crea sola.
3. En la app se entra solo con el nombre de usuario (por ejemplo `profehector`); la app agrega `@profehector.app` por dentro.
4. Las contraseñas no se guardan en la tabla `usuarios`: las guarda Supabase Auth cifradas.
5. También existe la opción **Usar sin conexión**, que guarda los datos solo en ese navegador.

### Importante
- La clave pública `anon`/`publishable` está diseñada para uso en el cliente junto con RLS. **Nunca** uses `service_role` o una clave secreta en el navegador.
- La tabla y las políticas RLS restringen el acceso al registro del usuario autenticado.
- La sincronización se realiza al guardar, editar o eliminar datos; este prototipo no implementa sincronización en tiempo real entre pestañas/dispositivos.
- Los cambios locales no se suben hasta iniciar sesión. Al iniciar sesión, si ya existe un espacio remoto, este reemplaza el estado local; respalda CSV antes de cambiar de equipo o usuario.
- Para uso institucional con datos reales, revisa las políticas de privacidad, respaldo y retención de datos de tu establecimiento.

## Modelo de cálculo de notas

Sea `p = puntaje_obtenido / puntaje_máximo × 100` y `e` la exigencia (%):
- Si `p < e`: `nota = 1 + (p/e) × 2,9`
- Si `p >= e`: `nota = 4 + ((p-e)/(100-e)) × 3`
- Se limita al intervalo 1,0–7,0 y se redondea a un decimal.
- El porcentaje de exigencia se puede escoger para cada evaluación (por defecto 60 %).

Ejemplos de prueba incluidos en el código (se muestran en la consola del navegador):
- 0/20 con 60 % → 1,0
- 12/20 con 60 % → 4,0
- 20/20 con 60 % → 7,0
- 10/20 con 50 % → 4,0
- 6/20 con 60 % → 2,5
- 25/20 con 60 % → limitado a 7,0

## Archivos
- `index.html`: aplicación.
- `supabase.sql`: tabla y políticas de acceso.
- `README.md`: guía de instalación y configuración.
