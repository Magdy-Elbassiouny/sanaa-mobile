# SANAA (صَنْعة) — Full Project Status Report (Read-Only)

**Project Title:** SANAA — Smart AI for Next-generation Artisan & Automation (Arabic: صَنْعة)  
**Former Codebase Name:** FurniFlow AI  
**Scope:** Offline-first Flutter mobile app for Damietta & Mansoura furniture workshops (MES / ERP)  
**Verification Date:** November 4, 2026  
**Audit Mode:** Strict Read-Only &bull; Verified against live codebase, SQLite schema, test runner, and compiler output  
**Repository State:** Clean (`0` modified source files)

---

## 1. Project Snapshot

### 1.1 Git Snapshot
* **Current Branch:** `master`
* **Latest Commit Hash:** `380a8339bc9fac6a02155d5855abef6be8137522`
* **Total Commit Count:** `18` commits
* **Uncommitted Changes:** None (Working tree clean; `docs/` contains audit reports and preview)
* **Last 15 Commits (Chronological History):**
  1. `380a833` &mdash; `feat(step4): complete step 4 order journey with end-to-end integration verification and report`
  2. `dfa0f8f` &mdash; `feat(ui): implement Furniture Configurator, BOM Cost Simulator, Purchasing, Approvals, and Audit Log screens`
  3. `431fc93` &mdash; `feat(data): implement schema v3, stock reservation, pulse alerts, and purchasing transaction pipeline`
  4. `14252e2` &mdash; `feat(domain): add BOM scaling formula, cost simulator math and order journey entities`
  5. `0078817` &mdash; `feat(core): derive order delays dynamically, add demo data reset, and bundle font OFL license`
  6. `553047a` &mdash; `docs: add Section 14 to AUDIT_REPORT.md with Step 3 results`
  7. `2c495c9` &mdash; `feat(typography): bundle Cairo OFL font asset and unify TextTheme`
  8. `d298c84` &mdash; `feat(prefs): persist theme mode and locale with shared_preferences`
  9. `f03de31` &mdash; `feat(validation): add digit normalization and form validators`
  10. `71247ea` &mdash; `feat(ui): add Sanaa shared components, MoreHubProvider and wire loading/empty/error states`
  11. `fa54356` &mdash; `feat(domain): store money in integer piastres with Money value type and relative seed dates`
  12. `21fc70d` &mdash; `docs: add Step 2 results to AUDIT_REPORT.md`
  13. `268a1de` &mdash; `feat(ui): wire customers and configurator to DB and replace fake modals with honest coming-soon states`
  14. `851f118` &mdash; `test: replace fixed value assertions with dynamic calculations and add order creation tests`
  15. `9338006` &mdash; `fix(data): replace fixed seed data with realistic Damietta dataset and enforce foreign keys`

### 1.2 Tooling & Environment
* **Flutter Version:** `3.44.5` (channel stable, revision `f94f4fc76b`)
* **Dart Version:** `3.12.2` &bull; **DevTools Version:** `2.57.0`
* **Application Package Name:** `com.furniflow.furniflow_ai` (`android/app/build.gradle.kts:8,19`)
* **Android Application Label:** `"furniflow_ai"` (`android/app/src/main/AndroidManifest.xml:7`)
* **Pubspec Version:** `1.0.0+1` (`pubspec.yaml:19`)
* **SDK Constraint:** `sdk: ^3.12.2` (`pubspec.yaml:22`)

### 1.3 Dependencies Audit

| Dependency Name | Declared Version | Purpose in Project | Active Usage in Code | Status |
|---|:---:|---|:---:|:---:|
| `flutter` | SDK | Framework UI engine | Core | ✅ Active |
| `flutter_localizations` | SDK | Built-in localization delegates (AR/EN) | `main.dart`, `app_theme.dart` | ✅ Active |
| `provider` | `^6.1.5+1` | Reactive state management across app | 25 files in `lib/presentation/` | ✅ Active |
| `sqflite` | `^2.4.4+1` | SQLite database plugin for mobile | `furniflow_repository_impl.dart` | ✅ Active |
| `sqflite_common_ffi` | `^2.4.3` | SQLite desktop engine for Windows & test harness | `main.dart`, `app_database.dart`, test suite | ✅ Active |
| `path` | `^1.9.1` | Filesystem path joining and manipulation | `app_database.dart` | ✅ Active |
| `path_provider` | `^2.1.6` | Documents directory resolution on device | `app_database.dart` | ✅ Active |
| `intl` | `^0.20.2` | Date formatting and Arabic currency strings | `formatters.dart`, `money.dart` | ✅ Active |
| `uuid` | `^4.6.0` | Unique identifier generation for entities | `id_generator.dart` | ✅ Active |
| `shared_preferences` | `^2.5.6` | Theme mode & locale preference persistence | `main.dart`, `locale_provider.dart`, `theme_provider.dart` | ✅ Active |
| `cupertino_icons` | `^1.0.8` | iOS Cupertino icon glyphs | 0 files | ⚠️ **Unused** |
| `flutter_lints` (dev) | `^6.0.0` | Flutter official static analysis rules | `analysis_options.yaml` | ✅ Active |
| `flutter_test` (dev) | SDK | Unit & widget test runner binding | All 11 test files | ✅ Active |

---

## 2. Tooling Results

### 2.1 Static Analysis (`flutter analyze`)
* **Command Executed:** `flutter analyze`
* **Result:** **0 issues found** (0 errors, 0 warnings, 0 infos). Execution duration: 5.3s.

### 2.2 Test Suite Execution (`flutter test`)
* **Command Executed:** `flutter test`
* **Outcome:** **83 passed / 0 failed** (100% pass rate across 11 test suites).

| # | Test Suite File | Category | Tests | Status |
|:---:|---|:---:|:---:|:---:|
| 1 | `test/unit/ai_chat_assistant_test.dart` | Unit & Intents | 12 | ✅ Pass |
| 2 | `test/unit/bom_scaling_calculator_test.dart` | Unit & Math Formulas | 7 | ✅ Pass |
| 3 | `test/unit/form_validators_test.dart` | Unit & Digit Normalizer | 13 | ✅ Pass |
| 4 | `test/unit/furniflow_repository_test.dart` | Unit & Seed Verification | 11 | ✅ Pass |
| 5 | `test/unit/money_test.dart` | Unit & Integer Piastres | 10 | ✅ Pass |
| 6 | `test/unit/order_journey_integration_test.dart` | Integration Flow | 1 | ✅ Pass |
| 7 | `test/unit/preferences_persistence_test.dart` | Unit & SharedPreferences | 7 | ✅ Pass |
| 8 | `test/unit/stock_and_purchasing_test.dart` | Unit & Atomic Receiving | 3 | ✅ Pass |
| 9 | `test/widget/factory_dashboard_screen_test.dart` | Widget & Text Scaling (1.3x&ndash;2.0x) | 12 | ✅ Pass |
| 10 | `test/widget/furniflow_navigation_test.dart` | Widget & Role Shell | 6 | ✅ Pass |
| 11 | `test/widget_test.dart` | Widget & App Mount | 1 | ✅ Pass |
| | **TOTAL** | | **83** | **100% PASS** |

