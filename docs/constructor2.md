# constructor.md

Instrucciones para el agente **constructor**. Implementa las historias de usuario siguiendo estrictamente lo definido en `arquitecto.md` (Flutter, Dio, API-Football, `Navigator.push`, `FutureBuilder`, Clean Architecture con Vertical Slicing).

## Reglas generales

- Respetar la estructura de carpetas y la regla de dependencias de `arquitecto.md`: `presentation → domain ← data`.
- La capa `domain` no importa Flutter, Dio ni nada de JSON.
- Toda la configuración de Dio (baseUrl, timeouts y header `x-apisports-key`) vive en `core/network/dio_client.dart`. No se repite en ningún data source.
- La API key **no** se escribe en el código ni se sube al repositorio: se lee con `--dart-define=API_FOOTBALL_KEY=...` (o un archivo ignorado por git).
- Los textos visibles al usuario van en español.
- No agregar funcionalidades que no estén en la historia de usuario.
- Si algo de la historia de usuario es ambiguo, **preguntar antes de asumir**.

---

# HU-02: Filtrar partidos por fecha

**Feature:** `fixtures` (`lib/features/fixtures/`), la misma de HU-01. No se crea una feature nueva.

**Prerrequisito:** HU-01 terminada y funcionando.

## Criterios de aceptación

| # | Criterio |
|---|---|
| CA-1 | En el home, el usuario abre un `DatePicker`, selecciona una fecha dentro del rango permitido y la confirma con un botón. |
| CA-2 | Al confirmar, la pantalla vuelve a llamar a la API con la fecha seleccionada y muestra la lista de partidos de ese día (agrupados por liga, con el mismo formato de HU-01). |
| CA-3 | Si la fecha seleccionada está dentro del rango pero no tiene partidos, se hace igual la llamada a la API y, al no haber ninguno, se muestra el mensaje de "sin partidos" centrado (ver nota de texto más abajo). |
| CA-4 | El rango seleccionable es de **30 días antes a 30 días después** de la fecha actual. Las fechas fuera de ese rango aparecen deshabilitadas y no se pueden seleccionar. |
| CA-5 | El `DatePicker` se abre posicionado inicialmente en la **fecha actual del dispositivo**. |
| CA-6 | Si el usuario abre el `DatePicker` y lo cierra sin confirmar, se conservan la fecha seleccionada y la lista que se mostraban antes de abrirlo. No se hace ninguna llamada a la API. |

> **Texto del mensaje de "sin partidos":** el texto es una única constante compartida con HU-01: `No hay partidos programados para esta fecha`. No se crea un segundo texto distinto.

---

## Tareas

### T1. Refactor del dominio y la data

1. Reemplazar `usecases/get_today_fixtures.dart` por `usecases/get_fixtures_by_date.dart`, que recibe un `DateTime` y llama a `FixturesRepository.getFixturesByDate(date)`. El contrato del repositorio y el data source ya aceptan una fecha, por lo que no cambian.
2. Mantener el comportamiento de HU-01: al abrir la app se consulta la fecha de hoy usando este mismo caso de uso.
3. Antes de llamar a la API, normalizar la fecha a solo día (año, mes, día, sin hora) y enviarla como `YYYY-MM-DD`.

### T2. Constantes del rango

1. Crear `features/fixtures/presentation/constants/date_range.dart` (o equivalente) con el número de días del rango: `30`.
2. Calcular los límites a partir de la fecha de hoy normalizada (sin hora):
   - `firstDate = hoy - 30 días`
   - `lastDate = hoy + 30 días`
3. Calcular los límites al momento de abrir el picker, no una sola vez al arrancar la app.

### T3. Estado en `HomePage`

1. Agregar a `HomePage` el estado `DateTime _selectedDate`, inicializado con la fecha actual normalizada.
2. Mantener el `Future<List<Fixture>> _future` que ya usa el `FutureBuilder`. Al cambiar de fecha se asigna un `Future` nuevo dentro de `setState`.
3. Mostrar en la pantalla la fecha actualmente seleccionada (por ejemplo en el `AppBar` o encima de la lista) con un formato legible, usando `intl`.

### T4. Selector de fecha

1. Agregar en el home un control visible para abrir el selector (por ejemplo un `IconButton` con ícono de calendario en el `AppBar`).
2. Al presionarlo, abrir `showDatePicker` con:
   - `initialDate`: la fecha actual del dispositivo (CA-5).
   - `firstDate` y `lastDate`: los límites de T2 (CA-4). El propio `showDatePicker` deshabilita las fechas fuera de ese rango.
   - Botones de confirmar y cancelar del diálogo (el botón de confirmar es el de confirmación de CA-1).
3. Manejar el resultado:
   - Si devuelve `null` (cierre o cancelación): **no hacer nada** (CA-6).
   - Si devuelve una fecha: normalizarla y llamar a `setState` para actualizar `_selectedDate` y crear un nuevo `_future` con `GetFixturesByDate` (CA-2).
4. Si la fecha confirmada es igual a `_selectedDate`, no es obligatorio volver a llamar a la API.

### T5. Estados de la UI al cambiar de fecha

1. Mientras se carga la nueva fecha, mostrar el mismo indicador circular centrado de HU-01.
2. Si hay partidos, mostrar la lista agrupada por liga.
3. Si no hay partidos, mostrar el mensaje de sin partidos centrado (CA-3).
4. Si ocurre un error, reutilizar el widget de error de HU-01 (mensaje comprensible, detalle técnico) y seguir imprimiendo el error en consola (T5 de HU-01).
5. Una falla al cambiar de fecha no debe cerrar la app ni dejar la pantalla en blanco.

### T6. Localización del selector (opcional)

- Si se quiere el `DatePicker` en español, agregar `flutter_localizations` y configurar `localizationsDelegates` y `supportedLocales` en `MaterialApp`. Si no se hace, el selector se mostrará en inglés.

---

## Definición de terminado (HU-02)

- [ ] El home tiene un control para abrir el `DatePicker`.
- [ ] El `DatePicker` abre en la fecha actual del dispositivo.
- [ ] Las fechas anteriores a hoy-30 y posteriores a hoy+30 aparecen deshabilitadas.
- [ ] Al confirmar una fecha válida, se hace una llamada a la API con esa fecha y se muestran sus partidos.
- [ ] Una fecha en rango sin partidos muestra el mensaje de sin partidos centrado.
- [ ] Cerrar el selector sin confirmar mantiene la fecha y la lista anteriores, sin llamar a la API.
- [ ] Durante la nueva carga se ve el indicador circular centrado; los errores se muestran con el widget de error y también en consola.
- [ ] Se respeta la regla de dependencias de `arquitecto.md`.
- [ ] `flutter analyze` sin errores.

## Pruebas manuales sugeridas

1. **Rango:** abrir el selector y comprobar que hoy-31 y hoy+31 están deshabilitadas, y que hoy-30 y hoy+30 se pueden seleccionar.
2. **Fecha con partidos:** elegir una fecha cercana con partidos y verificar la lista.
3. **Fecha sin partidos:** elegir una fecha sin partidos y verificar el mensaje.
4. **Cancelar:** abrir el selector, cerrarlo sin confirmar y verificar que no cambió nada ni se hizo una llamada a la API.
5. **Error al cambiar de fecha:** activar modo avión, elegir otra fecha y verificar el error en pantalla y en consola.