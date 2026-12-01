# Kingdom Quest — Contexto del Proyecto

> **Propósito de este archivo:** Documento maestro para que cualquier sesión de IA (o desarrollador) retome el trabajo sin perder contexto. **Leer esto primero** al iniciar una conversación nueva.

**Última actualización:** Julio 2026  
**Carpeta principal:** `mobile/` (app Flutter)  
**Nombre comercial:** Kingdom Quest  
**Idioma por defecto:** Español (+ English en Ajustes)

---

## 1. Qué es Kingdom Quest

App RPG **familiar**: el **padre** crea misiones de la vida real; el **hijo** las completa y envía evidencia; el padre aprueba → XP/monedas → canjea recompensas en la tienda.

- **MVP actual:** 100% local (SQLite), sin backend cloud.
- **Un dispositivo:** padre e hijo alternan roles con PIN.
- **Inspiración visual:** mockup tipo “Hero's Journal” (tablero de madera, pergaminos clavados, sellos de rango F–A).

---

## 2. Decisiones de producto (NO cambiar sin acordar)

| Tema | Decisión |
|------|----------|
| Backend | Post-MVP (NestJS/Firebase discutido, no implementado) |
| iOS real | Requiere Mac |
| Max hijos MVP | 3 |
| PIN hijo | 4 dígitos |
| Max líneas/archivo | ~300 |
| Arquitectura | Clean Architecture, feature-first |
| Orden hitos | H1 perfiles → H2 quests → H3 recompensas → H4 logros/racha → UI gremio + diarias |
| i18n | Manual en `lib/l10n/` (ES + EN) |

---

## 3. Stack técnico

- **Flutter** (instalado en `F:\flutter`)
- **Riverpod** — estado
- **GoRouter** — navegación
- **SQLite** — `sqflite` + `sqflite_common_ffi_web` (Chrome)
- **file_picker** — evidencias (foto/video/archivo)
- **video_player** — reproducir videos en web (blob URL)
- **uuid, crypto, google_fonts, intl**

### Scripts útiles (`mobile/`)

```cmd
run-chrome.cmd          # Ejecutar en Chrome
setup-sqflite-web.cmd   # Descarga web/sqlite3.wasm
setup.cmd               # Setup inicial
fix-flutter-policy.cmd  # PowerShell AllSigned
install-flutter.cmd     # Instalar Flutter en F:\flutter
```

### Ejecutar

```cmd
cd "c:\Users\Jawy\Desktop\Mis Proyectos\HolyQuests\mobile"
run-chrome.cmd
```

**Importante:** Tras cambios de schema BD → **hot restart** (no solo hot reload).  
En web, si no aparece demo: borrar datos del sitio (IndexedDB) en Chrome.

---

## 4. Estructura del código

```
mobile/lib/
├── app/                    # app.dart, theme, router
├── core/
│   ├── constants/          # app, quest, reward, achievement, quest_rank
│   ├── demo/               # seed automático + banner info
│   ├── utils/              # pin, streak, evidence blob/type
│   └── widgets/            # rpg_*, fantasy_background, kingdom_mascot
├── database/
│   ├── database_helper.dart   # SQLite v5
│   ├── datasources/
│   └── models/
├── features/
│   ├── family/             # perfiles, login, dashboards
│   ├── quests/             # CRUD, evidencia, revisión, gremio
│   ├── rewards/            # catálogo, tienda, registro canjes
│   ├── achievements/       # logros + racha
│   ├── settings/
│   └── onboarding/
└── l10n/                   # app_localizations + achievement_l10n
```

---

## 5. Base de datos — versión 5

Migraciones en `database_helper.dart`. Tablas:

| Tabla | Uso |
|-------|-----|
| `app_settings` | locale, flag `demo_loaded` |
| `child_profiles` | hijos, XP, monedas, racha, escudos, last_activity_date |
| `quests` | definición de misión |
| `quest_assignments` | asignación + status + `recurring_quest_id` + `scheduled_date` |
| `evidences` | texto + base64 + file_name + mime_type |
| `recurring_quests` | plantillas de misiones diarias |
| `rewards` | catálogo recompensas |
| `reward_redemptions` | canjes pending/fulfilled/cancelled |
| `achievement_unlocks` | logros desbloqueados por hijo |