### 2.3 Release APK Build (`flutter build apk --release`)
* **Command Executed:** `flutter build apk --release`
* **Outcome:** **FAILED (Compilation Exception in Plugin Dependency)**
* **Exact Failure Cause:**  
  Gradle execution failed at task `:shared_preferences_android:compileReleaseKotlin`.  
  `java.lang.IllegalArgumentException: this and base files have different roots: %LOCALAPPDATA%\Pub\Cache\hosted\pub.dev\shared_preferences_android-2.5.4\android\src\main\kotlin\io\flutter\plugins\sharedpreferences\LegacySharedPreferencesPlugin.kt and A:\furniflow_ai\android.`
* **Root Cause Diagnosis:** A known Kotlin 2.0.0 daemon incremental cache bug on Windows when pub cache (`C:\...`) and project workspace (`A:\...`) reside on separate drive letters.
* **APK Size:** **Unverified** (Compilation failed before APK packaging completed).

---

## 3. Architecture

### 3.1 Architectural Stack
* **State Management:** `Provider` (`ChangeNotifierProvider`, `MultiProvider`, `context.watch`, `context.read`).
* **Navigation:** Native Flutter `Navigator` (`MaterialPageRoute`, `push`, `pop`, modal bottom sheets).
* **Database:** Offline-first SQLite via `sqflite` (Android/iOS) and `sqflite_common_ffi` (Desktop / Testing).
* **Localization:** `AppLocalizations` with custom locale provider (`LocaleProvider`), synchronized with system directionality.
* **Theming:** Material 3 `ThemeData` with Cairo OFL font, `AppTheme`, and `FurniFlowSemanticColors` theme extension.

### 3.2 Directory Structure Tree (`lib/`)

```
lib/ (1 file: main.dart)
├── core/
│   ├── constants/ (2 files: app_colors.dart, app_dimensions.dart)
│   ├── database/ (2 files: app_database.dart, database_tables.dart)
│   ├── localization/ (2 files: app_localizations.dart, locale_provider.dart)
│   ├── theme/ (4 files: app_theme.dart, app_typography.dart, furniflow_semantic_colors.dart, theme_provider.dart)
│   └── utils/ (4 files: formatters.dart, form_validators.dart, id_generator.dart, number_normalizer.dart)
├── data/
│   ├── repositories/ (1 file: furniflow_repository_impl.dart)
│   └── services/ (2 files: local_rule_intent_ai_service.dart, receipt_pdf_service.dart)
├── domain/
│   ├── entities/ (22 domain models: customer.dart, product.dart, sales_order.dart, manufacturing_order.dart, ...)
│   ├── repositories/ (1 file: furniflow_repository.dart)
│   └── services/ (2 files: ai_business_service.dart, bom_scaling_calculator.dart)
└── presentation/
    ├── navigation/ (4 files: furniflow_navigation_bar.dart, furniflow_navigation_shell.dart, ...)
    ├── providers/ (14 ChangeNotifier providers: factory_dashboard_provider.dart, sales_orders_provider.dart, ...)
    ├── screens/ (17 screen files across 13 feature subdirectories)
    └── widgets/ (9 reusable components: sanaa_card.dart, sanaa_text_field.dart, status_chip.dart, ...)
```

### 3.3 Data Flow & Layer Boundary Verification
* **Architectural Flow:** `UI Widget` &rarr; `ChangeNotifier Provider` &rarr; `FurniFlowRepository` (Interface) &rarr; `FurniFlowRepositoryImpl` &rarr; `AppDatabase` (SQLite).
* **Layer Violations Audit:**
  * Direct Database queries from presentation layer: **0 occurrences** (Clean).
  * Direct Repository instantiations inside widgets: **0 occurrences** (Clean).
  * Direct Repository calls from UI widgets: **1 occurrence detected**:
    * `lib/presentation/screens/settings/settings_screen.dart:177`: `await dashboard.repository.resetDemoData();` calls repository directly through the dashboard provider reference instead of calling a dedicated `dashboard.resetDemoData()` provider action.

### 3.4 Shared Reusable Widgets

| Shared Widget File | Class Name | Purpose | Usage Count Across Screens |
|---|---|---|:---:|
| `sanaa_card.dart` | `SanaaCard` | Standardized elevated container with title, subtitle, and border | **11 screens** |
| `furniflow_app_bar.dart` | `FurniflowAppBar` | Transparent branded top app bar with actions | **11 screens** |
| `loading_skeleton.dart` | `LoadingSkeleton` | Shimmer animated placeholder for cards and lists | **10 screens** |
| `empty_state_widget.dart` | `EmptyStateWidget` | Empty state layout with icon, text, and action button | **10 screens** |
| `error_state_widget.dart` | `ErrorStateWidget` | Error screen with retry trigger | **10 screens** |
| `status_chip.dart` | `StatusChip` | Color-coded status badge with auto-formatting | **8 screens** |
| `furniflow_drawer.dart` | `FurniflowDrawer` | Side navigation drawer with identity and quick links | **5 screens** |
| `status_badge.dart` | `StatusBadge` | Compact status indicator pill | **2 screens** |
| `sanaa_text_field.dart` | `SanaaTextField` | Text field with border, validation, and digit normalizer | **1 screen** |

---

## 4. Database & Persistence

### 4.1 Schema Version & Migrations History
* **Current Schema Version:** `3` (`lib/core/database/app_database.dart:57`)
* **Foreign Key Constraints:** Explicitly enforced via `PRAGMA foreign_keys = ON` (`app_database.dart:59`).
* **Migrations Log:**
  * **Version 1 &rarr; Version 2 (`upgradeToVersion2`):** Migrated all monetary columns (`base_price`, `total_amount`, `estimated_cost`, `cost_per_unit`, `amount`) from `REAL` floating-point numbers to `INTEGER` piastres using SQLite `CAST(ROUND(col * 100) AS INTEGER)`.
  * **Version 2 &rarr; Version 3 (`upgradeToVersion3`):** Added 10 new tables for Step 4 order journey: `order_item_specs`, `order_boms`, `order_bom_items`, `stock_reservations`, `pulse_alerts`, `suppliers`, `purchase_requests`, `purchase_request_items`, `approvals`, `audit_log`.

