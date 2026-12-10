# football_api

Aplicacion Flutter para consultar partidos de API-Football.

## Ejecutar

```bash
flutter run --dart-define=API_FOOTBALL_KEY=TU_API_KEY
```

La API key se lee desde `--dart-define` y no se guarda en el codigo fuente.

El home permite consultar los partidos de hoy y seleccionar una fecha dentro
de los 30 dias anteriores o posteriores a la fecha actual.

El icono de la aplicacion para Android y iOS se genera desde
`assets/launcher_icon.png` con `dart run flutter_launcher_icons`. La imagen
original esta en `assets/Icon-app.jpeg`.