### Estados de misión (`quest_assignments.status`)

`pending` → `accepted` → `in_review` → `approved` / `rejected`

---

## 6. Hitos completados

### H1 — Perfiles
- Selector Padre/Hijo, crear hijo (nombre, PIN, emoji avatar)
- Login hijo con PIN
- Dashboard padre + home hijo

### H2 — Quests
- Padre crea misión (categoría, rango, XP/monedas, hijo)
- Hijo acepta, envía evidencia, padre revisa/aprueba/rechaza
- Evidencias: **texto + archivos** (foto, video, PDF, etc.) hasta **50 MB**
- Padre puede **ver** foto (zoom), video (reproductor), PDF/archivos (abrir en pestaña)

### H3 — Recompensas
- Padre crea catálogo
- Hijo canjea en Mercado del Reino
- Padre entrega o cancela (devuelve monedas)
- **Registro de canjes** (padre e hijo) — historial completo

### H4 — Logros y racha
- 7 logros (first_quest, quests_5/10, streak_3/7, first_file, first_redeem)
- Racha diaria + 1 escudo semanal
- Pantalla Salón de Logros (hijo)
- Mascota 🐉 en código (ahora home usa Diario del Héroe)

### Extra — Demo automático
- Si BD vacía (sin hijos ni recompensas) → `DemoSeedService` en `main.dart`
- Banner en bienvenida y login con PINs de prueba

### Extra — Misiones diarias
- Toggle “Misión diaria” al crear
- Tabla `recurring_quests` + spawn automático cada día al cargar quests del hijo
- Al aprobar hoy, mañana aparece nueva instancia sola

### Extra — UI Gremio (referencia mockup)
- **Diario del Héroe** (`child_home_screen.dart`): fondo fantasy, HUD con retrato, título (Escudero/Caballero/…), barras XP y monedas
- **Tablero del gremio** (`guild_quest_board.dart`): madera, pergaminos clavados, sello de rango F–A
- **Detalle pergamino** (`quest_parchment_detail.dart`) + botón Aceptar misión
- Padre elige **Rango F–A** al crear (define XP/monedas automático) — ver `quest_rank.dart`

---

## 7. Rutas principales

```
/                           Bienvenida (padre/hijo)
/parent                     Dashboard padre
/parent/create-child
/parent/quests/create       Crear misión (+ diaria + rango)
/parent/review              Cola revisión
/parent/rewards             Catálogo + canjes pendientes
/parent/rewards/ledger      Registro completo canjes
/parent/rewards/create
/child/login
/child/home                 Diario del Héroe + tablero gremio
/child/quests               Historial
/child/quests/:id           Detalle pergamino
/child/quests/:id/submit    Enviar evidencia
/child/rewards              Tienda
/child/rewards/ledger       Registro canjes hijo
/child/achievements         Logros
/settings                   Idioma
```

---

## 8. Datos demo (cuando BD vacía)

| Héroe | PIN | Notas |
|-------|-----|-------|
| Mateo | `1234` | Nivel 2, racha 2, misiones variadas, canje pendiente (helado) |
| Sofía | `5678` | Más monedas, misión pendiente |

Incluye: misión diaria “Leer la Biblia 15 min”, misión en revisión con evidencia texto, 4 recompensas, logro first_quest en Mateo.

Constantes: `lib/core/demo/demo_seed_constants.dart`

---

## 9. Rangos de misión (sellos de cera)

Definidos en `lib/core/constants/quest_rank.dart`:

| Rango | XP | Monedas |
|-------|-----|---------|
| F | 20 | 5 |
| D | 40 | 10 |
| C | 60 | 15 |
| B | 100 | 25 |
| A | 150 | 50 |

El rango se infiere del XP al mostrar; al crear, el padre elige rango directamente.

---

## 10. Logros disponibles

Códigos en `achievement_definitions.dart`:  
`first_quest`, `quests_5`, `quests_10`, `streak_3`, `streak_7`, `first_file`, `first_redeem`

