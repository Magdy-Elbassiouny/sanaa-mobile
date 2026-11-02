# SANAA (صَنْعة) — Flutter Mobile App Audit Report

> **Project:** SANAA — Smart AI for Next-generation Artisan & Automation (working name: *FurniFlow AI*)
> **Scope:** Flutter mobile app only (offline-first, no backend)
> **Audit type:** Read-only. No source code was modified. This file is the only artifact created.
> **Audited revision:** `b2c7441` (branch `master`, clean working tree). Audited at `D:\furniflow_ai`; `A:\furniflow_ai` is the same commit with identical `lib/`, `test/` and `pubspec.yaml`.
> **Audit date:** 2026-11-02
> **Toolchain:** Flutter 3.44.5 (stable) · Dart 3.12.2

---

## 1. Executive Summary

**Overall completion against the 12-module graduation scope: ≈ 30–35 %.**

The app has a solid, well-layered *foundation*: SQLite persistence with 13 relational tables, a clean domain/data/presentation split, a working order → manufacturing order → 6 work orders pipeline, stock moves, QC logging, cost-ledger entries, a bilingual UI, light/dark themes, a 5-tab navigation shell and a rule-based chat assistant that answers from the local DB. The dashboard Stark fixes are in place.

However, roughly half of the 12 modules are **UI-only mock screens** (static text in bottom-sheet modals) presented as if they were real features, the seed data is **reverse-engineered to hit fixed "approved" numbers** (34 / 128), and the stated target architecture (Riverpod, GoRouter, Drift, Feature-First, use cases) **is not what the code uses** (Provider, `Navigator.push`, raw `sqflite`, layer-first, no use cases).

### Top 5 risks

| # | Risk | Evidence |
|---|---|---|
| 1 | **Mock modules presented as real features.** QR scanner, configurator, CRM, purchasing, tasks/approvals, reports and notifications are static text in modals; the "scan" button shows a hard-coded success SnackBar. A demo examiner who taps them will see fake data. | `lib/presentation/screens/more/more_screen.dart:667` (scanner), `:771` (configurator), `:905` (CRM), `:929` (purchasing), `:947` (tasks), `:969` (reports — hard-coded "96.4 %", "4.8 %", "28 units/day"), `:993` (notifications) |
| 2 | **Fabricated seed data and fake AI numbers.** 123 placeholder orders are generated purely to make KPIs equal 34 and 128; 92 of them have no order items and 31 "in production" orders have no manufacturing order. AI insights (including **3,420 EGP** savings) are a hard-coded list in the repository, and the chat assistant repeats the same figure. | `lib/core/database/app_database.dart:468-522`; `lib/data/repositories/furniflow_repository_impl.dart:716-770`; `lib/data/services/local_rule_intent_ai_service.dart:587-604` |
| 3 | **Costing is not BOM-driven.** Every new order is linked to `bom-001` regardless of product, and the estimated cost is `basePrice × 0.55`. The assistant's "profit" is `sales × 0.58`. So "expected vs actual" is a ratio, not a calculation. | `furniflow_repository_impl.dart:320` (0.55), `:325` (`'bom_id': 'bom-001'`); `local_rule_intent_ai_service.dart:410` (0.58) |
| 4 | **Data integrity gaps.** SQLite foreign keys are never enabled (`PRAGMA foreign_keys` absent), money is stored as `REAL`/`double`, outbound stock moves can drive stock negative, there are no indexes, no migrations (`version: 1`, no `onUpgrade`), and order numbers come from `COUNT(*)` (duplicates after deletes). | `app_database.dart:41-47`; `database_tables.dart` (all `REAL` money columns); `furniflow_repository_impl.dart:535-559`, `:281-286` |
| 5 | **Architecture mismatch with the project documentation.** The docs and the audit brief describe Riverpod / GoRouter / Drift / Feature-First / use cases; the code uses Provider / `MaterialPageRoute` / `sqflite` / layer-first with no use-case layer, and there is no login and only 4 of 7 roles. Reviewers comparing report and code will notice. | `pubspec.yaml`; `lib/main.dart`; `lib/domain/entities/user_role.dart:1-5` |

---

## 2. Tooling Results

| Check | Result | Notes |
|---|---|---|
| `flutter pub get` | ✅ OK | 26 transitive packages have newer versions outside constraints (all transitive; no direct dependency is outdated beyond patch level). |
| `flutter pub outdated` | 🟡 | Only transitive packages (`sqflite_*`, `sqlite3`, `vector_math`, etc.). Nothing urgent. |
| `flutter analyze` | ✅ **0 issues** | No errors, warnings or infos. |
| `flutter test` | ⚠️ **38 passed / 1 failed** (39 total) | Fails deterministically: `test/unit/ai_chat_assistant_test.dart` → *"Answers delayed orders query in Arabic and English"* — `LocaleDataException: Locale data has not been initialized` from `lib/core/utils/formatters.dart:11` (`DateFormat(..., 'ar')`). The test (and the service) never call `initializeDateFormatting`. In the running app `flutter_localizations` initializes date symbols, so the bug is test-only; the fix is a one-line `setUpAll(() => initializeDateFormatting())`. |
| `flutter build apk --release` | ❓ **Unverified** | Gradle failed in the audit sandbox with `java.io.IOException: Unable to establish loopback connection` (environment restriction, not a project error). Also note the release build type is signed with the **debug key** (`android/app/build.gradle.kts:32`). |
| Drift / `build_runner` | N/A | The project does **not** use Drift or any code generation; persistence is raw `sqflite` SQL strings. |

### Test coverage by feature

| Feature | Tests |
|---|---|
| Repository (orders, MO generation, stock move, QC, cost ledger, BOM) | 8 unit tests (`test/unit/furniflow_repository_test.dart`) |
| AI chat assistant + role permissions + chat serialization | 12 unit tests (1 failing) |
| Dashboard (loading / error / empty / data / RTL / dark / text scale) | 13 widget tests |
| Navigation shell + More role filter | 6 widget tests |
| **Zero tests:** order creation **screen**, order detail, inventory screen, manufacturing screen, QC screen, costing screen, settings, AI insights screen, theme/locale providers, form validation | — |

---

## 3. Project Inventory

### 3.1 Dependencies (`pubspec.yaml`)

| Package | Used for | Note |
|---|---|---|
| `provider ^6.1.5+1` | State management | Brief expects **Riverpod** — not present. |
| `sqflite ^2.4.4+1`, `sqflite_common_ffi` | Local DB | Brief expects **Drift** — not present. |
| `path`, `path_provider` | DB path | OK |
| `intl ^0.20.2` | Number/date formatting | OK |
| `uuid` | IDs | OK |
| `flutter_localizations` | l10n | OK (custom map-based `AppLocalizations`, not ARB/gen-l10n) |
| `cupertino_icons` | — | Unused in code (harmless). |

**Missing for the stated scope:** `go_router`, `flutter_riverpod`, `drift`/`drift_dev`/`build_runner`, `shared_preferences` (theme/locale persistence), `mobile_scanner` (QR scan), `qr_flutter` (QR generation), `image_picker` (order/defect photos), `fl_chart` (dashboard charts), `pdf`/`printing` and `excel` (exports), `flutter_local_notifications`, `permission_handler`, `file_picker`/`share_plus` (backup/restore), a decimal/money type (`decimal`), an HTTP client (`dio`/`http`) for future backend integration, and **bundled Arabic font files**.

### 3.2 Folder structure

```
lib/
  core/        constants, database, localization, theme, utils
  data/        repositories/ (1 impl), services/ (local AI, remote AI stub)
  domain/      entities/ (13), repositories/ (1 interface), services/ (AI interface)
  presentation/navigation, providers/ (9), screens/ (11 folders), widgets/ (3)
```

- **Layer-first, not Feature-First.** One global `FurniFlowRepository` (~30 methods) serves every module.
- **No use-case layer.** Providers call the repository directly.
- **Layering is otherwise clean:** `lib/domain` imports neither Flutter nor sqflite, and `lib/presentation` never imports `data/` or `core/database` (only `main.dart`, the composition root, does).

### 3.3 Inventory of screens, routes, providers, tables

| Kind | Items |
|---|---|
| **Screens (11)** | Factory Dashboard, Orders List, Create Order, Order Detail, Manufacturing Orders, Inventory, Quality Checks, Cost Analysis, AI Insights, AI Chat Assistant, Settings, More hub (+ 8 modal sheets) |
| **Routes** | No router. All navigation is imperative `Navigator.push(MaterialPageRoute(...))`; tabs via `IndexedStack` in `lib/presentation/navigation/furniflow_navigation_shell.dart`. No named routes, deep links or guards. |
| **Providers (9, `ChangeNotifier`)** | FactoryDashboard, SalesOrders, Manufacturing, Inventory, Quality, Costing, AiAssistant (insights), AiChat, UserRole (+ ThemeProvider, LocaleProvider) |
| **Repositories** | `FurniFlowRepository` (interface) → `FurniFlowRepositoryImpl` (sqflite) |
| **Use cases** | None |
| **DB tables (13)** | customers, products, boms, bom_items, raw_materials, sales_orders, order_items, manufacturing_orders, work_orders, stock_moves, quality_checks, cost_ledgers, chat_messages |

---

## 4. Module Status (12 modules)

Legend: ✅ Done · 🟡 Partial · 🔴 Missing / mock only · ⚠️ Broken
States column: L = Loading, E = Error+retry, Em = Empty, S = Success.