### 4.2 SQLite Tables Inventory (23 Tables Total)

| Table Name | Purpose | Key Columns | Foreign Keys | Initial Seed Rows |
|---|---|---|---|:---:|
| `customers` | Client & showroom directory | `id`, `name`, `phone`, `city`, `customer_type` | None | **8** |
| `products` | Standard catalog furniture models | `id`, `sku`, `name_ar`, `name_en`, `base_price` | None | **5** |
| `boms` | Standard bill of materials headers | `id`, `product_id`, `version`, `total_estimated_cost` | `product_id` &rarr; `products(id)` | **5** |
| `bom_items` | Standard BOM line items | `id`, `bom_id`, `material_id`, `quantity`, `unit_cost` | `bom_id`, `material_id` | **26** |
| `raw_materials` | Timber, panels, hardware stock | `id`, `code`, `name_ar`, `current_stock`, `min_threshold` | None | **8** |
| `sales_orders` | Customer commercial contracts | `id`, `order_number`, `customer_id`, `total_amount`, `status` | `customer_id` &rarr; `customers(id)` | **18** |
| `order_items` | Products attached to order | `id`, `order_id`, `product_id`, `quantity`, `unit_price` | `order_id`, `product_id` | **18** |
| `manufacturing_orders` | Workshop production orders | `id`, `mo_number`, `sales_order_id`, `estimated_cost` | `sales_order_id`, `product_id`, `bom_id` | **14** |
| `work_orders` | Work center routing steps | `id`, `mo_id`, `step_number`, `work_center`, `status` | `mo_id` &rarr; `manufacturing_orders(id)` | **84** |
| `stock_moves` | Inbound, issues, and scrap ledger | `id`, `material_id`, `mo_id`, `quantity`, `cost_per_unit` | `material_id`, `mo_id` | **39** |
| `quality_checks` | Stage and final inspections | `id`, `mo_id`, `work_order_id`, `result`, `defect_code` | `mo_id`, `work_order_id` | **5** |
| `cost_ledgers` | Production cost journal entries | `id`, `mo_id`, `cost_category`, `amount`, `timestamp` | `mo_id` &rarr; `manufacturing_orders(id)` | **10** |
| `chat_messages` | Local AI chat history | `id`, `text`, `sender`, `timestamp`, `metadata_json` | None | **0** |
| `order_item_specs` | Custom furniture dimensions & finishes | `id`, `order_item_id`, `length_cm`, `wood_type`, `finish_color` | `order_item_id` | **1** |
| `order_boms` | Scaled, versioned order BOMs | `id`, `order_id`, `version`, `is_approved`, `total_cost` | `order_id` &rarr; `sales_orders(id)` | **1** |
| `order_bom_items` | Order BOM line items with scaling math | `id`, `order_bom_id`, `scaling_type`, `final_quantity` | `order_bom_id`, `material_id` | **3** |
| `stock_reservations` | Order-specific stock allocations | `id`, `order_id`, `material_id`, `quantity_reserved` | `order_id`, `material_id` | **0** |
| `pulse_alerts` | Automated delay and shortage alerts | `id`, `order_id`, `material_id`, `severity`, `status` | `order_id`, `material_id` | **0** |
| `suppliers` | Damietta timber & hardware vendors | `id`, `name`, `name_ar`, `phone`, `materials_supplied` | None | **4** |
| `purchase_requests` | Timber and hardware requisitions | `id`, `pr_number`, `supplier_id`, `status`, `total_amount` | `supplier_id`, `order_id` | **0** |
| `purchase_request_items` | Requisition line items | `id`, `pr_id`, `material_id`, `quantity_requested` | `pr_id`, `material_id` | **0** |
| `approvals` | Role-gated PO & BOM sign-offs | `id`, `entity_type`, `entity_id`, `decision`, `user_role` | None | **0** |
| `audit_log` | Immutable factory audit ledger | `id`, `entity_type`, `action`, `performed_by`, `user_role` | None | **0** |

### 4.3 Storage Formats & Core Rules
* **Monetary Values:** Stored strictly as `INTEGER` piastres (`1 EGP = 100 piastres`). Domain layer uses the immutable `Money` value type with explicit rounding logic (`lib/domain/entities/money.dart`).
* **Timestamps:** ISO-8601 strings (`DateTime.toIso8601String()`).
* **Transactions:** Atomic transactions are enforced for:
  * Seed data insertion (`app_database.dart:29`).
  * Demo data wipe and re-seed (`app_database.dart:27`).
  * Order creation pipeline (Order &rarr; OrderItems &rarr; MO &rarr; 6 WorkOrders).
  * Goods receiving transaction (Inbound StockMove + Average Cost Update + PO status update + Pulse alert resolution) (`furniflow_repository_impl.dart:1385`).
* **Audit Trail:** Implemented via `DatabaseTables.tableAuditLog`, logging BOM approvals, purchase approvals, receiving transactions, and order status transitions.

### 4.4 Seed Data Summary & Demo Reset
* **Customers:** 8 realistic workshops/galleries across Damietta (شطا, دمياط الجديدة), Mansoura (المشاية, توريل), Cairo (التجمع الخامس), Gamasa, and Tanta.
* **Products:** 5 Damietta models (Master Bedroom Classic, Modern Dining Room, Damietta Salon, Living Room Corner, American Kitchen).
* **Orders:** 18 sales orders:
  * 1 Draft (`so-01`)
  * 2 Confirmed (`so-02`, `so-03`)
  * 6 In Production (`so-04`, `so-05`, `so-06`, `so-07`, `so-08`, `so-09` &mdash; `so-09` Salon Queen is overdue by ~3 days)
  * 4 Ready for Delivery (`so-10`, `so-11`, `so-12`, `so-13`)
  * 4 Delivered (`so-14`, `so-15`, `so-16`, `so-17`)
  * 1 Cancelled (`so-18`)
* **Relative Dates:** All seed timestamps are generated relative to `DateTime.now()` (`daysAgo()`, `daysFromNow()`), guaranteeing a consistent demo experience on any future date.
* **Reset Demo Data Action:** Located in `SettingsScreen` (with an Arabic/English confirmation dialog); invokes `resetAndSeedDemoData()`.