Textos i18n vía `achievement_l10n.dart`.

---

## 11. Problemas conocidos y soluciones

| Problema | Solución |
|----------|----------|
| Flutter no en PATH | Usar `F:\flutter`, scripts `.cmd` |
| PowerShell AllSigned bloquea `.ps1` | `run-chrome.cmd` con Bypass; `fix-flutter-policy.cmd` |
| SqfliteFfiWebException en web | `setup-sqflite-web.cmd` → `web/sqlite3.wasm` |
| Idioma no cambiaba | `MaterialApp` key + `shouldReload: true` en delegate |
| FutureProvider inline en build → loading infinito | Usar providers family estables en `quest_providers.dart` |
| Import roto achievements | Usar `package:kingdom_quest/...` no rutas relativas incorrectas |
| BD no migra | Hot **restart** completo |

---

## 12. Pendiente / Roadmap (acordado o sugerido)

### Prioridad alta (usuario pidió o mencionó)
- [ ] **Panel padre** estilo mockup (portal limpio, lista misiones activas, gestionar diarias)
- [ ] Padre: **ver y desactivar** misiones diarias recurrentes
- [ ] Más pulido visual (animaciones al aprobar, confetti, sonidos)

### Roadmap general (orden sugerido)
1. **Hito 5** — Pulido RPG + plantillas + notificaciones locales
2. **Hito 6** — APK Android (cámara nativa)
3. **Hito 7** — Backend + sync multi-dispositivo + storage cloud para archivos

### Ideas futuras (no implementadas)
- Misiones recurrentes semanales
- Misiones para todos los hijos a la vez
- Informe PDF padre
- Mascota más interactiva
- iOS (Mac)

---

## 13. Convenciones para el asistente IA

1. **Responder en español** al usuario.
2. **Máx ~300 líneas por archivo** — dividir si crece.
3. **Clean Architecture** — domain / data / presentation por feature.
4. **i18n:** agregar strings en `app_localizations.dart`, `_es.dart`, `_en.dart`.
5. **BD:** incrementar `_dbVersion` + migration en `_onUpgrade`.
6. **No commitear** salvo que el usuario lo pida.
7. **No crear markdown extra** salvo que lo pidan (este archivo es excepción explícita).
8. **Providers Riverpod:** no crear `FutureProvider` inline dentro de `build`.
9. **Imports:** preferir `package:kingdom_quest/...`.
10. **Probar** con `run-chrome.cmd` cuando sea posible.

---

## 14. Flujo de prueba completo

1. Abrir app → demo cargado → banner con PINs
2. **Padre:** revisar misión matemáticas → aprobar → ver canje helado en registro
3. **Hijo Mateo (1234):** tablero gremio → aceptar misión → enviar evidencia (archivo) → logros → tienda
4. **Crear misión diaria** como padre → verificar que aparece mañana sola (cambiar fecha no implementado; probar al día siguiente o simular spawn)

---

## 15. Dependencias clave (`pubspec.yaml`)

```yaml
flutter_riverpod, go_router, sqflite, sqflite_common_ffi_web
file_picker, video_player, google_fonts, uuid, crypto, intl, path
```

---

## 16. Archivos clave por tarea

| Tarea | Archivos |
|-------|----------|
| Schema BD | `database/database_helper.dart` |
| Demo seed | `core/demo/demo_seed_service.dart` |
| Misiones diarias | `recurring_quest_local_datasource.dart`, `create_quest_screen.dart` |
| Tablero hijo | `child_home_screen.dart`, `guild_quest_board.dart`, `hero_journal_hud.dart` |
| Evidencias | `submit_evidence_screen.dart`, `evidence_display_tile.dart`, `evidence_blob_web.dart` |
| Canjes | `redemption_ledger_screen.dart`, `reward_local_datasource.dart` |
| Logros | `achievement_service.dart`, `child_achievements_screen.dart` |
| Router | `app/routes.dart`, `app_router.dart` |
| i18n | `l10n/app_localizations*.dart` |

---

*Fin del contexto. Actualizar este archivo cuando se complete un hito importante o cambien decisiones de producto.*