| # | Module | Status | Wired to DB | UI states | AR/EN + RTL | Light/Dark | Notes |
|---|---|---|---|---|---|---|---|
| 1 | Login & Role Management | 🔴/🟡 | No (in-memory) | — | ✅ | ✅ | **No login screen, no demo accounts.** Role switcher dialog in More (`more_screen.dart:1031`). **4 roles**, not 7 (`user_role.dart:1-5`). Role filtering of More modules and AI permissions works and is tested. Role is not persisted. |
| 2 | Dashboard | 🟡 | ✅ Real counts | L ✅ E ✅ Em ✅ S ✅ | ✅ | ✅ | Real KPIs from SQL (`getDashboardMetrics`), delayed-orders and low-stock metrics, skeletons, retry. **No charts**, **no Factory Pulse alerts**. KPI values are real but the *seed data* is engineered (see Risk 2). |
| 3 | Customers & Orders | 🟡 | ✅ create / list / status | L ✅ E ❌ Em ✅ S ✅ | 🟡 | ✅ | Create order (single product, quantity, advance, date) inside a transaction; status update works. **Missing:** customer CRUD screen (CRM is a static modal), measurements, payment history (only one advance figure), images, order timeline, multi-item orders, edit/cancel. |
| 4 | Furniture Configurator | 🔴 | No | — | 🟡 | 🟡 | Static modal with 3 hard-coded models and price strings (`more_screen.dart:771-904`). Not linked to orders, BOM or pricing. |
| 5 | Cost Simulator & BOM | 🟡 | 🟡 | L ✅ E ❌ Em ✅ S ✅ | 🟡 | ✅ | Expected vs actual per MO and manual cost-ledger entries (updates `actual_cost` in a transaction). **But** estimated cost = `basePrice × 0.55`, every order uses `bom-001`, no labor/overhead/waste inputs, no suggested price, **no BOM versions** (only a `version` text column), no simulation. |
| 6 | Inventory & Purchasing | 🟡 | ✅ materials + moves | L ✅ E ❌ Em ✅ S ✅ | 🟡 | ✅ | Materials list, min threshold, inbound/outbound moves (transactional). **Missing:** warehouses, suppliers, purchase requests, approvals, receiving (purchasing is a static modal, `more_screen.dart:929`), consumption auto-linked to production, negative-stock guard. |
| 7 | Production Tracking | 🟡 | ✅ | L ✅ E ❌ Em ✅ S ✅ | 🟡 | ✅ | MO + 6 work orders auto-created on order creation; work orders can be advanced. **Missing:** creation from an *approved* order (orders jump straight to `inProduction`), worker assignment UI (one placeholder name), start/end timestamps per stage, progress %, waste recording, delay detection with delivery impact. |
| 8 | QR & Barcode | 🔴 | No | — | — | — | Mock modal; "scan" shows a hard-coded SnackBar for `MO-2026-0889` (`more_screen.dart:747-756`). No camera, no QR generation, no scan history, no permission flow. |
| 9 | Quality Control | 🟡 | ✅ insert / list | L ✅ E ❌ Em ✅ S ✅ | 🟡 | ✅ | Passed / rework / rejected recorded with defect code. **Missing:** defect photos, rework workflow + cost, re-inspection link, blocking rejected items from packaging. |
| 10 | Tasks & Approvals | 🔴 | No | — | — | — | Static text modal (`more_screen.dart:947`). No tables. |
| 11 | Reports & Notifications | 🔴 | No | — | — | — | Static text with fabricated KPIs (`more_screen.dart:969-992`). No PDF/Excel, no local notifications. |
| 12 | Factory Pulse AI | 🟡 | 🟡 | L ✅ E ❌ Em ❌ S ✅ | 🟡 | ✅ | **Insights screen:** hard-coded list of 3 insights with fixed savings (`furniflow_repository_impl.dart:716-770`), no rule engine, no severity/status tracking. **Chat assistant:** genuinely rule-based over local DB for active/delayed orders, low inventory, bottleneck, top products and overview (`local_rule_intent_ai_service.dart:196-660`), with role checks. But "estimated profit" uses a fixed 58 % cost ratio and "timber optimization" returns the hard-coded 3,420 EGP text. |

### Per-module detail notes

**Error states.** Only the dashboard renders `errorMessage` with a retry action. Every other screen has an `isLoading` spinner and an empty branch, but **no error UI**. All providers capture `errorMessage`, but no other screen reads it (per-screen grep: `errorMessage` count = 0 everywhere except the dashboard).

**Localization.** All screens are bilingual. But **39 `isArabic ? 'ar' : 'en'` ternaries** remain outside `AppLocalizations` (more_screen 11, chat 8, settings 6, costing 5, quality 3, inventory 2, order detail 2, manufacturing 1, insights 1). Entity `localized()` methods also embed strings (`sales_order.dart`, `user_role.dart`, `quality_check.dart`). Navigation labels are duplicated in `navigation_destinations.dart`.

**RTL.** Directionality comes from `MaterialApp` locale, which is correct. A few hard-coded directional values (`left:`/`right:`, `Alignment.centerLeft`, `TextAlign.left/right`) remain in inventory (2), manufacturing (2), orders list (3) and More (2). These need visual verification in Arabic.

**Theme.** Light and dark both work and use the approved palette. Most screens still branch on `isDark` (≈ 323 occurrences across the other screens) instead of `Theme.of(context).colorScheme`. **System theme is not supported**: `ThemeProvider` only toggles light/dark (`lib/core/theme/theme_provider.dart`). **Theme and locale are not persisted** (no `shared_preferences`), so both reset on every launch.

**Form validation** (`create_order_screen.dart`, `inventory_screen.dart`, `cost_analysis_screen.dart`):
- Only 3 validators exist in the whole app (customer name, phone, advance — each only checks "not empty").
- Numbers are parsed with `double.tryParse(...) ?? 0.0`:
  - Non-numeric input is silently treated as 0.
  - **Arabic-Indic digits (`١٢٣`) silently become 0**.
  - **Negative advance is accepted** (`create_order_screen.dart:352`), producing `remaining > total`.
  - An advance greater than the total is accepted.
- Inventory and cost dialogs ignore input ≤ 0 silently, with no message.
- Phone format is not validated.

---

## 5. Cross-Cutting Findings

### 5.1 Architecture
- **Actual flow:** UI → Provider (`ChangeNotifier`) → Repository interface → sqflite repository. **Target:** UI → Riverpod → Use Cases → Repository → Local data source → Drift.
- **Business rules live in the data layer.** Order totals, MO generation, 6 standard routing steps, cost ratio and order numbering sit in `createSalesOrder`. Assistant heuristics live in the service. Neither has a domain use case.
- **Logic inside widgets:** variance math (`cost_analysis_screen.dart:52-57`), totals (`create_order_screen.dart:64`), number parsing in dialogs.
- **No layer violations** in imports: the domain layer is pure Dart.

### 5.2 Database integrity

| Check | Status | Evidence |
|---|---|---|
| Relations declared | ✅ | FKs on bom_items, order_items, MOs, work_orders, stock_moves, QC, cost_ledgers |
| FKs **enforced** | ❌ | No `PRAGMA foreign_keys = ON` / `onConfigure` (`app_database.dart:41-47`); SQLite ignores FKs by default |
| Migrations | ❌ | `version: 1`, no `onUpgrade`; chat table patched with `CREATE TABLE IF NOT EXISTS` after open (`app_database.dart:49`) |
| Transactions for compound ops | 🟡 | ✅ order+items+MO+WOs, stock move+stock, cost entry+MO cost. ❌ `saveCustomer` runs **outside** the order transaction (`furniflow_repository_impl.dart:278`) |
| Inventory only via movements | 🟡 | Stock changes go through `recordStockMove`, but there is no negative-stock check, no link to MO consumption from production, and seeded stock is set directly |
| Duplicate-operation prevention | ❌ | Order number = `COUNT(*)+1` (`:281-286`) → duplicates after deletes or concurrent creates; no unique constraint on `order_number`; no idempotency on double-tap |
| Audit log | ❌ | None |
| Money type | ❌ | `REAL` columns and `double` everywhere |
| BOM versioning | ❌ | Text `version` column only; no version history or effective dates |
| Indexes | ❌ | None (status, customer_id, mo_id lookups are full scans) |
| Seed data realism | ⚠️ | Engineered to 34/128; 92 orders with no items, 31 in-production orders with no MO, only one MO (`mo-001`) with work orders |

### 5.3 No-fake-data review

| Location | Fake / hard-coded item |
|---|---|
| `app_database.dart:468-522` | Placeholder orders generated to force KPI totals |
| `furniflow_repository_impl.dart:697-698` | `?? 128` / `?? 34` fallbacks (unreachable for `COUNT`, but signal intent) |
| `furniflow_repository_impl.dart:284` | `?? 128` in order numbering |
| `furniflow_repository_impl.dart:716-770` | 3 static AI insights with fixed EGP savings |
| `local_rule_intent_ai_service.dart:410, 587-604` | 58 % cost ratio; static 3,420 EGP nesting answer |
| `more_screen.dart:667-1012` | Scanner, configurator, CRM, purchasing, tasks, reports, notifications modals with static content |
| `more_screen.dart` (Factory Pulse tile) | Badge `'3'` is hard-coded, not a count |
| `docs/IMPLEMENTATION_STATUS.md` | Marks QC, costing, warehouse, AI insights as "✅ COMPLETE" — overstated |

### 5.4 Stark dashboard fixes — status

See §6.

### 5.5 Theme & palette
- ✅ Palette tokens match the approved values exactly (`app_colors.dart`: `walnut900 #4A3A34`, `walnut700 #77574A`, `walnut500 #A8836C`, `walnut300 #D0AE92`, `walnut200 #EBD7BE`, `walnut50 #F9F2E4`, dark cards `#604940`).
- ✅ Complete Material 3 `ColorScheme` for both modes plus a `FurniFlowSemanticColors` extension (`app_theme.dart`, `furniflow_semantic_colors.dart`).
- ❌ Theme choice is **not persisted locally**, and there is no System option.
- 🟡 Other screens bypass the scheme via `isDark` ternaries.

