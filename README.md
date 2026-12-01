# Kingdom Quest

RPG familiar para misiones de la vida real. MVP local con SQLite.

## Requisitos

- Flutter 3.24+ ([flutter.dev](https://flutter.dev))
- Xcode (para iOS)
- CMD o terminal con Flutter en PATH

## Setup rápido (Windows)

### Paso A — Instalar Flutter (solo la primera vez)

Doble clic en **`mobile/install-flutter.cmd`** o desde CMD:

```cmd
cd "c:\Users\Jawy\Desktop\Mis Proyectos\HolyQuests\mobile"
install-flutter.cmd
```

Instala Flutter **3.44.4 stable** en `C:\dev\flutter` y lo agrega al PATH.
Guía oficial: [docs.flutter.dev/install/custom](https://docs.flutter.dev/install/custom)

**Cierra y abre CMD nuevo** después de instalar.

### Paso B — Preparar y ejecutar el proyecto

```cmd
cd "c:\Users\Jawy\Desktop\Mis Proyectos\HolyQuests\mobile"
setup.cmd
run-chrome.cmd
```

O manualmente:

```cmd
flutter create . --project-name kingdom_quest --org com.kingdomquest
flutter pub get
flutter run -d chrome
```

## Ejecutar en iPhone

```cmd
flutter devices
flutter run -d <id-del-iphone>
```

## Hito 1 (actual)

- Tema RPG oscuro (dark mode)
- Español por defecto + English en Ajustes
- Selector Padre / Hijo
- Padre crea perfiles de hijo con PIN
- Hijo entra con PIN
- SQLite local (sqflite)
- Dashboard padre + Home RPG hijo

## Próximo: Hito 2

- Crear Quest (padre)
- Hijo acepta y envía evidencia (foto + texto)

## Estructura

```
mobile/lib/
├── app/          # Tema, router, app widget
├── core/         # Widgets y utilidades compartidas
├── database/     # SQLite (sqflite)
└── features/     # Módulos feature-first
    ├── family/
    ├── onboarding/
    └── settings/
```

## Stack MVP

- Flutter + Riverpod + GoRouter
- sqflite (SQLite local)
- Clean Architecture (domain / data / presentation)
