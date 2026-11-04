# SANAA (صَنْعة) — Flutter Mobile App

> **بالعربي:** صَنْعة هو تطبيق موبايل (Flutter) لإدارة مصانع الأثاث: الطلبات، المواصفات، قائمة الخامات (BOM) والتكلفة، المخزون والحجز، المشتريات والاعتمادات، التصنيع، الجودة، وتنبيهات "نبض المصنع". التطبيق يعمل **بدون إنترنت** وبيحفظ كل البيانات محلياً في SQLite. الـ backend والـ web dashboard في مستودعات منفصلة، وعقد البيانات المقترح بينهم موجود في [`docs/API_CONTRACT.md`](docs/API_CONTRACT.md).

**SANAA — Smart AI for Next-generation Artisan & Automation** is the mobile app of a graduation project for furniture-manufacturing workshops (Damietta / Mansoura cluster). Working name during early development: *FurniFlow AI* — you will still see that name in package names, class names and the local database file.

This repository contains **only the Flutter mobile app**. It is **offline-first**: all data lives in a local SQLite database on the device. The backend (FastAPI + PostgreSQL) and the web dashboard are separate repositories; this repo documents the data contract they should build against.

---

## Screenshots

_Coming soon._ Screenshots will be added to [`docs/screenshots/`](docs/screenshots/).

---

## What the app covers today

| Area | Status |
|---|---|
| Orders: create, list, detail, status lifecycle | Working (SQLite) |
| Customers | Working (SQLite) |
| Furniture configurator (dimensions, wood, finish, fabric, accessories) linked to an order | Working |
| Order BOM scaling + cost simulator (materials, waste, labor, overhead, margin, suggested price), BOM versions and approval | Working |
| Stock availability check, reservations and release | Working |
| Factory Pulse shortage alerts | Working (rule-based, local) |
| Suppliers, purchase requests, approve / reject, goods receiving | Working |
| Approvals history and audit log | Working |
| Manufacturing orders and 6-stage work orders | Working |
| Quality control (passed / rework / rejected) | Working |
| AI business assistant (rule-based, offline, bilingual) | Working |
| Login, QR scanning, reports export, notifications | Not yet — shown as "coming soon" |

For the detailed, evidence-based status see [`docs/PROJECT_STATUS_REPORT.md`](docs/PROJECT_STATUS_REPORT.md).

---

## Tech stack (as actually used)

| Concern | Choice |
|---|---|
| Framework | Flutter 3.44.5 (stable), Dart 3.12.2 |
| UI | Material 3, custom walnut palette, light / dark / system themes |
| Typography | Cairo (bundled, SIL OFL — see `assets/fonts/OFL.txt`) |
| State management | `provider` (`ChangeNotifier`) |
| Navigation | `Navigator` + `MaterialPageRoute`; 5-tab shell with `IndexedStack` (NavigationRail on tablets) |
| Persistence | `sqflite` (+ `sqflite_common_ffi` on desktop), schema version 3, foreign keys enabled |
| Preferences | `shared_preferences` (theme mode, locale) |
| Localization | Arabic (default, RTL) and English (LTR) via `flutter_localizations` + an in-app string map |
| Money | Integer piastres (`Money` value type), currency EGP |
| IDs | UUID v4 |

---

## Folder structure

```
lib/
├── core/            constants, database (schema + seed), localization, theme, utils
├── domain/          entities, enums, repository interface, pure-Dart services
│   ├── entities/        Customer, SalesOrder, OrderBom, PurchaseRequest, PulseAlert, ...
│   ├── repositories/    furniflow_repository.dart  (the single repository interface)
│   └── services/        bom_scaling_calculator.dart, AI assistant interface
├── data/            repository implementation (SQLite) and local AI service
│   ├── repositories/    furniflow_repository_impl.dart
│   └── services/        local_rule_intent_ai_service.dart, remote_llm_ai_service.dart (stub)
├── presentation/    navigation shell, providers, screens, shared widgets
└── main.dart        composition root (creates the repository and providers)

test/
├── unit/            repository, order journey, BOM scaling, money, validators, preferences, AI assistant
├── widget/          dashboard states, navigation shell
└── helpers/
```

### Data flow

```
UI (screens & widgets)
   │  context.watch / context.read
   ▼
Providers (ChangeNotifier)
   │
   ▼
FurniFlowRepository  (abstract interface, lib/domain/repositories)
   │
   ▼
FurniFlowRepositoryImpl  (lib/data/repositories)  ──►  SQLite (sqflite)
```

The domain layer imports neither Flutter nor sqflite, and the presentation layer never imports `data/`. A future `RemoteFurniFlowRepository` can implement the same interface when the backend is ready.

---

## Getting started

**Requirements:** Flutter **3.44.5** (stable) with Dart **3.12.2**, plus Android Studio or Xcode for a device or emulator.

```bash
flutter pub get
flutter run
```

Run the checks before every PR:

```bash
flutter analyze
flutter test
```

### Demo roles

There is no real login yet. The app ships with four **demo roles**; switch between them from the role switcher in the **More** tab. Roles control which modules are visible and who can approve. They are **not** a security boundary.

| Role | Can approve BOMs / purchases | Typical modules |
|---|---|---|
| `factoryManager` | Yes | Everything |
| `productionSupervisor` | No | Manufacturing, QC, inventory, tasks & approvals |
| `warehouseKeeper` | No | Inventory, purchasing, QC |
| `accountant` | No | Financials, customers, purchasing |

### Reset demo data

**Settings → Reset Demo Data (Demo Only)** wipes the local database and re-seeds the realistic Damietta demo dataset. Use it before a demo or after experimenting.

---

## Known issues

- **Windows release build across drives.** `flutter build apk --release` fails with a Kotlin incremental-compilation error (`this and base files have different roots`) when the Pub cache and the project are on different drive letters (for example `C:` and `A:`). Keep both on the same drive or disable Kotlin incremental compilation. Details: [`docs/PROJECT_STATUS_REPORT.md` §2.3](docs/PROJECT_STATUS_REPORT.md#23-release-apk-build-flutter-build-apk---release).
- The release build is currently signed with the debug key. A release keystore must be configured before distribution (keystores are git-ignored and must never be committed).
- Branding still uses the *FurniFlow* working name in the package name, class names and the local DB file (`furniflow_factory.db`). The rename to SANAA is planned.

---

## Documentation

| Document | Purpose |
|---|---|
| [`docs/API_CONTRACT.md`](docs/API_CONTRACT.md) | Proposed data contract for the backend and web teams (entities, enums, endpoints, server-authoritative rules) |
| [`docs/PROJECT_STATUS_REPORT.md`](docs/PROJECT_STATUS_REPORT.md) | Full project status report |
| [`docs/AUDIT_REPORT.md`](docs/AUDIT_REPORT.md) | Initial read-only audit and step-by-step results |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | Architecture notes |
| [`docs/COLOR_AUDIT.md`](docs/COLOR_AUDIT.md) | Color system audit (preview: `docs/color_preview.html`) |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | Branches, commit style, PR checklist |