---

## 5. Modules Status

| # | Module Name | Implementation Status | Screens (`lib/presentation/screens/`) | Tables Used | What Works | What Is Missing | States (L/E/E) | AR / EN | Light / Dark |
|:---:|---|:---:|---|---|---|---|:---:|:---:|:---:|
| 1 | **Login & Roles** | 🟡 Partial | Drawer / Settings switcher (`furniflow_drawer.dart`, `settings_screen.dart`) | None (In-Memory / SharedPreferences) | Instant role switching between 4 demo roles (`Owner`, `Supervisor`, `Artisan`, `Sales`); filters More hub modules dynamically | Real password auth; multi-tenant database login | N/A | ✅ | ✅ |
| 2 | **Factory Dashboard** | ✅ Working | `dashboard/factory_dashboard_screen.dart` | `sales_orders`, `manufacturing_orders`, `raw_materials`, `pulse_alerts` | 100% computed metrics from SQLite at runtime; active order counts; delayed alert; shortage pulse banner; material savings | Advanced multi-factory aggregation | ✅ | ✅ | ✅ |
| 3 | **Customers & Orders** | ✅ Working | `orders/orders_list_screen.dart`, `order_detail_screen.dart`, `create_order_screen.dart`, `more/more_screen.dart` | `customers`, `sales_orders`, `order_items`, `order_item_specs` | Full order search & status filtering; order item details; customer contact cards; order creation with digit normalization | PDF invoice generation; order deletion | ✅ | ✅ | ✅ |
| 4 | **Furniture Configurator** | ✅ Working | `configurator/furniture_configurator_screen.dart` | `order_item_specs`, `products` | Custom dimension validation (5&ndash;600 cm); wood species picker; lacquer finishes; fabric selector; hardware toggles | 3D WebGL mesh rendering (documented as 2D spec sheet) | ✅ | ✅ | ✅ |
| 5 | **Cost Simulator & BOM** | ✅ Working | `costing/bom_simulator_screen.dart`, `cost_analysis_screen.dart` | `boms`, `bom_items`, `order_boms`, `order_bom_items`, `cost_ledgers` | Live interactive sliders for scrap %, labor rate, margin %; BOM scaling engine; versioning (`v1, v2`); approval lock; variance calculation | 2D nesting optimization for sheet panels | ✅ | ✅ | ✅ |
| 6 | **Inventory & Purchasing** | ✅ Working | `inventory/inventory_screen.dart`, `purchasing/purchasing_screen.dart` | `raw_materials`, `stock_moves`, `suppliers`, `purchase_requests`, `purchase_request_items` | Stock balances; low-stock alerts; stock move audit; 1-tap PO creation from shortage; atomic receiving transaction with average cost updates | Multi-currency supplier quotes (EGP only) | ✅ | ✅ | ✅ |
| 7 | **Production Tracking** | ✅ Working | `manufacturing/manufacturing_orders_screen.dart` | `manufacturing_orders`, `work_orders`, `sales_orders` | 14 MOs tracked across 6 routing stages; artisan assignment; planned vs actual hours; stage progress bars | Real-time WebSocket shop-floor sync | ✅ | ✅ | ✅ |
| 8 | **QR & Barcode** | 🧪 Mock / Coming Soon | `more/more_screen.dart` (`_showQrScannerModal`) | None | Honest empty state explaining physical QR artisan shop-floor tracking | Hardware camera integration (`mobile_scanner`) | ✅ | ✅ | ✅ |
| 9 | **Quality Control** | ✅ Working | `quality/quality_checks_screen.dart` | `quality_checks`, `manufacturing_orders`, `work_orders` | Inspection logs with pass/rework/reject statuses; defect codes (`DEF-VNR-02`); inspector notes; links to work orders | Photo attachment for defect capture | ✅ | ✅ | ✅ |
| 10 | **Tasks & Approvals** | ✅ Working | `approvals/tasks_approvals_screen.dart` | `approvals`, `purchase_requests`, `order_boms` | Role-gated approval actions (Owner/Manager only); decision audit history; one-tap approve/reject for purchase requests | Digital cryptographic signatures | ✅ | ✅ | ✅ |
| 11 | **Reports & Notifications** | 🟡 Partial | `more/more_screen.dart` (Notifications & Reports modal) | `pulse_alerts`, `raw_materials`, `sales_orders` | Real notifications wired to SQLite for delayed orders and low-stock materials; honest coming-soon for executive PDF export | PDF/Excel reporting export engine | ✅ | ✅ | ✅ |
| 12 | **Factory Pulse AI & Assistant** | ✅ Working | `ai_assistant/ai_chat_assistant_screen.dart`, `ai_insights_screen.dart` | `chat_messages`, `pulse_alerts`, `sales_orders`, `raw_materials`, `manufacturing_orders` | Offline rule-based NLP service answering operational queries in AR/EN; role-gated financial queries; shortage pulse banner | Cloud LLM streaming fallback | ✅ | ✅ | ✅ |

### 5.1 Official Form Extras Verification

| Official Feature Requirement | Implementation Status | Evidence in Codebase |
|---|:---:|---|
| **Quotations** | 🔴 Missing | No dedicated quotation entity or table (`sales_orders` status `draft` used as proxy). |
| **Invoicing & Payments** | 🟡 Partial | `advance_payment` and `remaining_balance` tracked in `sales_orders` via `Money`; no standalone PDF invoice generator. |
| **Formula-Driven BOM** | ✅ Present | [`BomScalingCalculator`](../lib/domain/services/bom_scaling_calculator.dart) scales wood by surface area ratio $R_{\text{surface}}$, fabric by $R_{\text{fabric}}$, hardware fixed 1:1. |
| **Cutting Lists** | 🔴 Missing | No automated panel optimization or cut list generator. |
| **2D Nesting** | 🔴 Missing | No geometric packing algorithm for MDF/plywood sheets. |
| **Delivery Costs** | 🔴 Missing | No freight/logistics cost breakdown in sales order or BOM calculation. |
| **Estimated vs Actual Cost** | ✅ Present | `estimated_cost`, `actual_cost`, and `cost_variance` computed and rendered in `cost_analysis_screen.dart` and `manufacturing_orders_screen.dart`. |

---

## 6. Screens & Navigation

### 6.1 Bottom Navigation Tabs

