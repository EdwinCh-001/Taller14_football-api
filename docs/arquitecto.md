# arquitecto.md

Definición del stack tecnológico y de la arquitectura del proyecto Flutter.

---

## 1. Resumen del stack

| Tecnología | Rol en el proyecto |
|---|---|
| **Flutter** | Framework multiplataforma para construir la aplicación de usuario y la lógica de aplicación. |
| **Dio** | Cliente HTTP que gestiona las peticiones REST, con configuración centralizada de headers de autenticación y timeouts de red. |
| **football-data.org v4** | Fuente de datos externa: <https://api.football-data.org/v4/> |
| **Navigator.push** | Navegación imperativa entre la pantalla principal y la pantalla de detalle. |
| **FutureBuilder** | Manejo del ciclo de vida de operaciones asíncronas en la UI (carga, error y datos disponibles). |
| **Clean Architecture + Vertical Slicing** | Organización del código en capas (data, domain, presentation) agrupadas por feature. |

---

## 2. Descripción de cada componente

### 2.1 Flutter
Framework de desarrollo multiplataforma utilizado para construir la aplicación de usuario y la lógica de aplicación. Un único código base permite desplegar en Android, iOS y otras plataformas soportadas.

### 2.2 Dio
Cliente HTTP encargado de todas las peticiones REST hacia la API.

- **Instancia única y centralizada** de `Dio`, reutilizada por todos los data sources.
- **BaseOptions** con:
  - `baseUrl`: `https://api.football-data.org/v4/`
  - `connectTimeout` y `receiveTimeout` definidos en un solo lugar.
  - Header de autenticación `X-Auth-Token` configurado una sola vez, sin repetirlo en cada petición.
- Opcionalmente, interceptores para logging y manejo uniforme de errores.

```dart
final dio = Dio(
  BaseOptions(
    baseUrl: 'https://api.football-data.org/v4/',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {
      'X-Auth-Token': '<FOOTBALL_DATA_TOKEN>', // no versionar el token real
    },
  ),
);
```

> **Nota de seguridad:** el token no debe subirse al repositorio. Cargarlo desde `--dart-define` o un archivo ignorado por git.

### 2.3 football-data.org
Servicio REST externo v4 que provee los datos de fútbol (competiciones, equipos y partidos).

- **Base URL:** `https://api.football-data.org/v4/`
- **Autenticación:** header `X-Auth-Token`.
- **Partidos por fecha:** `GET /matches?date=YYYY-MM-DD`.
- **Detalle de partido:** `GET /matches/{id}`.
- **Formato de respuesta:** JSON; el listado se encuentra en `matches` y el detalle se devuelve como objeto.
- Está sujeta a un límite de peticiones según el plan contratado.

### 2.4 Navigator.push
Navegación imperativa nativa de Flutter para transitar entre:

- **Pantalla principal** (listado)
- **Pantalla de detalle** (información de un elemento seleccionado)

```dart
Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => DetailPage(id: item.id)),
);
```

El identificador (u objeto) necesario se pasa por constructor a la pantalla de detalle.

### 2.5 FutureBuilder
Widget que gestiona el ciclo de vida de operaciones asíncronas directamente en la UI. Debe cubrir obligatoriamente tres estados:

| Estado | Condición | Comportamiento de la UI |
|---|---|---|
| **Cargando** | `ConnectionState.waiting` | Indicador de progreso (`CircularProgressIndicator`). |
| **Error** | `snapshot.hasError` | Mensaje de error claro y, si aplica, botón de reintento. |
| **Datos disponibles** | `snapshot.hasData` | Renderizado del contenido; si la lista viene vacía, mostrar estado vacío. |

```dart
FutureBuilder<List<Item>>(
  future: _future,
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }
    if (snapshot.hasError) {
      return Center(child: Text('Ocurrió un error: ${snapshot.error}'));
    }
    final data = snapshot.data ?? [];
    return ListView.builder(
      itemCount: data.length,
      itemBuilder: (_, i) => ItemTile(item: data[i]),
    );
  },
);
```

