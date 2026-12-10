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

# HU-03: Ver detalle de partido

**Feature:** `fixtures` (`lib/features/fixtures/`), la misma de HU-01 y HU-02.

**Prerrequisito:** HU-01 y HU-02 terminadas y funcionando.

## Criterios de aceptación

| # | Criterio |
|---|---|
| CA-1 | Al tocar la tarjeta de un partido en el home, la app navega a la pantalla de detalle con `Navigator.push`. La pantalla de detalle hace una petición a la API usando el **id** del partido seleccionado. |
| CA-2 | Si la carga es exitosa, la pantalla de detalle muestra: nombres del equipo local y visitante, marcador (o `vs` si el partido no ha comenzado), nombre de la liga y su país, jornada (si aplica), estadio (si está disponible), y fecha y hora convertidas a la **hora local del dispositivo**. |
| CA-3 | Desde el detalle, el usuario puede volver con el botón de retroceso del dispositivo o con el icono de navegación del `AppBar`. La app regresa al home mostrando **la misma lista y la misma fecha** que tenía antes de navegar. |
| CA-4 | Si la competición o fase no tiene jornadas (por ejemplo, fase eliminatoria de una copa), el campo de jornada **no se muestra**, sin generar error ni dejar un espacio vacío. |

---

## Tareas

### T1. Dominio

1. Crear `entities/fixture_detail.dart` con: id, liga (nombre), país de la liga, jornada (`String?`, ya interpretada, ver T3), equipo local, equipo visitante, estadio (`String?`), fecha/hora de inicio (`DateTime`), estado corto, goles local y visitante (nullable).
2. Agregar al contrato `FixturesRepository` el método `Future<FixtureDetail> getFixtureById(int id)`.
3. Crear `usecases/get_fixture_detail.dart`, que recibe el id y llama al repositorio.

### T2. Data

1. Crear `models/fixture_detail_model.dart` con el mapeo del JSON de `/fixtures?id={id}`. Leer los campos desde `response[0]`:
   - `fixture.id`, `fixture.date`, `fixture.status.short`
   - `fixture.venue.name` (puede ser `null`)
   - `league.name`, `league.country`, `league.round`
   - `teams.home.name`, `teams.away.name`
   - `goals.home`, `goals.away`
2. En `fixtures_remote_datasource.dart`, agregar `GET /fixtures?id={id}` usando el `Dio` centralizado.
3. Reutilizar la validación y el mapeo de errores de HU-01 (T3, puntos 3 y 4):
   - Si `errors` viene con contenido, o `response` no es una lista → fallo.
   - Si `response` es una lista vacía (partido no encontrado) → fallo `invalidResponse` con mensaje comprensible.
4. Implementar `getFixtureById` en `fixtures_repository_impl.dart`, propagando `AppFailure` y registrando el error en consola como en HU-01.

### T3. Interpretación de la jornada

El campo `league.round` de la API llega como texto, por ejemplo `Regular Season - 12`, `Group Stage - 3`, `Round of 16`, `Quarter-finals` o `Final`.

1. Crear una función pura (por ejemplo `parseRound(String? round)`) en la capa de data o domain, **sin depender de Flutter**.
2. Regla: si el texto termina en ` - <número>`, la jornada es ese número y se devuelve como `Jornada <número>`. En cualquier otro caso (sin número al final, nulo o vacío), devuelve `null`.
3. Ejemplos:
   - `Regular Season - 12` → `Jornada 12`
   - `Group Stage - 3` → `Jornada 3`
   - `Round of 16` → `null`
   - `Quarter-finals` → `null`
   - `Final` → `null`
4. Esta función es la que decide si la jornada se muestra (CA-4). La UI no vuelve a interpretar el texto.

### T4. Presentación: navegación desde el home

1. En `fixture_tile.dart` (HU-01), hacer la tarjeta tocable con `InkWell` o `ListTile.onTap`, con retroalimentación visual al tocar.
2. Al tocar, ejecutar `Navigator.push` con `MaterialPageRoute` hacia `FixtureDetailPage`, pasando el id del partido.
3. Usar `Navigator.push`, **no** `pushReplacement` ni `pushAndRemoveUntil`: `HomePage` debe seguir en la pila para conservar su estado (CA-3).
4. Inyección de dependencias manual: `HomePage` recibe también el caso de uso `GetFixtureDetail` y se lo pasa a `FixtureDetailPage` por constructor.