| Index | Tab Name | Localized Label (AR / EN) | Screen Widget | Primary Icon |
|:---:|---|---|---|---|
| `0` | **Home** | الرئيسية / Home | `FactoryDashboardScreen` | `Icons.dashboard_rounded` |
| `1` | **Orders** | الطلبات / Orders | `OrdersListScreen` | `Icons.receipt_long_rounded` |
| `2` | **Production** | الإنتاج / Production | `ManufacturingOrdersScreen` | `Icons.precision_manufacturing_rounded` |
| `3` | **Inventory** | المخزن / Inventory | `InventoryScreen` | `Icons.inventory_2_rounded` |
| `4` | **More** | المزيد / More | `MoreScreen` | `Icons.grid_view_rounded` |

### 6.2 More Hub Modules & Role Visibility

| Module Group | Module Title | Route / Screen | Allowed Roles | Functional Status |
|---|---|---|:---:|:---:|
| **Operations** | Quality Control & Inspection | `QualityChecksScreen` | All Roles | ✅ Working |
| **Operations** | Barcode & QR Floor Scanner | Modal (`_showQrScannerModal`) | All Roles | 🧪 Honest Coming Soon |
| **Operations** | Tasks & Work Center Approvals | `TasksApprovalsScreen` | Owner, Supervisor | ✅ Working |
| **Operations** | Furniture Configurator & Specs | `FurnitureConfiguratorScreen` | All Roles | ✅ Working |
| **Commercial & Finance** | Customers & Showrooms (CRM) | Modal (`_showCustomersModal`) | Owner, Sales | ✅ Wired to DB |
| **Commercial & Finance** | Purchasing & Timber Procurement | `PurchasingScreen` | Owner, Supervisor | ✅ Working |
| **Commercial & Finance** | Cost Analysis & Profit Ledger | `CostAnalysisScreen` | Owner | ✅ Working |
| **Commercial & Finance** | Executive Factory Reports | Modal (`_showExecutiveReportsModal`) | Owner, Supervisor | 🧪 Honest Coming Soon |
| **Factory Pulse AI** | Smart AI Business Insights | `AiInsightsScreen` | All Roles | ✅ Working |
| **Factory Pulse AI** | Floor Alerts & Notifications | Modal (`_showNotificationsModal`) | All Roles | ✅ Wired to DB |
| **System** | Factory Audit Log | `AuditLogScreen` | Owner, Supervisor | ✅ Working |
| **System** | Application Settings | `SettingsScreen` | All Roles | ✅ Working |

* **Dead Buttons / Broken Links:** **0** (All entries either navigate to working screens, open database-backed bottom sheets, or show honest coming-soon dialogs).

---

## 7. Localization, Typography & UX Quality

### 7.1 Localization Strings
* **Implementation:** `lib/core/localization/app_localizations.dart`
* **Total Localized String Keys:** **80 keys in English, 80 keys in Arabic** (100% key parity).
* **Hardcoded UI Strings:** Minor domain strings (e.g. artisan titles "الأسطى حسني الدسوقي", raw material descriptions in seeds, and prompt template strings in AI assistant) reside in seed data rather than localization maps.

### 7.2 RTL & Typography
* **RTL Layout:** Fully handled by Flutter framework via `AppLocalizations.delegate` and `Directionality`.
* **Primary Typography:** **Cairo** font family bundled as an OFL asset in `assets/fonts/Cairo.ttf` (weights 400, 600, 700 declared in `pubspec.yaml:70-78`).
* **License:** `assets/fonts/OFL.txt` bundled in repository.
* **Text Scaling Verification:** Tested at `1.3x`, `1.5x`, and `2.0x` scale factors on a 360&times;780 phone viewport in `factory_dashboard_screen_test.dart` &mdash; **0 layout overflow errors**.

### 7.3 Digit Normalization & Form Validation
* **Utility:** [`NumberNormalizer`](../lib/core/utils/number_normalizer.dart) normalizes Arabic-Indic (`٠-٩`) and Eastern Arabic-Indic (`۰-۹`) digits, Arabic decimal separator (`٫`), and thousand commas.
* **Form Validators:** [`FormValidators`](../lib/core/utils/form_validators.dart) enforces positive numbers, dimensions between 5 and 600 cm, Egyptian phone formats, and advance payments $\le$ total order price. Applied in `CreateOrderScreen`, `FurnitureConfiguratorScreen`, and `SanaaTextField`.

### 7.4 Preferences Persistence
* **Theme Mode & Locale:** Persisted to local device storage using `SharedPreferences` keys `'theme_mode'` and `'locale_code'`. Restored on app startup (`lib/main.dart:48-49`).

---

## 8. Colors & Theming (Light & Dark Mode)

Source files: [`lib/core/theme/app_theme.dart`](../lib/core/theme/app_theme.dart), [`lib/core/constants/app_colors.dart`](../lib/core/constants/app_colors.dart), [`lib/core/theme/furniflow_semantic_colors.dart`](../lib/core/theme/furniflow_semantic_colors.dart).

### 8.1 Approved Palette Tokens

| Token Name | Hex Code | Visual Swatch Description | Role in Light Mode | Role in Dark Mode | Matches Palette? |
|---|:---:|---|---|---|:---:|
| `walnut900` | `#4A3A34` | Deep Walnut Dark Brown | Primary Text (`onSurface`), Active Nav | Scaffold Background, Primary Button Text | ✅ |
| `walnut700` | `#77574A` | Medium Warm Brown | Primary Button Background (`primary`), Secondary Text | Active Container Fills, Card Borders | ✅ |
| `walnut500` | `#A8836C` | Warm Tan Brown | Text Field Outlines, Secondary Borders | Outlines, Navigation Borders | ✅ |
| `walnut300` | `#D0AE92` | Light Caramel Tan | Secondary Container Fill, Nav Border | Dark Mode Accent Color, Inactive Nav | ✅ |
| `walnut200` | `#EBD7BE` | Soft Biscuit Beige | Card Borders (`lightBorder`), Active Indicator | Primary Button Background (`primary`) | ✅ |
| `walnut50` | `#F9F2E4` | Pale Ivory Parchment | Scaffold Background (`lightBackground`) | Primary Text (`onSurface`), Active Nav | ✅ |
| `walnutSurfaceDark` | `#604940` | Calibrated Dark Walnut Card | *Unused in Light Mode* (Cards use `#FFF`) | Card & Modal Surface (`surface`) | ✅ |

### 8.2 Light Mode Theming Specification