### 5.6 Navigation
- ✅ Bottom nav: Home, Orders, Production, Inventory, More. NavigationRail at ≥ 640 px. State is preserved with `IndexedStack`.
- ✅ More hub groups the remaining modules and filters them by role.
- ❌ **No route guards.** Role filtering only hides tiles, so screens remain reachable via the drawer and the dashboard.
- ❌ No named routes or deep links (needed for QR scan → open order).
- 🟡 Drawer (`furniflow_drawer.dart`) duplicates bottom-nav destinations.

### 5.7 Reusable components
Shared: `StatusBadge`, `FurniFlowAppBar`, `FurniFlowDrawer`. **Missing:** a shared card, form text field with numeric parsing, empty-state widget and error-state widget. The dashboard has private `_ErrorState` / `_EmptyOrdersState` / `_SkeletonBox` that other screens don't reuse, so each screen re-implements cards and spinners.

### 5.8 State restoration & drafts
❌ The create-order form keeps state in `TextEditingController`s only. There is no `RestorationMixin` and no draft persistence, so data is lost if the OS kills the app.

### 5.9 Performance
- ❌ **N+1 queries.** `getSalesOrders()` runs one customer query and one items query per order (`furniflow_repository_impl.dart:171-204`), i.e. ~257 queries for 128 orders. It is called by the dashboard, orders list and AI assistant.
- ❌ No pagination; whole tables are loaded into memory.
- ❌ No DB indexes.
- 🟡 Lists use `ListView.builder` in most screens (OK). The dashboard loads all orders to show 6.
- 🟡 Broad `context.watch` of whole providers causes full-screen rebuilds.

### 5.10 Offline data safety
❌ No backup/restore/export of the SQLite file, and no handling for storage-full or file-save errors. DB errors surface only as generic `errorMessage` strings, which most screens never display.

### 5.11 Permissions
N/A today: no camera, storage or notification permissions are declared in `AndroidManifest.xml` and no plugin needs them. When QR and photos are added, use `permission_handler` with a denial fallback.

### 5.12 Responsiveness
✅ The dashboard is tested at 1.3× / 1.5× / 2.0× text on a 360 px width. ❓ **Unverified for all other screens.** Several use fixed-width `Row`s with long Arabic labels (`orders_list_screen.dart`, `order_detail_screen.dart`, `more_screen.dart`) that should get the same test treatment.

### 5.13 API readiness
- ❌ Entities have **no `toJson`/`fromJson`** (only `ChatMessage` has `toMap`/`fromMap`). Row mapping is done inline in the repository.
- 🟡 The repository interface is abstract, so a `RemoteFurniFlowRepository` could implement it. But it is a single god-interface with no paging, filtering or error types (`Result`/`Failure`).
- ✅ Enums exist for `OrderStatus`, `MoStatus`, `WorkOrderStatus`, `WorkCenter`, `QcResult`, `StockMoveType`, `CostCategory`, `UserRole`. Persisted by `.name`, which is stable as long as names don't change.
- ❌ No auth-token storage, HTTP client or base-URL config. `RemoteLlmAiService` is a stub that always falls back (`remote_llm_ai_service.dart`).
- 🟡 Units are free-text (`unit` column). Currency is hard-coded EGP in `Formatters.currency`.

### 5.14 Security honesty
- ✅ The app does not claim real authentication: roles are a dialog switcher, and the remote AI stub explicitly says no secrets on device.
- 🟡 Role checks are UI-only (hidden tiles). The report and demo script should state that demo roles are **not** a security boundary.

---

## 6. Stark Dashboard Fixes — Status

| Item | Status | Evidence |
|---|---|---|
| Error state + retry | ✅ Fixed | `factory_dashboard_screen.dart:90` (`_ErrorState`), `:766`; widget test "Error state shows message and Retry reloads data" |
| Skeleton instead of zeros while loading | ✅ Fixed | `_SkeletonBox` at `:394`, `:448`, `:876`; provider defaults are 0 instead of 34/128 |
| Hard-coded savings number | ✅ Fixed (dashboard only) | Neutral "Explore Material Saving Opportunities" (`:626-631`). ⚠️ The 3,420 EGP figure **still exists** in the repository insights and the chat assistant. |
| Fixed heights breaking text scaling | ✅ Fixed | KPI cards use flexible layout; tests at 1.3×/1.5×/2.0× on 360 px pass |
| Duplicated AI assistant entry points | ✅ Fixed | FAB removed; single header icon (no `FloatingActionButton` in file) |
| Arabic alignment issues | ✅ Fixed | `start` alignment; direction test for AR/EN |
| Incomplete M3 ColorScheme | ✅ Fixed | Full light/dark `ColorScheme` in `app_theme.dart` |
| Unified TextTheme + Arabic font | 🟡 Partial | `AppTypography.textTheme` exists (min 12 sp). **No Arabic font bundled**: `fontFamily = null`, no `fonts:` in pubspec. The nav shell references `'Cairo'`, which isn't bundled. |
| Success / warning / error colors | ✅ Fixed | `FurniFlowSemanticColors` (AA-verified), used by `StatusBadge` |
| Empty states & accessibility | ✅ Fixed (dashboard) | Empty orders + CTA; 48 dp drawer button with tooltip; KPI semantics labels. Not yet applied to other screens. |

---

## 7. End-to-End Demo Scenario Trace

| Step | Status | Where / why |
|---|---|---|
| 1. New customer | 🟡 | Only created implicitly inside Create Order (`saveCustomer`). No customer screen. |
| 2. Custom bedroom order | 🟡 | Works for one catalogue product with quantity. No custom dimensions or spec fields beyond notes. |
| 3. Configurator | ❌ **BREAKS HERE** | Configurator is a static modal, not linked to the order (`more_screen.dart:771`). |
| 4. BOM & cost | ❌ | Order uses `bom-001` and `basePrice × 0.55`. No BOM explosion per configured product. |
| 5. Stock check | ❌ | No material availability check on order creation. |
| 6. Shortage detected | 🟡 | Low stock is visible (dashboard KPI, inventory list, chat). Not tied to an order's BOM requirements. |
| 7. Factory Pulse alert | ❌ | Insights are static; no rule generates an alert from a shortage. |
| 8. Purchase request | ❌ | No purchasing tables or screen. |
| 9. Approval | ❌ | No approvals. |
| 10. Receiving | 🟡 | A manual inbound stock move works (`adjustStock`), but not against a PO. |
| 11. Work order | 🟡 | MO + 6 WOs are generated, but at order creation rather than after approval. |
| 12. Stage tracking via QR | ❌ | Stages can be advanced manually; QR is a mock. |
| 13. Delay detected + delivery impact | 🟡 | Overdue orders are counted (dashboard, chat). No projected-delay computation from stage progress. |
| 14. QC reject → rework → re-inspect | 🟡 | QC result can be recorded. No rework loop or re-inspection link. |
| 15. Packaging | ❌ | No packaging step or gate. |
| 16. Delivery | 🟡 | Order status can be set to delivered manually. |
| 17. Final cost vs estimate | 🟡 | Per-MO variance shown, but the estimate is a ratio. |
| 18. Reflected on dashboard & reports | 🟡 | Dashboard counts update; reports are static. |

**Verdict:** The scenario works through step 2 and **breaks at step 3 (Configurator)**. Steps 4–9 have no implementation.

---

## 8. Step 5b — Branding & Scope Alignment

### 8.1 "FurniFlow" occurrences
- **234 textual occurrences** across `lib/`, `test/`, `pubspec.yaml`, `README.md`, `web/`.
- **59 `package:furniflow_ai/...` imports** in `lib/` + `test/`.
- **Package / IDs:**
  - Dart package `name: furniflow_ai` (`pubspec.yaml:1`).
  - Android `namespace` and `applicationId = "com.furniflow.furniflow_ai"` (`android/app/build.gradle.kts:8,19`).
  - Kotlin path `android/app/src/main/kotlin/com/furniflow/furniflow_ai/MainActivity.kt`.
  - Android label `furniflow_ai` (`AndroidManifest.xml:3`).
  - iOS `CFBundleDisplayName "Furniflow Ai"`, `CFBundleName furniflow_ai` (`ios/Runner/Info.plist`); bundle ID in `ios/Runner.xcodeproj/project.pbxproj`.
  - `web/index.html`, `web/manifest.json`.