### T5. Presentación: pantalla de detalle

1. Crear `pages/fixture_detail_page.dart` con `Scaffold` y `AppBar`. El `AppBar` muestra automáticamente el icono de retroceso, que hace `Navigator.pop`.
2. En `initState`, guardar el `Future<FixtureDetail>` en una variable de estado (no crearlo dentro de `build`).
3. Usar `FutureBuilder<FixtureDetail>` con tres estados:
   - **Cargando:** indicador circular centrado.
   - **Error:** reutilizar `error_view.dart` de HU-01 (mensaje comprensible y detalle técnico), y el error también se imprime en consola.
   - **Datos:** mostrar el contenido de T6.
4. No agregar ningún `Navigator.pop` manual para el retroceso del dispositivo: el comportamiento por defecto de Flutter ya cubre el botón físico o el gesto de retroceso.

### T6. Contenido del detalle

Mostrar, en este orden:

1. **Equipos:** local y visitante.
2. **Marcador:** `goles local - goles visitante`, o `vs` si el partido no ha comenzado (misma regla que la tarjeta de HU-01; extraer la lógica a una función o widget compartido para no duplicarla).
3. **Liga y país:** nombre de la liga y país.
4. **Jornada:** solo si `parseRound` devolvió un valor. Si es `null`, **no renderizar nada**: ni el texto, ni un `SizedBox` de relleno, ni un espacio vacío (CA-4).
5. **Estadio:** solo si viene un nombre no vacío. Si no está disponible, se oculta igual que la jornada, sin espacio vacío.
6. **Fecha y hora:** `date.toLocal()` formateada con `intl` (por ejemplo `dd/MM/yyyy HH:mm`).

Para ocultar campos opcionales, construir la lista de filas condicionalmente (por ejemplo `if (jornada != null) ...`) en lugar de mostrar filas vacías.

### T7. Conservación del estado del home

1. No recrear ni reiniciar `_selectedDate` ni `_future` en `HomePage` al volver del detalle.
2. Al regresar, el home muestra la misma lista y la misma fecha, sin una nueva llamada a la API.
3. Verificar que, tras navegar a un detalle y volver, no se dispare otra petición de la lista.

---

## Definición de terminado (HU-03)

- [ ] Tocar una tarjeta abre la pantalla de detalle con `Navigator.push`.
- [ ] El detalle pide el partido a la API por su id y muestra el indicador circular mientras carga.
- [ ] Con datos, muestra equipos, marcador o `vs`, liga y país, estadio (si hay), y fecha y hora locales.
- [ ] Con un partido de liga muestra la jornada; con fase eliminatoria (por ejemplo `Round of 16`) no muestra la jornada y no queda espacio vacío.
- [ ] Un fallo de carga muestra el widget de error con detalle técnico y lo imprime en consola.
- [ ] El botón de retroceso del dispositivo y el icono del `AppBar` regresan al home.
- [ ] Al volver, el home conserva la misma lista y la misma fecha, sin una nueva petición.
- [ ] Se respeta la regla de dependencias de `arquitecto.md`.
- [ ] `flutter analyze` sin errores.

## Pruebas manuales sugeridas

1. **Camino feliz:** tocar un partido de liga y verificar todos los campos, incluida la jornada.
2. **Sin jornada:** abrir un partido de fase eliminatoria de una copa y verificar que no aparece la jornada ni queda un hueco.
3. **Partido sin empezar:** verificar que se muestra `vs` en lugar del marcador.
4. **Retroceso:** volver con el botón del dispositivo y con el icono del `AppBar`.
5. **Estado conservado:** elegir otra fecha en el home, entrar a un detalle, volver y verificar que la fecha y la lista siguen igual.
6. **Error:** activar modo avión, tocar un partido y verificar el error en pantalla y en consola.