| Role / Component | Actual Hex Value | Source File:Line | Meets Approved Palette? |
|---|:---:|---|:---:|
| **Scaffold Background** | `#F9F2E4` | `app_theme.dart:82` (`walnut50`) | ✅ |
| **Surface / Cards** | `#FFFFFF` | `app_theme.dart:26` (`lightSurface`) | ✅ (Standard light card) |
| **Card Border** | `#EBD7BE` | `app_theme.dart:35` (`walnut200`) | ✅ |
| **Primary (Brand / Buttons)** | `#77574A` | `app_theme.dart:10` (`walnut700`) | ✅ |
| **onPrimary (Button Text)** | `#FFFFFF` | `app_theme.dart:11` | ✅ |
| **Secondary** | `#4A3A34` | `app_theme.dart:14` (`walnut900`) | ✅ |
| **Tertiary** | `#A8836C` | `app_theme.dart:18` (`walnut500`) | ✅ |
| **Error** | `#B3261E` | `app_theme.dart:22` (`statusRework`) | ✅ (Semantic) |
| **Outline** | `#A8836C` | `app_theme.dart:34` (`walnut500`) | ✅ |
| **Primary Text (`onSurface`)** | `#4A3A34` | `app_theme.dart:27` (`walnut900`) | ✅ |
| **Secondary Text (`onSurfaceVariant`)** | `#77574A` | `app_theme.dart:28` (`walnut700`) | ✅ |
| **AppBar Background** | `Colors.transparent` | `app_theme.dart:177` | ✅ |
| **Bottom Navigation Bar Surface** | `#FFFFFF` | `furniflow_navigation_bar.dart:27` | ✅ |
| **Bottom Nav Active Indicator** | `#EBD7BE` | `furniflow_navigation_item.dart:32` | ✅ |
| **Bottom Nav Active Icon / Label** | `#4A3A34` | `furniflow_navigation_item.dart:26` | ✅ |
| **Bottom Nav Inactive Icon / Label** | `#77574A` | `furniflow_navigation_item.dart:29` | ✅ |
| **Input Fields (`InputDecoration`)** | Fill: `#FFFFFF`, Border: `#EBD7BE`, Focus: `#77574A` | `app_theme.dart:156-175` | ✅ |
| **Dividers** | `#EBD7BE` | `app_theme.dart:188` (`outlineVariant`) | ✅ |

### 8.3 Dark Mode Theming Specification

| Role / Component | Actual Hex Value | Source File:Line | Meets Approved Palette? |
|---|:---:|---|:---:|
| **Scaffold Background** | `#4A3A34` | `app_theme.dart:88` (`walnut900`) | ✅ |
| **Surface / Cards** | `#604940` | `app_theme.dart:62` (`walnutSurfaceDark`) | ✅ |
| **Card Border** | `#77574A` | `app_theme.dart:71` (`walnut700`) | ✅ |
| **Primary (Brand / Buttons)** | `#EBD7BE` | `app_theme.dart:46` (`walnut200`) | ✅ |
| **onPrimary (Button Text)** | `#4A3A34` | `app_theme.dart:47` (`walnut900`) | ✅ |
| **Secondary (Accent)** | `#D0AE92` | `app_theme.dart:50` (`walnut300`) | ✅ |
| **Tertiary** | `#A8836C` | `app_theme.dart:54` (`walnut500`) | ✅ |
| **Error** | `#F2B8B5` | `app_theme.dart:58` | ✅ (Semantic) |
| **Outline** | `#A8836C` | `app_theme.dart:70` (`walnut500`) | ✅ |
| **Primary Text (`onSurface`)** | `#F9F2E4` | `app_theme.dart:63` (`walnut50`) | ✅ |
| **Secondary Text (`onSurfaceVariant`)** | `#DEC4AA` | `app_theme.dart:64` | ✅ (Calibrated sand) |
| **AppBar Background** | `Colors.transparent` | `app_theme.dart:177` | ✅ |
| **Bottom Navigation Bar Surface** | `#604940` | `furniflow_navigation_bar.dart:26` | ✅ |
| **Bottom Nav Active Indicator** | `#77574A` | `furniflow_navigation_item.dart:31` | ✅ |
| **Bottom Nav Active Icon / Label** | `#F9F2E4` | `furniflow_navigation_item.dart:25` | ✅ |
| **Bottom Nav Inactive Icon / Label** | `#D0AE92` | `furniflow_navigation_item.dart:28` | ✅ |
| **Input Fields (`InputDecoration`)** | Fill: `#604940`, Border: `#77574A`, Focus: `#EBD7BE` | `app_theme.dart:156-175` | ✅ |
| **Dividers** | `#77574A` | `app_theme.dart:188` (`outlineVariant`) | ✅ |

### 8.4 Semantic & Status Colors (Side-by-Side)

| Semantic State | Light Foreground | Light Container Fill | Dark Foreground | Dark Container Fill | Light Contrast | Dark Contrast |
|---|:---:|:---:|:---:|:---:|:---:|:---:|
| **Success / Completed** | `#2E6B45` | `#E3F1E6` | `#9ED9B0` | `#2F4A37` | **6.35:1** (Pass) | **5.15:1** (Pass) |
| **Warning / Delay / Pending** | `#8A5300` | `#FBEBCF` | `#F4C77A` | `#5A4220` | **6.33:1** (Pass) | **5.27:1** (Pass) |
| **Danger / Rework / Defect** | `#B3261E` | `#F9DEDC` | `#F2B8B5` | `#6E2A26` | **6.54:1** (Pass) | **4.87:1** (Pass) |
| **Info / In Progress** | `#2F5A7A` | `#E1ECF4` | `#A9CBE6` | `#33475A` | **7.33:1** (Pass) | **4.90:1** (Pass) |
| **Delivered** | `#5E4A85` | `#ECE6F4` | `#CDBDEB` | `#4A3F5C` | **6.82:1** (Pass) | **4.81:1** (Pass) |
| **Cancelled / Neutral** | `#6B625C` | `#EDE8E3` | `#D9CFC6` | `#55473F` | **5.95:1** (Pass) | **4.75:1** (Pass) |

### 8.5 Contrast Verification & Compliance