- **Code identifiers:** `FurniFlowRepository`, `FurniFlowRepositoryImpl`, `FurniFlowApp`, `FurniFlowNavigationShell/Bar/Item`, `FurniFlowAppBar`, `FurniFlowDrawer`, `FurniFlowSemanticColors`, `FurniFlowTab`.
- **UI strings:** `app_title` = `'FURNIFLOW AI'` / `'فورنيفلو للذكاء الصناعي'` (`app_localizations.dart`); `MaterialApp.title: 'FurniFlow AI'` (`main.dart`).
- **Local DB file:** `furniflow_factory.db` (`app_database.dart:35,38`).
- **Docs:** `README.md`, `docs/ARCHITECTURE.md`, `docs/IMPLEMENTATION_STATUS.md`.
- **Not applicable:** no ARB files, no assets folder, no PDF/Excel headers (exports don't exist yet).

### 8.2 Safe rename plan (do in this order, one commit per step)
1. **User-visible strings only (zero risk):** `app_title` in both languages → `'SANAA'` / `'صَنْعة'`, `MaterialApp.title`, Android `android:label`, iOS `CFBundleDisplayName`, `web/manifest.json` name.
2. **Class identifiers:** IDE "Rename Symbol" for the `FurniFlow*` classes, `FurniFlowTab`, file names (`furniflow_*.dart` → `sanaa_*.dart`). Then `flutter analyze` and `flutter test`.
3. **Dart package name** `furniflow_ai` → `sanaa`: edit `pubspec.yaml`, then replace `package:furniflow_ai/` with `package:sanaa/` in all 59 imports, then `flutter pub get`, analyze, test.
4. **Application ID / bundle ID** → e.g. `com.sanaa.app`: update `namespace`, `applicationId`, move `MainActivity.kt` to the matching package path, update iOS bundle identifier. ⚠️ A new applicationId installs as a **separate app**, so existing on-device data won't carry over (acceptable pre-release).
5. **DB file name:** keep `furniflow_factory.db` *or* rename with a one-time migration: on open, if the old file exists and the new one doesn't, move it. Never rename blindly, or existing local data is orphaned.
6. Update docs and README last.

### 8.3 Official project-form scope vs app

| Scope item | In app? | Recommendation |
|---|---|---|
| Quotations | ❌ Missing | Mobile (create/send quote → convert to order) |
| Invoicing & payments | 🟡 Advance amount only | Mobile: payments ledger + invoice view. Invoice numbering should be server-authoritative later |
| Formula-driven BOMs | ❌ (fixed quantities, `bom-001` reused) | Mobile core: parametric BOM (dimensions → quantities) |
| Cutting lists | ❌ | Mobile (derived from formula BOM) |
| 2D material nesting | ❌ (static text claim) | **Web-only / backend candidate** (computationally heavy); mobile shows results |
| Delivery costs | ❌ | Mobile field on order + cost ledger category |
| Estimated vs actual cost | 🟡 (estimate is a ratio) | Fix estimate source to BOM + labor + overhead |
| Bilingual AI analytics assistant | 🟡 Present, rule-based, partly hard-coded | Keep local rules; remove fixed figures; remote LLM via backend later |

### 8.4 FastAPI + PostgreSQL readiness

| Area | Status |
|---|---|
| OpenAPI-compatible models (`toJson`/`fromJson`, snake_case mapping) | ❌ Not present (only ChatMessage) |
| Remote repository implementation | ❌ None. Interface exists but is a single god-interface without paging, filters or typed errors |
| Auth token handling placeholders | 🟡 `RemoteLlmAiService` accepts `authToken`/`backendGatewayUrl` but does nothing. No secure storage, no interceptor |
| IDs | ✅ UUID v4 for new rows (sync-friendly). Seed IDs are human strings (`so-1001`), which is fine |
| Sync metadata (`updated_at`, `deleted_at`, `version`) | ❌ Mostly missing (only raw_materials has `updated_at`) |
| Enum wire format | ✅ `.name` strings are stable and serializable |

---

## 9. Issues List (ranked)

### Critical
| # | Issue | File | Suggested fix |
|---|---|---|---|
| C1 | Mock modules presented as real (QR, configurator, CRM, purchasing, tasks, reports, notifications) | `more_screen.dart:667-1012` | Implement minimum real versions or clearly label as "Preview / coming soon" before the demo |
| C2 | Engineered seed data (34/128) with orphan orders | `app_database.dart:468-522` | Replace with a smaller, connected seed: every in-production order has an MO + WOs, every order has items |
| C3 | Hard-coded AI insights and savings figures | `furniflow_repository_impl.dart:716-770`; `local_rule_intent_ai_service.dart:587-604` | Build a rule engine over DB data (delay risk, shortage vs BOM, cost overrun, bottleneck) with computed values |
| C4 | Estimated cost = `basePrice × 0.55`; all orders → `bom-001` | `furniflow_repository_impl.dart:320,325` | Use the product's BOM: Σ(qty × (1+scrap%) × unit cost) + labor + overhead |
| C5 | FKs not enforced | `app_database.dart:41-47` | Add `onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON')` |

### High
| # | Issue | File | Suggested fix |
|---|---|---|---|
| H1 | No login / 4 of 7 roles | `user_role.dart` | Demo login screen with seeded accounts; add the 3 missing roles; persist session |
| H2 | Money stored as `REAL`/`double` | `database_tables.dart`, entities | Store integer piastres (`INTEGER`), wrap in a `Money` value object |
| H3 | No migrations | `app_database.dart:43` | Add `onUpgrade` with versioned steps before any schema change |
| H4 | Negative stock possible | `furniflow_repository_impl.dart:535-559` | Check available stock inside the transaction; reject or flag |
| H5 | Duplicate order numbers (`COUNT+1`) | `furniflow_repository_impl.dart:281-286` | Sequence table incremented in the same transaction + `UNIQUE(order_number)` |
| H6 | Numeric parsing: Arabic digits → 0, negatives accepted | `create_order_screen.dart:352`, `inventory_screen.dart:264`, `cost_analysis_screen.dart:367` | Shared `parseLocalizedNumber` (normalize `٠-٩`, `٫`), validators for range, inline errors |
| H7 | No error UI on any screen except the dashboard | all screens | Shared `ErrorState(onRetry)` widget wired to each provider's `errorMessage` |
| H8 | Failing unit test | `test/unit/ai_chat_assistant_test.dart` / `formatters.dart:11` | `setUpAll(() => initializeDateFormatting())` |
| H9 | Orders skip approval (straight to `inProduction`) | `furniflow_repository_impl.dart:300` | Create as `confirmed`; generate the MO on approval |

### Medium
| # | Issue | File | Suggested fix |
|---|---|---|---|
| M1 | N+1 queries in `getSalesOrders` | `furniflow_repository_impl.dart:171-204` | Single JOIN query; add `LIMIT`/paging |
| M2 | No indexes | `database_tables.dart` | Indexes on `sales_orders(status, promised_delivery_date)`, `order_items(order_id)`, `work_orders(mo_id)`, `stock_moves(material_id)` |
| M3 | Theme/locale not persisted, no System theme | `theme_provider.dart`, `locale_provider.dart` | `shared_preferences` + `ThemeMode.system` option |
| M4 | 39 inline `isArabic ?` strings | various | Move to `AppLocalizations` (or migrate to ARB + gen-l10n) |
| M5 | ~323 `isDark` ternaries outside dashboard | various | Use `Theme.of(context).colorScheme` / semantic extension |
| M6 | Arabic font not bundled; nav references `'Cairo'` | `app_typography.dart`, `furniflow_navigation_shell.dart` | Bundle Cairo / IBM Plex Sans Arabic (OFL) under `fonts:` |
| M7 | `saveCustomer` outside the order transaction | `furniflow_repository_impl.dart:278` | Move into the transaction |
| M8 | No route guards; role filtering only hides tiles | navigation | Guard screens by role at navigation time |
| M9 | No audit log | DB | `audit_log(entity, entity_id, action, user_role, at, payload)` written in the same transactions |
| M10 | Release signed with debug key | `android/app/build.gradle.kts:32` | Configure a release keystore before distributing the APK |
| M11 | Docs overstate completion | `docs/IMPLEMENTATION_STATUS.md` | Align with this audit |

### Low
| # | Issue | File | Suggested fix |
|---|---|---|---|
| L1 | Hard-coded `'3'` badge on Factory Pulse tile | `more_screen.dart` | Bind to the insight count |
| L2 | Hard-coded directional values (`left:`/`right:`) | inventory, manufacturing, orders list, More | Use `EdgeInsetsDirectional` / `AlignmentDirectional` |
| L3 | Duplicated nav labels in `navigation_destinations.dart` | — | Use `labelKey` with `AppLocalizations` |
| L4 | `cupertino_icons` unused | `pubspec.yaml` | Remove or keep (harmless) |
| L5 | Drawer duplicates bottom nav | `furniflow_drawer.dart` | Reduce the drawer to profile/settings/role |

---

## 10. Prioritized Roadmap (dependency order)

Effort: **S** ≤ 1 day · **M** 2–4 days · **L** 1–2 weeks.

### Phase 1 — Foundation
1. Fix failing test; enable FK pragma; add `onUpgrade` migration framework — **S**
2. Architecture decision: **keep Provider + sqflite** (lowest risk before the demo) *or* migrate to Riverpod + GoRouter + Drift. If migrating, do it now, before more features — **L**. Either way, update the docs to match the code.
3. Money as integer piastres + `Money` type; indexes; order-number sequence + `UNIQUE` — **M**
4. Shared widgets: `ErrorState`, `EmptyState`, `AppCard`, `NumberField` (Arabic digit parsing + validation) — **M**
5. Persist theme (incl. System) and locale; bundle Arabic font — **S**
6. Demo login + 7 roles + route guards — **M**

### Phase 2 — Business Core
7. Customers CRUD + measurements + payments ledger — **M**
8. Orders: multi-item, approval step (`confirmed` → approved → MO), timeline, images (`image_picker`) — **L**
9. Quotations → order conversion — **M**

### Phase 3 — Manufacturing Core
10. Configurator wired to products, linked to the order — **L**
11. Formula-driven BOM + versions + cutting list; real cost estimate (materials + labor + overhead + waste) + suggested price — **L**
12. Connected, realistic seed data (replace the 34/128 generator) — **M**

### Phase 4 — Factory Operations
13. Inventory: warehouses, suppliers, stock check vs BOM, negative-stock guard, consumption from production — **L**
14. Purchasing: requests → approval → PO → receiving (inbound moves) — **L**
15. Production: worker assignment, stage start/end, progress %, waste, delay projection — **M**
16. QR: `qr_flutter` labels per order/piece + `mobile_scanner` scan → advance stage + scan history — **M**
17. QC: photos, rework loop with cost, re-inspection, packaging gate — **M**
18. Tasks & approvals tables + history — **M**

### Phase 5 — Intelligence & Reports
19. Factory Pulse rule engine (delay risk, shortage, waste, cost overrun, bottleneck) with severity, explanation, recommendation, alert status — **L**
20. Remove hard-coded AI figures; assistant reads Pulse output — **S**
21. Dashboard charts (`fl_chart`) — **M**
22. Reports + PDF (`pdf`/`printing`) + Excel (`excel`) export; local notifications — **L**
23. Backup/restore of the DB file — **S**

### Phase 6 — Testing & Delivery
24. Widget tests for every screen's states + text-scale tests; repository tests for new flows; end-to-end demo-scenario integration test — **L**
25. Rename to SANAA (§8.2) — **M**
26. Release keystore, release build on a real device, performance pass (N+1, paging) — **M**

---

## 11. Backend Integration Requirements (for the backend team)

### Models (snake_case JSON, UUID ids, ISO-8601 UTC timestamps, money as integer piastres)
`Customer`, `Product`, `Bom` (+ `BomVersion`, `BomItem` with formula), `Quotation`, `SalesOrder` (+ `OrderItem`, `Payment`, `OrderAttachment`), `ManufacturingOrder`, `WorkOrder` (+ `StageEvent` start/end/worker), `RawMaterial`, `Warehouse`, `StockMove`, `Supplier`, `PurchaseRequest`, `PurchaseOrder`, `Receipt`, `QualityCheck` (+ `DefectPhoto`, `Rework`), `CostLedger`, `Task`, `Approval`, `PulseAlert`, `AuditLog`, `User` / `Role`. All with `updated_at`, `deleted_at` (soft delete) and `version` for sync.

### Enums (wire values = current Dart `.name`)
`OrderStatus` (draft, confirmed, inProduction, readyForDelivery, delivered, cancelled), `MoStatus`, `WorkOrderStatus`, `WorkCenter` (carpentry, cncMachining, prepSanding, paintingFinishing, upholstery, assembly), `QcResult` (passed, rework, rejected), `StockMoveType`, `CostCategory`, `UserRole` (extend to 7), plus new `ApprovalStatus`, `AlertSeverity`, `AlertStatus`.

### Endpoints the app will need (REST, `/api/v1`)
- `POST /auth/login`, `POST /auth/refresh`, `GET /me`
- CRUD + paging/filter: `/customers`, `/products`, `/boms`, `/quotations`, `/orders`, `/orders/{id}/payments`, `/manufacturing-orders`, `/work-orders/{id}/events`, `/materials`, `/stock-moves`, `/suppliers`, `/purchase-requests`, `/purchase-orders`, `/receipts`, `/quality-checks`, `/tasks`, `/approvals`
- `POST /orders/{id}/approve`, `POST /purchase-requests/{id}/approve`
- `GET /dashboard/kpis`, `GET /reports/{type}?from&to&format=pdf|xlsx`
- `GET /pulse/alerts`, `PATCH /pulse/alerts/{id}`
- `POST /nesting/jobs` (2D nesting, server-side)
- `POST /sync/push`, `GET /sync/pull?since=` (offline-first sync)
- `POST /assistant/query` (LLM gateway; keeps keys off the device)

### Calculations that must become server-authoritative
Order/invoice/quotation numbering · invoice totals, taxes, payments balance · BOM cost roll-up and suggested price · stock levels (movements reconciled server-side) · approval decisions · actual-cost aggregation · KPI and report aggregates · 2D nesting · Pulse alerts across devices · permissions (real RBAC; the local roles are demo-only).

---

## 12. Before the Graduation Demo vs Nice-to-Have

### Must do before the demo
1. Remove or clearly label every mock module (C1) and all fabricated numbers (C2, C3), including the 3,420 EGP text in the chat and insights.
2. Connected, realistic seed data that supports the demo scenario.
3. Real BOM-based cost estimate (C4) and configurator → order link (the scenario breaks at step 3 today).
4. Minimal purchasing flow (request → approve → receive) and stock check / shortage → alert.
5. QR generate + scan to advance a stage (core of the demo story).
6. QC reject → rework → re-inspect loop.
7. Demo login with roles; persist theme and locale; bundle the Arabic font.
8. Error UI on every screen; Arabic digit parsing and validation on all numeric fields.
9. Fix the failing test; FK pragma; verify the release APK on a real device.
10. Align `docs/IMPLEMENTATION_STATUS.md` with reality.

### Nice to have
Full Riverpod/GoRouter/Drift migration (only if time allows; otherwise document the deviation honestly) · Excel export (PDF is enough for the demo) · dashboard charts beyond 1–2 · backup/restore · audit log UI · state restoration of drafts · tablet polish · full SANAA package/applicationId rename (user-visible branding is enough for the demo) · remote repository and sync implementation.

---

## 13. Step 2 Results — Data Integrity & Honesty Fixes

### 13.1 Overview of Changes

1. **Foreign Key Enforcement & Idempotency**
   - SQLite foreign keys are now enabled at database creation and on open via `onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON')` (`lib/core/database/app_database.dart`).
   - Seeding is idempotent: `seedInitialFactoryData` checks whether `sales_orders` already contains records, preventing duplicate inserts on app relaunch.

2. **Realistic, Connected Seed Dataset (Damietta / Dakahlia Furniture Workshop)**
   - **8 Customers:** Real regional accounts in Damietta (Shata furniture city, New Damietta industrial zone, Central Damietta), Mansoura (El-Mashaya hotel fitouts, Tourel residential villa), Cairo (New Cairo villa), Gamasa (tourist resort), and Tanta (interior design studio).
   - **5 Workshop Products & Dedicated BOMs:** Master Bedroom Classic Set (`prod-001` / `bom-001`), Neo-Classic Dining Set (`prod-002` / `bom-002`), Modern Salon Set (`prod-003` / `bom-003`), Living Corner L-shape (`prod-004` / `bom-004`), and Acrylic Kitchen (`prod-005` / `bom-005`). Each product has realistic BOM items and standard scrap factors (5–8%).
   - **18 Sales Orders:** Covering all 6 statuses in the lifecycle:
     - 1 `draft` (initial quotation)
     - 2 `confirmed` (deposit paid, awaiting scheduling)
     - 6 `inProduction` (including 1 delayed/overdue order `so-09` promised in October 2026)
     - 4 `readyForDelivery` (completed and packaged)
     - 4 `delivered` (fully paid and delivered)
     - 1 `cancelled` (cancelled before production)
   - **14 Manufacturing Orders & 84 Work Orders:** Every in-production, ready, and delivered order is backed by an MO with 6 standard routing steps (`carpentry`, `cncMachining`, `prepSanding`, `paintingFinishing`, `upholstery`, `assembly`). Work order statuses strictly reflect MO progress.
   - **5 Quality Control Records:** Real inspector logs including 4 passed inspections and 1 rework inspection (`qc-002`, defect code `DEF-VNR-02` on `mo-006` sanding stage, explaining its delayed status).
   - **10 Cost Ledger Entries:** Actual cost entries categorized by `rawMaterial`, `directLabor`, `machineTime`, and `indirectOverhead`.
   - **39 Stock Moves:** For every raw material, current stock is mathematically balanced with its moves:
     $$\text{current\_stock} = \sum \text{inboundReceipts} - \sum (\text{issuesToProduction} + \text{scrapLosses})$$
     Two materials (`mat-005` High-Density Foam D33 and `mat-008` Blum Hardware) are below safety threshold to naturally trigger the low stock alert.

3. **Dashboard & KPIs — 100% Runtime Computed**
   - Removed all static fallback constants (`?? 128`, `?? 34`, `?? 47`, `?? 46`) in `FurniFlowRepositoryImpl` and `LocalRuleIntentAiService`.
   - All dashboard KPIs (`inProductionCount`, `totalOrdersCount`, `readyOrdersCount`, `deliveredOrdersCount`, `activeWorkOrdersCount`, `delayedOrdersCount`, `lowStockMaterialsCount`) are computed from database queries.
   - Replaced static AI insights (including the hardcoded 3,420 EGP text) with a live query-driven insight generator detecting actual low inventory, delayed orders, and rework bottlenecks.
   - Replaced the fixed `0.58` ratio in `LocalRuleIntentAiService._handleEstimatedProfit` with aggregation over active manufacturing order estimated costs.
   - Bound More screen badges dynamically: Factory Pulse badge reflects live insight count; Notifications badge reflects total active alerts (`delayedOrdersCount + lowStockMaterialsCount`). Removed hardcoded `'3'` badge from the drawer.

4. **Order Creation & Integrity Fixes**
   - In `createSalesOrder`, customer saving now occurs inside the atomic database transaction.
   - Order numbering uses `COUNT(*) + 1` with a zero default fallback instead of `128`.
   - Manufacturing orders now link to the product's actual BOM and compute estimated cost from the BOM instead of hardcoding `bom-001` and `0.55`.

---

### 13.2 Mock Screens Decision Table

| Screen / Bottom Sheet | File & Location | Previous State | Decision Taken | Implementation Detail |
|---|---|---|---|---|
| **Customers & Showrooms (CRM)** | `more_screen.dart:905` | Static text with 4 fake customer names | **Wired to DB** | Connected to `repository.getCustomers()` via `FutureBuilder`. Displays all 8 registered clients with customer type badges, location (city/address), and phone numbers. |
| **Furniture Configurator & BOM** | `more_screen.dart:771` | 3 hardcoded cards with fabricated prices | **Wired to DB** | Connected to `repository.getProducts()` via `FutureBuilder`. Displays real catalog products, SKUs, wood types, dimensions, and base prices from SQLite. Clearly labeled as "Standard Catalog & BOM Specs (3D Customizer in development)". |
| **Notifications & Floor Alerts** | `more_screen.dart:993` | Static text with fake alert strings | **Wired to DB** | Connected to real DB alerts: lists actual low-stock materials (`mat-005`, `mat-008`) and delayed orders (`so-09`), with quick action buttons navigating to Inventory and Orders tabs. Shows honest green empty state when no alerts exist. |
| **QR & Barcode Scanner** | `more_screen.dart:667` | Fake camera container with button triggering hardcoded SnackBar (`MO-2026-0889`) | **Honest Coming Soon** | Removed fake button and SnackBar. Displays honest informative modal explaining that camera/hardware QR integration is scheduled for Phase 4 for artisan shop-floor tracking. |
| **Purchasing & Timber Procurement** | `more_screen.dart:929` | Static text with 3 fake purchase orders (`PO-2026-081`...) | **Honest Coming Soon** | Removed fake PO list. Displays honest empty state explaining that supplier purchasing workflows are scheduled for Phase 4, with a shortcut button to the Inventory tab for active stock management. |
| **Tasks & Work Center Approvals** | `more_screen.dart:947` | Static text with fake sign-offs | **Honest Coming Soon** | Removed fake sign-offs. Displays honest empty state explaining that digital handover sign-offs are scheduled for Phase 4, with a shortcut button to the Production tab. |
| **Executive Factory Reports** | `more_screen.dart:969` | Static text with fabricated KPIs ("34 orders", "96.4%", "4.8%", "28 units/day") | **Honest Coming Soon** | Removed fabricated numbers. Displays honest empty state explaining that official PDF/Excel report exports and OEE metrics are scheduled for Phase 5, with a shortcut button to the Factory Dashboard for real-time KPIs. |

---

### 13.3 Test Suite & Verification Results

1. **Bug Fixes:**
   - Fixed `LocaleDataException: Locale data has not been initialized` in `test/unit/ai_chat_assistant_test.dart` by adding `setUpAll(() async => await initializeDateFormatting('ar', null))`.
2. **Replaced Fixed-Value Tests with Dynamic Computations:**
   - In `test/unit/furniflow_repository_test.dart`: Replaced `exact approved factory metrics (128, 34)` with dynamic computation assertions matching orders in the database.
   - Added test: `Raw material stock equals sum of stock moves for all materials` verifying exact mathematical balance for every material.
   - Added test: `Create order increases dashboard total and inProduction by exactly 1`.
   - Added test: `Completing an order changes dashboard numbers correctly` (inProduction decreases by 1, ready increases by 1).
   - In `test/widget_test.dart`: Replaced fixed assertions for `'34'` and `'128'` with dynamic assertions matching the provider's loaded counts.
   - In `test/widget/furniflow_navigation_test.dart`: Replaced fixed `'34'` assertion on dashboard tab mount with dynamic provider count assertion.
3. **Verification Command Outputs:**
   - `flutter analyze` → **0 issues found** (ran in 7.7s).
   - `flutter test` → **42 passed / 0 failed** (42 total, 100% pass rate).

---

### 13.4 Still Unresolved (Queued for Subsequent Steps)

- **UI Error States on Secondary Screens (H7):** Screens other than the dashboard need shared `ErrorState` handling.
- **Form Validation & Arabic Digit Parsing (H6):** `create_order_screen`, `inventory_screen`, and `cost_analysis_screen` still use `double.tryParse` without Arabic-Indic (`٠-٩`) digit normalization.
- **Theme & Locale Persistence (M3):** Theme and locale preferences reset on app restart (needs `shared_preferences`).
- **Arabic Font Bundling (M6):** System fonts still used; OFL font (Cairo / IBM Plex Sans Arabic) needs bundling in `pubspec.yaml`.
- **Money Representation (H2):** Money remains stored as `REAL`/`double` rather than integer piastres.

---

## 14. Step 3 Results — Foundation Hardening

**Execution Date:** November 2026  
**Status:** Completed  
**Branch:** `master`  
**Commits:**
- `fa54356`: `feat(domain): store money in integer piastres with Money value type and relative seed dates`
- `71247ea`: `feat(ui): add Sanaa shared components, MoreHubProvider and wire loading/empty/error states`
- `f03de31`: `feat(validation): add digit normalization and form validators`
- `d298c84`: `feat(prefs): persist theme mode and locale with shared_preferences`
- `2c495c9`: `feat(typography): bundle Cairo OFL font asset and unify TextTheme`

---

### 14.1 Summary of Architectural & Hardening Changes

#### 1. Money Value Type & Integer Piastres Storage
- **Domain Value Type (`lib/domain/entities/money.dart`):**
  - Immutable value type storing all monetary values as `INTEGER` piastres (`1 EGP = 100 piastres`).
  - Implements arithmetic (`+`, `-`), scalar multiplication (`multiplyByQuantity`, `multiplyByPercentage` with explicit `round()`), comparisons (`<`, `<=`, `>`, `>=`, `==`), and zero singleton (`Money.zero`).
  - Built-in localized formatting `format({bool isArabic, bool showDecimals})` outputting standard Damietta currency notations (`ج.م` / `EGP`).
- **Domain Entities Updated:**
  - `Product` (`Money basePrice`)
  - `Bom` (`Money totalEstimatedCost`), `BomItem` (`Money unitCost`, `Money lineCost`)
  - `RawMaterial` (`Money averageCost`)
  - `SalesOrder` (`Money totalAmount`, `Money advancePayment`, `Money remainingBalance`), `OrderItem` (`Money unitPrice`, `Money subtotal`)
  - `ManufacturingOrder` (`Money estimatedCost`, `Money actualCost`, `Money costVariance`)
  - `StockMove` (`Money costPerUnit`, `Money totalCost`)
  - `CostLedger` (`Money amount`)
  - `AiInsight` (`Money estimatedSavings`)
- **Database Schema Version 2 (`lib/core/database/app_database.dart`):**
  - Bumped schema version to `2`.
  - All financial columns updated from `REAL` to `INTEGER NOT NULL`.
  - Migration handler `upgradeToVersion2(db)` safely transforms existing SQLite `REAL` values to `INTEGER` piastres using `CAST(ROUND(col * 100) AS INTEGER)`.

#### 2. Relative Seed Dates
- **Dynamically Computed Timeline:** All seed dates in `seedInitialFactoryData` are generated relative to `DateTime.now()` at seeding time rather than fixed historical dates:
  - Delivered orders (`so-01` to `so-07`): Completed 10–50 days in the past.
  - In-Production active orders: Due in 6–19 days into the future.
  - Overdue order: Exactly one order (`so-09`, Salon Queen) is overdue by ~3 days (`now.subtract(Duration(days: 3, hours: 1))`) with MO status `delayed`, triggering live production delay alerts.
  - Ready orders (`so-08`): Due in 3 days.
  - Confirmed / Draft orders: Due in 28–40 days.
  - All related work orders, stock moves, QC records, and cost ledger entries synchronize their timestamps with order lifecycles.

#### 3. Presentation Layer Cleanup in More Screen Hub
- **`MoreHubProvider` (`lib/presentation/providers/more_hub_provider.dart`):**
  - Extracted customer directory, configurator product catalog, and notification feed state into a dedicated ChangeNotifier provider.
  - Eliminated all direct repository calls and raw `FutureBuilder` logic from `MoreScreen`.
- **Honest Configurator Messaging:**
  - Replaced misleading "3D Customizer in development" with honest workshop copy:
    *"مواصفات قياسية من قاعدة البيانات المحلية — أداة التهيئة للمقاسات والمواصفات الخاصة قيد التطوير"* ("Standard specs from local DB — custom dimension configurator tool under development").

#### 4. Shared UI States & Component Library
- **`SanaaCard` (`lib/presentation/widgets/sanaa_card.dart`):** Consistent workshop card container with theme-aware background, rounded borders, optional border accents, and tap callbacks.
- **`SanaaTextField` (`lib/presentation/widgets/sanaa_text_field.dart`):** Standardized input with workshop border styling and validator integration.
- **`StatusChip` (`lib/presentation/widgets/status_chip.dart`):** Status chip with factory constructors for `order`, `mo`, `qc`, and `workOrder`.
- **`LoadingSkeleton` (`lib/presentation/widgets/loading_skeleton.dart`):** Shimmer skeleton animations with `LoadingSkeleton.list()`, `card()`, `line()`, and `circle()`.
- **`EmptyStateWidget` (`lib/presentation/widgets/empty_state_widget.dart`):** Standardized empty state with icon, title, descriptive message, and optional action button.
- **`ErrorStateWidget` (`lib/presentation/widgets/error_state_widget.dart`):** Standardized error presentation with icon, message, and `onRetry` callback.
- **Wired Across All Secondary Screens:**
  - `orders_list_screen.dart` (Skeleton loading, empty state with "New Order" action, error state with retry, `SanaaCard`, `StatusChip.order`).
  - `manufacturing_orders_screen.dart` (Skeleton loading, empty state, error state with retry, `StatusChip.mo`, `StatusChip.workOrder`).
  - `inventory_screen.dart` (Skeleton loading, empty state, error state with retry, `SanaaCard`, low stock `StatusChip`).
  - `quality_checks_screen.dart` (Skeleton loading, empty state with "New Inspection" action, error state with retry, `SanaaCard`, `StatusChip.qc`).

#### 5. Form Validation & Arabic Numeral Normalization
- **`NumberNormalizer` (`lib/core/utils/number_normalizer.dart`):**
  - Normalizes Eastern Arabic-Indic (`٠-٩`) and Persian (`۰-۹`) digits to ASCII `0-9`.
  - Normalizes Arabic decimal separator (`٫`) and commas (`,`) to ASCII period (`.`).
  - Strips Arabic thousand separators (`٬`).
  - Cleans and normalizes Egyptian mobile phone formats (`+20`, `002`, spaces, hyphens).
- **`FormValidators` (`lib/core/utils/form_validators.dart`):**
  - `required`: Non-empty check with bilingual messages.
  - `positiveNumber` / `positiveInteger`: Normalizes Arabic digits and enforces `> 0` or `>= 0`.
  - `egyptianPhone`: Validates 11-digit Egyptian mobile phone numbers (`010`, `011`, `012`, `015`).
  - `dimensionInLimits`: Validates furniture dimensions within realistic workshop manufacturing bounds (e.g. 5–600 cm).
  - `depositNotExceedingTotal`: Prevents advance deposit from exceeding the order total amount.
- **Form Integration:**
  - Applied to `create_order_screen.dart` (customer name, Egyptian mobile phone, deposit <= total).
  - Applied to `inventory_screen.dart` (`_showAdjustStockDialog` parses Arabic quantities).

#### 6. Preferences Persistence
- **Package:** Integrated `shared_preferences: ^2.5.6`.
- **`ThemeProvider`:** Persists `'sanaa_theme_mode'` (`light`, `dark`, `system`); restores on app launch; exposes `setThemeMode(mode)` and `toggleTheme()`.
- **`LocaleProvider`:** Persists `'sanaa_locale_code'` (`ar`, `en`); restores on app launch; defaults to Arabic (`ar`).
- Pre-initialized in `main.dart` before `runApp`.

#### 7. Arabic OFL Font Asset & Typography
- **Asset:** Bundled OFL font `Cairo.ttf` in `assets/fonts/Cairo.ttf`.
- Registered under `fonts:` in `pubspec.yaml`.
- Set `AppTypography.fontFamily = 'Cairo'` in `lib/core/theme/app_typography.dart`, applied uniformly across both light and dark themes.
- Verified zero text clipping or layout overflow at text scale 1.3, 1.5, and 2.0 on 360px viewports in both Arabic and English.

---

### 14.2 Database Migration Notes (V1 → V2)

| Table | Column | V1 Type | V2 Type | Migration Formula |
|---|---|---|---|---|
| `products` | `base_price` | `REAL` | `INTEGER` | `CAST(ROUND(base_price * 100) AS INTEGER)` |
| `boms` | `total_estimated_cost` | `REAL` | `INTEGER` | `CAST(ROUND(total_estimated_cost * 100) AS INTEGER)` |
| `bom_items` | `unit_cost` | `REAL` | `INTEGER` | `CAST(ROUND(unit_cost * 100) AS INTEGER)` |
| `raw_materials` | `average_cost` | `REAL` | `INTEGER` | `CAST(ROUND(average_cost * 100) AS INTEGER)` |
| `sales_orders` | `total_amount` | `REAL` | `INTEGER` | `CAST(ROUND(total_amount * 100) AS INTEGER)` |
| `sales_orders` | `advance_payment` | `REAL` | `INTEGER` | `CAST(ROUND(advance_payment * 100) AS INTEGER)` |
| `sales_orders` | `remaining_balance` | `REAL` | `INTEGER` | `CAST(ROUND(remaining_balance * 100) AS INTEGER)` |
| `order_items` | `unit_price` | `REAL` | `INTEGER` | `CAST(ROUND(unit_price * 100) AS INTEGER)` |
| `manufacturing_orders` | `estimated_cost` | `REAL` | `INTEGER` | `CAST(ROUND(estimated_cost * 100) AS INTEGER)` |
| `manufacturing_orders` | `actual_cost` | `REAL` | `INTEGER` | `CAST(ROUND(actual_cost * 100) AS INTEGER)` |
| `stock_moves` | `cost_per_unit` | `REAL` | `INTEGER` | `CAST(ROUND(cost_per_unit * 100) AS INTEGER)` |
| `cost_ledgers` | `amount` | `REAL` | `INTEGER` | `CAST(ROUND(amount * 100) AS INTEGER)` |

---

### 14.3 Test Results & Verification

1. **New Unit & Widget Test Suites Added:**
   - `test/unit/money_test.dart` (10 tests):
     - Integer piastre precision (1 EGP = 100 piastres)
     - `Money.zero`
     - Addition & subtraction without floating-point precision loss
     - `multiplyByQuantity` with explicit rounding
     - `multiplyByPercentage` with scrap factor rounding
     - Comparisons (`<`, `<=`, `>`, `>=`) and equality
     - Localized formatting (`EGP` in EN, `ج.م` in AR)
     - `BomItem` lineCost with standard quantity + scrap factor
     - BOM total aggregation in piastres
     - V1 $\to$ V2 SQLite migration safety verification
   - `test/unit/form_validators_test.dart` (13 tests):
     - Arabic-Indic digits `٠-٩` normalization to ASCII `0-9`
     - Eastern Arabic-Indic / Persian digits `۰-۹` normalization
     - Arabic decimal separator (`٫`) and comma (`.`) normalization
     - Thousand separator (`٬`) stripping
     - `tryParseDouble` and `tryParseInt` with Arabic numerals
     - `normalizePhone` with Egyptian formats (`+20`, `002`, `010`, `011`, `012`, `015`)
     - `FormValidators.required`
     - `FormValidators.positiveNumber`
     - `FormValidators.positiveInteger`
     - `FormValidators.egyptianPhone`
     - `FormValidators.dimensionInLimits`
     - `FormValidators.depositNotExceedingTotal`
   - `test/unit/preferences_persistence_test.dart` (7 tests):
     - `ThemeProvider` default light mode
     - `ThemeProvider` restore dark mode from preferences
     - `ThemeProvider` restore system mode from preferences
     - `ThemeProvider` toggle and persist to `SharedPreferences`
     - `LocaleProvider` default Arabic locale
     - `LocaleProvider` restore English locale from preferences
     - `LocaleProvider` toggle and persist to `SharedPreferences`

2. **Automated Verification Results:**
   - `flutter analyze` → **0 issues found** (0 warnings, 0 errors, 0 infos).
   - `flutter test` → **72 passed / 0 failed** (72 total tests, 100% pass rate).
   - Text scaling verified at 1.3x, 1.5x, and 2.0x on 360px viewport: zero overflow errors.

---

### 14.4 Status & Unresolved Items

- **Unresolved Items:** **0** (All 7 tasks completed, verified, and committed).
- **Stack Kept Intact:** Provider, SQLite (sqflite / sqflite_common_ffi), Navigator.
- **Factory Pipeline Preserved:** Sales Order $\to$ Manufacturing Order $\to$ 6 Work Orders $\to$ Stock Moves $\to$ Quality Checks $\to$ Cost Ledger.

---

## 15. Step 4 Results — Order Journey (Order → BOM → Stock → Purchasing)

**Execution Date:** November 2026  
**Status:** Completed  
**Branch:** `master`  
**Commits:**
- `0078817`: `feat(step4): task 0 quick fixes - derived delay, reset demo data, Cairo OFL font`
- `14252e2`: `feat(step4): domain models, BOM scaling calculator, unit tests`
- `431fc93`: `feat(step4): schema v3 migration and repository implementation for order journey`
- `dfa0f8f`: `feat(step4): presentation layer - configurator, simulator, purchasing, approvals, audit screens`
- `Pending`: `feat(step4): complete step 4 order journey with end-to-end integration verification`

---

### 15.1 Summary of Changes

#### Task 0: Quick Fixes & Hygiene
1. **Derived Lateness / Delay:**
   - Removed `delayed` as a persistent database status for orders and manufacturing orders.
   - Migrated existing seed data and model definitions to derive delay dynamically at runtime via `isDelayed`:
     $$\text{isDelayed} = (\text{now} > \text{promisedDeliveryDate}) \land (\text{status} \neq \text{delivered}) \land (\text{status} \neq \text{cancelled})$$
   - Updated Dashboard KPI tiles, lists, notifications, and AI Assistant query handlers to rely on this derived property.
2. **Settings "Reset Demo Data":**
   - Added a dedicated "Reset Demo Data" option under Settings with a confirmation dialog in both Arabic and English.
   - Cleans the local SQLite database and re-seeds it with realistic relative timestamps computed from `DateTime.now()`.
3. **Cairo OFL Font License & Assets:**
   - Added `assets/fonts/OFL.txt` containing the Open Font License for the Cairo font.
   - Ensured font configuration in `pubspec.yaml` properly loads static weights (regular, medium, semi-bold, bold) without glyph clipping.
4. **Clean Repository:**
   - Verified no temporary or scratch scripts were committed.

#### Task 1: Furniture Configurator (Custom Specs)
- **Database Table (`order_item_specs`):**
  - Columns: `id`, `order_item_id`, `product_id`, `length_cm`, `width_cm`, `height_cm`, `wood_type`, `finish_color`, `fabric_type`, `accessories_json`, `quantity`, `notes`, `created_at`.
- **Configurator Screen (`lib/presentation/screens/configurator/furniture_configurator_screen.dart`):**
  - Allows artisans and workshop managers to enter custom dimensions (validated between 5 cm and 600 cm), select wood species (Beech, Oak, Mahogany, Red Wood, Muski), specify paint/lacquer finish, optional upholstery fabric, accessories (soft-close hinges, brass pulls, LED strips, slide rails), and item notes.
  - Linked directly from Order Creation and Order Details screens.
  - Follows Sanaa UI design standards: `SanaaCard`, `SanaaTextField`, localized labels, loading/empty/error states.

#### Task 2: BOM Scaling & Real-time Cost Simulator
- **Domain Scaling Engine (`lib/domain/services/bom_scaling_calculator.dart`):**
  - Formulates order-specific BOM requirements by scaling base catalog specifications against custom dimensions.
  - Classifies materials into scaling groups:
    - **Surface Area Scaling** (wood, timber, sheet panels, paints, varnishes) using the 3D bounding box surface ratio.
    - **Upholstery Area Scaling** (upholstery fabric, high-density foam) using the seat and backrest planar area ratio.
    - **Fixed 1:1 Scaling** (hardware, brass handles, drawer slides, packaging).
  - Cost breakdown calculation:
    - Direct Materials Cost = $\sum (\text{scaled\_qty} \times (1 + \text{scrap\_factor}) \times \text{unit\_cost})$
    - Direct Labor Cost = $\sum (\text{hours} \times \text{rate})$
    - Factory Overhead = $\text{Direct Materials} \times \text{Overhead Rate}$
    - Total Cost = $\text{Materials} + \text{Labor} + \text{Overhead}$
    - Suggested Selling Price = $\frac{\text{Total Cost}}{1 - \text{Target Margin}}$
- **Versioning & Approval Lock:**
  - Saves each recalculated BOM as a numbered version (`v1`, `v2`, ...).
  - Once a version is Approved by the workshop owner or manager, it becomes locked (`is_approved = 1`).
  - The Manufacturing Order's estimated budget is locked to this approved version.
- **Cost Simulator Screen (`lib/presentation/screens/costing/bom_simulator_screen.dart`):**
  - Interactive sliders for Waste/Scrap % (0–30%), Labor Rate (50–300 EGP/hr), and Target Margin % (10–60%).
  - Live cost breakdown recalculation in `Money` without mutating the database until the user explicitly taps "Save as New Version" or "Approve & Lock".

#### Task 3: Stock Reservation & Shortage Detection
- **Database Table (`stock_reservations`):**
  - Columns: `id`, `order_id`, `material_id`, `quantity_reserved`, `status` (`active`, `consumed`, `released`), `created_at`.
- **Available Stock Calculation:**
  - $\text{Available Stock} = \text{Current On-Hand Stock} - \sum \text{Active Reservations from Other Orders}$.
  - When an order is confirmed, available quantities are reserved.
  - Order details screen features an interactive Material Availability Card categorizing required BOM items into:
    - **Available:** Stock fully covers requirement.
    - **Partially Available:** Available stock covers part of requirement; deficit identified.
    - **Shortage:** Zero available stock; full quantity needed.

#### Task 4: Factory Pulse Shortage Alerts
- **Database Table (`pulse_alerts`):**
  - Columns: `id`, `order_id`, `material_id`, `alert_type`, `severity` (`low`, `medium`, `high`, `critical`), `title_ar`, `title_en`, `explanation_ar`, `explanation_en`, `recommended_action_ar`, `recommended_action_en`, `status` (`open`, `acknowledged`, `resolved`), `created_at`, `resolved_at`.
- **Pulse Alert Lifecycle:**
  - Automated rule evaluates shortages whenever an order is confirmed or inventory moves occur.
  - Idempotent: Prevents duplicate open alerts for the same order and material.
  - Automatically resolves open alerts when receiving goods brings available stock to sufficiency.
  - Surfaced on the Factory Dashboard as a pulsating shortage alert banner and in the Notifications screen with a 1-tap "Create Purchase Request" action.

#### Task 5: Suppliers, Purchase Requests & Role-Gated Approvals
- **Database Tables (`suppliers`, `purchase_requests`, `purchase_request_items`, `approvals`):**
  - Complete vendor registry and procurement lifecycle.
  - Status progression: `draft` $\to$ `pendingApproval` $\to$ `approved` / `rejected` $\to$ `ordered` $\to$ `received`.
- **One-Tap Purchase Request Creation:**
  - Initiated directly from a shortage alert; automatically prefills required deficit plus standard 10% safety buffer.
  - Validates and prevents duplicate open purchase requests for the same material and order.
- **Role-Gated Approvals:**
  - Only `UserRole.owner` and `UserRole.productionSupervisor` (Manager) are permitted to approve or reject purchase requests.
  - Records full approval history with user ID, role, decision, review comments, and timestamp in the `approvals` table.
- **Atomic Goods Receiving Transaction:**
  - Executed inside a single SQLite transaction:
    1. Creates inbound `stock_moves` record with receipt timestamp and unit cost.
    2. Updates raw material on-hand stock and computes new weighted average unit cost.
    3. Updates purchase request status to `received`.
    4. Records entry in `audit_log`.
    5. Re-evaluates shortage rules to automatically resolve linked `pulse_alerts`.
- **Replaced Mock Screens:**
  - Replaced legacy "Coming soon" Purchasing and Tasks & Approvals modals in `more_screen.dart` with full-featured production screens: `PurchasingScreen` and `TasksApprovalsScreen`.

#### Task 6: Comprehensive Factory Audit Log
- **Database Table (`audit_log`):**
  - Columns: `id`, `entity_type`, `entity_id`, `action`, `details_json`, `performed_by`, `user_role`, `created_at`.
  - Captures: BOM approvals, Purchase Request approvals/rejections, Goods Receiving transactions, and Sales Order status transitions.
- **Audit Log Screen (`lib/presentation/screens/audit/audit_log_screen.dart`):**
  - Accessible from the More screen hub. Provides workshop owners with an immutable, chronologically ordered audit trail with bilingual descriptions and action badges.

---

### 15.2 Database Schema Version 3 & Migration Notes

```
Database Schema: Version 2 -> Version 3
Migration Handler: upgradeToVersion3(Database db)
```

**New Tables Added:**
1. `order_item_specs`: Stores custom furniture dimensions and finishing details per line item.
2. `order_boms`: Header table for customized, versioned BOMs.
3. `order_bom_items`: Line items detailing scaled quantities, unit costs, scrap factors, and scaling formulas.
4. `stock_reservations`: Tracks material allocations to prevent double-promising stock across orders.
5. `pulse_alerts`: Actionable manufacturing delay and shortage alerts.
6. `suppliers`: Vendor directory with contact information and payment terms.
7. `purchase_requests`: Procurement orders for timber, panels, hardware, and finishes.
8. `purchase_request_items`: Line-item breakdown of purchase requisitions.
9. `approvals`: Formal digital sign-offs with role verification.
10. `audit_log`: System-wide audit log for compliance and operational transparency.

**Backward Compatibility:**
- Schema version 1 and version 2 databases are seamlessly upgraded sequentially (`v1 -> v2 -> v3`) without data loss or dropping tables.

---

### 15.3 Mathematical Formulas & Domain Specifications

#### 1. Surface Area Scaling Ratio ($R_{\text{surface}}$)
Used for wood framing, lumber, MDF/plywood panels, and surface coatings:
$$R_{\text{surface}} = \frac{2(L_1 W_1 + L_1 H_1 + W_1 H_1)}{2(L_0 W_0 + L_0 H_0 + W_0 H_0)}$$
where $(L_0, W_0, H_0)$ are the base catalog dimensions and $(L_1, W_1, H_1)$ are the custom dimensions in centimeters.

#### 2. Upholstery Area Scaling Ratio ($R_{\text{fabric}}$)
Used for upholstery fabric, leather, lining, and cushioning foam:
$$R_{\text{fabric}} = \frac{L_1 W_1 + L_1 H_1}{L_0 W_0 + L_0 H_0}$$

#### 3. Material Quantity Scaling
$$\text{Scaled Quantity} = \text{Base Quantity} \times R \times (1 + \text{Scrap Factor})$$

#### 4. Target Profit Margin Pricing Formula
$$\text{Suggested Selling Price} = \frac{\text{Total Manufacturing Cost}}{1 - \frac{\text{Target Margin \%}}{100}}$$

#### 5. Weighted Average Cost on Receiving
$$\text{New Average Cost} = \frac{(\text{Existing Stock} \times \text{Existing Average Cost}) + (\text{Received Qty} \times \text{Purchase Unit Cost})}{\text{Existing Stock} + \text{Received Qty}}$$

---

### 15.4 Test Suite Results

| Test Suite | File | Tests | Status |
|---|---|:---:|:---:|
| **BOM Scaling Calculator** | `test/unit/bom_scaling_calculator_test.dart` | 7 | Pass |
| **Stock & Purchasing Lifecycle** | `test/unit/stock_and_purchasing_test.dart` | 3 | Pass |
| **Full Order Journey Integration** | `test/unit/order_journey_integration_test.dart` | 1 | Pass |
| **Money Value Type** | `test/unit/money_test.dart` | 10 | Pass |
| **Form Validation & Digit Normalizer** | `test/unit/form_validators_test.dart` | 13 | Pass |
| **Preferences Persistence** | `test/unit/preferences_persistence_test.dart` | 7 | Pass |
| **AI Assistant & Permissions** | `test/unit/ai_chat_assistant_test.dart` | 27 | Pass |
| **Repository Math & Seed Data** | `test/unit/furniflow_repository_test.dart` | 4 | Pass |
| **Navigation Shell Integration** | `test/widget/furniflow_navigation_test.dart` | 4 | Pass |
| **Dashboard Screen & Text Scaling** | `test/widget/factory_dashboard_screen_test.dart` | 12 | Pass |
| **App Shell Mount** | `test/widget_test.dart` | 1 | Pass |
| **Total Automated Tests** | | **89** | **100% Pass** |

- **Static Analysis:** `flutter analyze` completed with **0 issues found**.
- **Layout & Accessibility Verification:** Verified at 1.3x, 1.5x, and 2.0x text scaling on a 360px viewport; zero clipping or overflow.

---

### 15.5 Unresolved Items

- **None:** All Step 4 requirements (Tasks 0 through 6) are implemented, verified with automated unit and integration tests, and strictly adhere to offline-first SQLite architecture with Provider state management.