> **Buena práctica:** guardar el `Future` en una variable de estado (por ejemplo en `initState`) y no crearlo dentro de `build`, para evitar peticiones repetidas en cada reconstrucción.

---

## 3. Arquitectura: Clean Architecture + Vertical Slicing

El código se organiza **por feature** (corte vertical) y, dentro de cada feature, se separan las responsabilidades en **tres capas**: data, domain y presentation.

### 3.1 Estructura de carpetas

```
lib/
├── core/                         # Elementos compartidos entre features
│   ├── network/
│   │   └── dio_client.dart       # Instancia de Dio, headers y timeouts
│   ├── error/
│   │   └── failures.dart         # Excepciones y fallos comunes
│   └── constants/
│       └── api_constants.dart
│
├── features/
│   ├── <feature_a>/              # Ej.: listado principal
│   │   ├── data/
│   │   │   ├── datasources/      # Llamadas REST con Dio
│   │   │   ├── models/           # DTOs / mapeo JSON <-> entidad
│   │   │   └── repositories/     # Implementación del repositorio
│   │   ├── domain/
│   │   │   ├── entities/         # Objetos de negocio puros
│   │   │   ├── repositories/     # Contratos (clases abstractas)
│   │   │   └── usecases/         # Casos de uso
│   │   └── presentation/
│   │       ├── pages/            # Pantallas (principal / detalle)
│   │       └── widgets/          # Widgets propios de la feature
│   │
│   └── <feature_b>/              # Misma estructura por cada feature
│
└── main.dart
```

### 3.2 Responsabilidad de cada capa

| Capa | Responsabilidad | Depende de |
|---|---|---|
| **Presentation** | Pantallas y widgets; consume casos de uso y muestra estados con `FutureBuilder`; navega con `Navigator.push`. | Domain |
| **Domain** | Reglas de negocio: entidades, contratos de repositorio y casos de uso. No conoce Flutter, Dio ni JSON. | Nada (capa más interna) |
| **Data** | Acceso a la API con Dio, modelos (JSON) y la implementación concreta de los repositorios. | Domain |

### 3.3 Regla de dependencias

```
Presentation  ──►  Domain  ◄──  Data
```

Las dependencias siempre apuntan hacia **domain**. La capa de dominio no importa nada de data ni de presentation.

### 3.4 Flujo de una petición

```
Page (FutureBuilder)
   │  llama a
   ▼
UseCase  (domain)
   │  usa el contrato
   ▼
Repository (interfaz en domain / implementación en data)
   │  delega en
   ▼
RemoteDataSource (Dio)
   │  GET
   ▼
football-data.org
   │  JSON
   ▼
Model ──► Entity ──► UI
```

---

## 4. Navegación entre pantallas

```
┌──────────────────┐   Navigator.push   ┌───────────────────┐
│ Pantalla         │ ─────────────────► │ Pantalla          │
│ principal        │                    │ de detalle        │
│ (listado)        │ ◄───────────────── │                   │
└──────────────────┘   Navigator.pop    └───────────────────┘
```

---

## 5. Principios y decisiones

- **Separación de responsabilidades:** cada capa tiene un único motivo para cambiar.
- **Vertical Slicing:** cada feature es autónoma y puede crecer o eliminarse sin afectar a las demás.
- **Configuración de red centralizada:** headers de autenticación y timeouts se definen una sola vez en `core/network`.
- **UI siempre con tres estados:** toda operación asíncrona contempla carga, error y datos.
- **Dominio independiente del framework:** facilita pruebas y mantenimiento.

---

## 6. Referencias

- football-data.org: <https://www.football-data.org/>
- Flutter: <https://flutter.dev>
- Dio: <https://pub.dev/packages/dio>