| Evaluated Pair | Foreground | Background | Contrast Ratio | WCAG AA Verdict |
|---|:---:|:---:|:---:|:---:|
| **Light: Primary Text on White Card** | `#4A3A34` | `#FFFFFF` | **10.79:1** | **PASS** |
| **Light: Primary Text on Background** | `#4A3A34` | `#F9F2E4` | **9.69:1** | **PASS** |
| **Light: Secondary Text on Card** | `#77574A` | `#FFFFFF` | **6.47:1** | **PASS** |
| **Light: Primary Button Text on Fill** | `#FFFFFF` | `#77574A` | **6.47:1** | **PASS** |
| **Light: Hardcoded `Colors.grey` on Card** | `#9E9E9E` | `#FFFFFF` | **2.68:1** | ❌ **FAIL** |
| **Dark: Primary Text on Dark Card** | `#F9F2E4` | `#604940` | **7.47:1** | **PASS** |
| **Dark: Primary Text on Background** | `#F9F2E4` | `#4A3A34` | **9.69:1** | **PASS** |
| **Dark: Secondary Text on Dark Card** | `#DEC4AA` | `#604940` | **4.98:1** | **PASS** |
| **Dark: Primary Button Text on Fill** | `#4A3A34` | `#EBD7BE` | **7.71:1** | **PASS** |
| **Dark: StatusChip `statusInProgress` on Card** | `#2F5A7A` | `#604940` | **1.13:1** | ❌ **CRITICAL FAIL** |
| **Dark: StatusChip `statusCompleted` on Card** | `#2E6B45` | `#604940` | **1.31:1** | ❌ **CRITICAL FAIL** |
| **Dark: StatusChip `statusRework` on Card** | `#B3261E` | `#604940` | **1.27:1** | ❌ **CRITICAL FAIL** |

### 8.6 Hardcoded Colors Outside Theme (Files Summary)
* **Total Hardcoded Entries Outside Theme:** **752 citations** across **27 files**.
* **Top 10 Files with Hardcoded Colors:**
  1. `lib/presentation/screens/more/more_screen.dart` &mdash; 137 citations
  2. `lib/presentation/screens/ai_assistant/ai_chat_assistant_screen.dart` &mdash; 83 citations
  3. `lib/presentation/screens/orders/order_detail_screen.dart` &mdash; 62 citations
  4. `lib/presentation/screens/ai_assistant/ai_insights_screen.dart` &mdash; 56 citations
  5. `lib/presentation/screens/costing/cost_analysis_screen.dart` &mdash; 33 citations
  6. `lib/presentation/screens/manufacturing/manufacturing_orders_screen.dart` &mdash; 33 citations
  7. `lib/presentation/screens/costing/bom_simulator_screen.dart` &mdash; 31 citations
  8. `lib/presentation/screens/orders/orders_list_screen.dart` &mdash; 31 citations
  9. `lib/presentation/screens/configurator/furniture_configurator_screen.dart` &mdash; 28 citations
  10. `lib/presentation/screens/orders/create_order_screen.dart` &mdash; 23 citations

---

## 9. Branding

### 9.1 Occurrences of "FurniFlow"
* **Total Occurrences Outside Docs:** **316** references across Dart, Gradle, XML, and YAML files.
* **Key Branding Files:**
  * `android/app/build.gradle.kts`: `namespace = "com.furniflow.furniflow_ai"`, `applicationId = "com.furniflow.furniflow_ai"`
  * `android/app/src/main/AndroidManifest.xml`: `android:label="furniflow_ai"`
  * `pubspec.yaml`: `name: furniflow_ai`
  * `lib/main.dart`: `FurniFlowApp`
  * `lib/core/database/app_database.dart`: Database filename `'furniflow_factory.db'`
  * `lib/core/theme/furniflow_semantic_colors.dart`: Class `FurniFlowSemanticColors`
  * `lib/presentation/navigation/`: Navigation classes `FurniFlowNavigationBar`, `FurniFlowNavigationShell`
  * Test suites: 110 occurrences across widget and unit test assertions.

### 9.2 Launcher Icons & Splash
* **Launcher Icons:** Located at `android/app/src/main/res/mipmap-*/ic_launcher.png`.
* **State:** Default Flutter boilerplate icon (file sizes between 442 bytes and 1,443 bytes). Custom SANAA artisan icon is not yet generated.

---

## 10. Demo Scenario Trace

| Step # | Demo Workflow Action | Execution Status | Screen Used | Evidence / Implementation Notes |
|:---:|---|:---:|---|---|
| 1 | Register / select customer | ✅ Working | `more_screen.dart` (CRM Modal) | Reads 8 clients from SQLite; customer badges, city, address, phone. |
| 2 | Create custom sales order | ✅ Working | `create_order_screen.dart` | FormValidators, NumberNormalizer, positive validation, advance payment $\le$ total. |
| 3 | Configure custom specifications | ✅ Working | `furniture_configurator_screen.dart` | Inputs length, width, height (5&ndash;600 cm), wood, lacquer, fabric, accessories &rarr; saves to `order_item_specs`. |
| 4 | Simulate & approve custom BOM | ✅ Working | `bom_simulator_screen.dart` | `BomScalingCalculator` scales base BOM; live margin & waste sliders; saves v1 &rarr; approves and locks BOM. |
| 5 | Check available stock | ✅ Working | `order_detail_screen.dart` | Compares required BOM with `On-Hand Stock - Active Reservations`. |
| 6 | Detect material shortage | ✅ Working | `order_detail_screen.dart` | Flags deficit items in yellow/red material status card. |
| 7 | Factory Pulse shortage alert | ✅ Working | `factory_dashboard_screen.dart` | Automatically evaluates shortages; renders pulsating shortage banner on dashboard. |
| 8 | Create 1-tap purchase request | ✅ Working | `purchasing_screen.dart` | Prefills deficit + 10% safety buffer; prevents duplicate open requisitions for same order/material. |
| 9 | Manager PO approval | ✅ Working | `tasks_approvals_screen.dart` | Role-gated (Owner/Supervisor only); records timestamped decision in `approvals` table. |
| 10 | Receive goods & update stock | ✅ Working | `purchasing_screen.dart` | In 1 SQLite transaction: creates inbound StockMove, updates average cost, marks PO `received`, auto-resolves Pulse alert. |
| 11 | Manufacturing order dispatch | ✅ Working | `manufacturing_orders_screen.dart` | Creates MO with estimated budget locked to approved BOM; generates 6 work orders. |
| 12 | Shop-floor stage tracking (QR) | 🟡 Partial | `manufacturing_orders_screen.dart` | Manual stage status buttons work; hardware QR camera scanning shows honest coming-soon dialog. |
| 13 | Production delay detection | ✅ Working | Dashboard & Orders List | Dynamically derived lateness: `isDelayed = now > promisedDate && status != delivered/cancelled`. |
| 14 | Quality inspection & rework | ✅ Working | `quality_checks_screen.dart` | Logs inspections, registers defect `DEF-VNR-02`, flags step `reworkRequired`, re-inspects. |
| 15 | Packaging & final delivery | ✅ Working | `order_detail_screen.dart` | Final work orders completed; status transitions to `readyForDelivery` &rarr; `delivered`. |
| 16 | Actual cost vs estimate variance | ✅ Working | `cost_analysis_screen.dart` | Real-time variance calculation (`actualCost - estimatedCost`) and cost category breakdown. |
| 17 | Dashboard & KPIs updated | ✅ Working | `factory_dashboard_screen.dart` | All metrics dynamically aggregated at runtime from SQLite; zero constants or hardcoded numbers. |

