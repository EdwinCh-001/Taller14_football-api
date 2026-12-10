# football_api

Aplicacion Flutter para consultar partidos de football-data.org.

## Ejecutar

```bash
flutter run --dart-define=FOOTBALL_DATA_TOKEN=TU_TOKEN
```

El token se lee desde `--dart-define` y no se guarda en el codigo fuente.
Obtén el token creando una cuenta en <https://www.football-data.org/client/register>.

Para generar el APK release con acceso a la API:

```bash
flutter build apk --release --dart-define=FOOTBALL_DATA_TOKEN=TU_TOKEN
```

El home permite consultar los partidos de hoy y seleccionar una fecha dentro
de los 30 dias anteriores o posteriores a la fecha actual. La cobertura de
competiciones depende del plan de football-data.org.

El icono de la aplicacion para Android y iOS se genera desde
`assets/launcher_icon.png` con `dart run flutter_launcher_icons`. La imagen
original esta en `assets/Icon-app.jpeg`.