---

## 11. Issues, Risks & Remaining Work

### 11.1 Ranked Issues & Technical Risks

| Severity | Issue Description | File Path | Risk Impact |
|:---:|---|---|---|
| **CRITICAL** | `StatusChip` dark-mode illegibility (1.13:1 to 1.31:1 contrast) | `lib/presentation/widgets/status_chip.dart:29-104` | Status badges are visually unreadable in dark mode on devices. |
| **CRITICAL** | Release APK Gradle build failure on Windows across separate drive letters | `shared_preferences_android` Gradle plugin | Prevents compiling standalone release `.apk` directly from Windows CLI. |
| **HIGH** | 32 hardcoded occurrences of `Colors.grey` failing WCAG AA (2.68:1 contrast) | `sanaa_card.dart:86`, `purchasing_screen.dart:184`, `tasks_approvals_screen.dart:179` | Accessibility failure for secondary and body text. |
| **HIGH** | 632 direct `AppColors` references bypassing Material 3 `Theme.of(context)` | 16 screens in `lib/presentation/screens/` | Fragile manual theme switching; ignores system theme animations. |
| **MEDIUM** | Project identity still named "FurniFlow AI" (316 occurrences) | `build.gradle.kts`, `AndroidManifest.xml`, `main.dart` | Brand inconsistency with graduation thesis title SANAA (صَنْعة). |
| **MEDIUM** | Layer violation in Settings screen | `lib/presentation/screens/settings/settings_screen.dart:177` | Widget accesses `dashboard.repository` directly instead of calling a provider method. |
| **LOW** | Boilerplate Flutter launcher icon | `android/app/src/main/res/mipmap-*` | Default Flutter logo on Android home screen. |
| **LOW** | Unused `cupertino_icons` dependency | `pubspec.yaml:38` | Minor dead dependency in configuration. |

### 11.2 Remaining Work Prioritization

* **Must-Have Before Graduation Demo:**
  1. Fix `StatusChip` to consume `FurniFlowSemanticColors.of(context)` so status badges are crisp and legible in dark mode.
  2. Replace all hardcoded `Colors.grey` text with `theme.colorScheme.onSurfaceVariant`.
  3. Resolve Gradle cross-drive compilation issue to produce a working release `.apk`.
  4. Fix layer violation in `SettingsScreen`.
  5. Replace Android app label and package naming with SANAA (`com.sanaa.app`).
  6. Generate custom SANAA launcher icon and splash.

* **Nice-to-Have (Post-Demo / Future Work):**
  1. Hardware camera QR/barcode scanner integration (`mobile_scanner`).
  2. PDF invoice and quotation generator (`pdf` / `printing` package).
  3. 2D rectangular bin-packing nesting algorithm for sheet materials.
  4. Photo attachments for defect logging in Quality Control.

### 11.3 Backend Integration Readiness
* **Domain Models:** All 22 domain entities implement complete serialization methods (`toMap()`, `fromMap()`), allowing drop-in conversion to `toJson()` / `fromJson()`.
* **Repository Architecture:** The repository interface [`FurniFlowRepository`](../lib/domain/repositories/furniflow_repository.dart) defines 38 abstract asynchronous methods. The presentation layer depends purely on this interface via Providers, allowing SQLite to be swapped for a REST or GraphQL client without altering any UI widgets.
* **Domain Enums:** All business domain states (`OrderStatus`, `MoStatus`, `WorkOrderStatus`, `QcResult`, `UserRole`, `MoveType`) are cleanly isolated in the domain layer with localized string helpers.

---

## 12. Overall Completion

### 12.1 Completion by Module

| # | Module | Completion % | Calculation Basis |
|:---:|---|:---:|---|
| 1 | **Login & Roles** | **70%** | Role switcher and permission gating working; real password auth missing. |
| 2 | **Factory Dashboard** | **95%** | 100% computed from SQLite at runtime; minor theme token refactoring needed. |
| 3 | **Customers & Orders** | **90%** | Full search, details, and creation with validation; PDF invoice export missing. |
| 4 | **Furniture Configurator** | **85%** | Complete custom dimensions, wood/finish/hardware specs; 3D mesh out of scope. |
| 5 | **Cost Simulator & BOM** | **85%** | Live sliders, versioning, scaling math, approval locking; 2D nesting missing. |
| 6 | **Inventory & Purchasing** | **90%** | Balances, shortage 1-tap PO, atomic receiving, average cost; multi-currency missing. |
| 7 | **Production Tracking** | **85%** | 14 MOs across 6 work centers, hours, stage progress; live web socket missing. |
| 8 | **QR & Barcode** | **15%** | Informative modal and route present; hardware camera scanner missing. |
| 9 | **Quality Control** | **85%** | Inspection records, defect codes, rework tracking; photo defect capture missing. |
| 10 | **Tasks & Approvals** | **90%** | Role-gated PO and BOM approvals, audit trail; digital signature missing. |
| 11 | **Reports & Notifications** | **60%** | Floor alerts wired to real DB; executive PDF/Excel report export missing. |
| 12 | **Factory Pulse AI & Assistant** | **85%** | Offline rule engine, operational queries, alerts; cloud LLM omitted intentionally. |

### 12.2 Total Project Completion Score

$$\text{Overall App Completion} = \frac{\sum \text{Module Scores}}{12} = \frac{935}{12} \approx \mathbf{78\%}$$

* **Calculation Rationale:** Unweighted arithmetic mean across the 12 functional graduation requirements. Core ERP and shop-floor MES workflows (Order &rarr; Configurator &rarr; BOM &rarr; Stock Check &rarr; Shortage &rarr; Purchase Request &rarr; Approval &rarr; Atomic Receiving &rarr; Production Tracking &rarr; Quality Inspection &rarr; Cost Variance) are **100% operational in SQLite without backend dependency**. Remaining work focuses on peripheral hardware (camera QR), PDF export, branding cleanup, and theme token unification.
