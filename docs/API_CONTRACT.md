# SANAA — Data & API Contract (Proposal)

> **Status:** Proposal for review by the backend (FastAPI + PostgreSQL) and web teams.
> **Source of truth:** generated from the current mobile code — domain entities in `lib/domain/entities/`, the repository interface `lib/domain/repositories/furniflow_repository.dart`, and the SQLite schema in `lib/core/database/database_tables.dart` (schema version 3).
> Everything under **Endpoints** is marked *proposal — to be confirmed with backend*. Field names and enum values reflect what the app stores **today**, so a backend that follows them can sync without translation.

---

## 1. Conventions

| Topic | Convention | Notes on current mobile behaviour |
|---|---|---|
| **IDs** | Opaque strings. New records use **UUID v4** (`IdGenerator.nextUuid()`). | Demo seed data uses readable IDs (`cust-001`, `prod-001`, `so-17`, `sup-001`). The backend must treat IDs as opaque strings, not parse them. |
| **Business numbers** | Human-readable, unique: `SO-{yyyy}-{0000}` (sales orders), `MO-{yyyy}-{0000}` (manufacturing orders), `PR-{n}` (purchase requests). | Generated on device today; must become server-authoritative (§5). |
| **Dates / times** | ISO-8601. **Proposal: UTC with `Z`**, e.g. `2026-11-04T09:30:00Z`. | The app currently writes **local time without an offset** (`DateTime.now().toIso8601String()` → `2026-11-04T11:30:00.000`). Migration needed — see Open Questions. |
| **Money** | **Integer piastres** (1 EGP = 100 piastres). Currency **EGP**. JSON type `integer`. | Stored as `INTEGER` in SQLite and wrapped in the `Money` value type. Never send floats for money. |
| **Quantities** | Decimal numbers in the material's unit (`number`). | e.g. `0.85` m³ of beech. |
| **Dimensions** | **Centimetres** (`number`). | `length_cm`, `width_cm`, `height_cm` on order item specs. `products.dimensions` is still free text (Arabic) — see Open Questions. |
| **Percentages** | `number` where `14` means 14 %. | Waste, overhead, margin, scrap. |
| **Booleans** | JSON `true`/`false`. | SQLite stores `0`/`1`. |
| **Enums** | camelCase strings equal to the Dart enum `.name` (e.g. `inProduction`). | Parsed case-insensitively on device. |
| **JSON field naming** | **snake_case**, identical to SQLite column names. | |
| **Localised text** | Paired fields `*_ar` / `*_en` (or `title` + `title_ar`). | Arabic is the default UI language. |
| **Lists stored as text** | Sent as JSON arrays over the API. | `order_item_specs.accessories` is a JSON-encoded string in SQLite. |

### 1.1 Pagination (proposal)

```
GET /api/v1/orders?page=1&page_size=20&status=inProduction&sort=-order_date
```

```json
{
  "items": [ /* ... */ ],
  "page": 1,
  "page_size": 20,
  "total": 57
}
```

### 1.2 Error response (proposal)

```json
{
  "error": {
    "code": "insufficient_stock",
    "message": "Not enough stock to reserve material rm-001.",
    "message_ar": "الرصيد غير كافٍ لحجز الخامة rm-001.",
    "details": { "material_id": "rm-001", "shortage_quantity": 0.35 }
  }
}
```

HTTP status: `400` validation, `401` unauthenticated, `403` role not allowed, `404` not found, `409` conflict (duplicate number, stale version, already approved), `422` business-rule violation.

### 1.3 Sync metadata (proposal)

Every synced entity should gain `updated_at`, `deleted_at` (soft delete) and an integer `version`. **Not present in the mobile schema yet** except where listed below.

---

## 2. Entities

Types: `string`, `integer`, `number` (decimal), `boolean`, `datetime` (ISO-8601 string), `money` (integer piastres), `enum`, `array`.

### 2.1 Customer — `customers`

```json
{
  "id": "cust-001",
  "name": "معرض الأمل للأثاث",
  "phone": "01001234567",
  "city": "دمياط",
  "address": "شارع الجلاء، دمياط الجديدة",
  "customer_type": "Showroom",
  "created_at": "2026-09-01T08:00:00Z"
}
```

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | string | yes | |
| `name` | string | yes | |
| `phone` | string | yes | Egyptian mobile format validated on device |
| `city` | string | yes | |
| `address` | string | no | Nullable in DB, non-null in entity (empty string) |
| `customer_type` | string | yes | Free text today: `Showroom`, `Retail`, `Wholesale`, `Designer`, `Contractor`, `Commercial` → candidate enum |
| `created_at` | datetime | yes | |

### 2.2 Product — `products`

```json
{
  "id": "prod-001",
  "sku": "FURN-BED-001",
  "name_ar": "غرفة نوم ماستر فينيسيا",
  "name_en": "Venice Master Bedroom",
  "category": "Bedrooms",
  "wood_type": "خشب زان أحمر + قشرة أرو",
  "dimensions": "دولاب: 280x65x230 سم / سرير: 180x200 سم",
  "base_price": 8500000,
  "image_url": null,
  "created_at": "2026-09-01T08:00:00Z"
}
```

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | string | yes | |
| `sku` | string | yes | Unique |
| `name_ar`, `name_en` | string | yes | |
| `category` | string | yes | Free text (`Salons`, `Living`, `Kitchens`, …) |
| `wood_type` | string | yes | Free text (Arabic) |
| `dimensions` | string | yes | Free text; structured dimensions live on order item specs |
| `base_price` | money | yes | |
| `image_url` | string | no | |
| `created_at` | datetime | yes | |

### 2.3 Product BOM template — `boms` + `bom_items`

```json
{
  "id": "bom-001",
  "product_id": "prod-001",
  "version": "v1",
  "total_estimated_cost": 4200000,
  "notes": null,
  "is_active": true,
  "items": [
    {
      "id": "bomi-001",
      "bom_id": "bom-001",
      "material_name_ar": "خشب زان روماني",
      "material_name_en": "Romanian Beech",
      "unit": "متر مكعب (m3)",
      "standard_quantity": 0.85,
      "scrap_factor_percent": 12.0,
      "unit_cost": 2800000,
      "work_center": "carpentry"
    }
  ]
}
```

**Bom**

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | string | yes | |
| `product_id` | string | yes | FK → products (cascade delete) |
| `version` | string | yes | Text label |
| `total_estimated_cost` | money | yes | |
| `notes` | string | no | |
| `is_active` | boolean | yes | Default `true` |
| `items` | array\<BomItem\> | yes | Nested in API; separate table on device |

**BomItem**

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | string | yes | |
| `bom_id` | string | yes | FK → boms (cascade) |
| `material_name_ar`, `material_name_en` | string | yes | Name only — no `material_id` link in the template today |
| `unit` | string | yes | Free text, bilingual (`متر مكعب (m3)`) |
| `standard_quantity` | number | yes | |
| `scrap_factor_percent` | number | yes | Default 0 |
| `unit_cost` | money | yes | |
| `work_center` | enum `WorkCenterType` | yes | |

### 2.4 Order item specs (configurator) — `order_item_specs`

```json
{
  "id": "spec-7f1c…",
  "order_id": "so-17",
  "order_item_id": "item-17",
  "product_model": "Venice Master Bedroom",
  "length_cm": 280,
  "width_cm": 65,
  "height_cm": 230,
  "wood_type": "زان روماني",
  "color_finish": "بندقي مطفي",
  "fabric": "قطيفة بيج",
  "accessories": ["مقابض نحاس", "مفصلات هيدروليك"],
  "quantity": 1,
  "notes": null,
  "created_at": "2026-11-04T09:30:00Z"
}
```

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | string | yes | |
| `order_id` | string | yes | No FK constraint on device |
| `order_item_id` | string | yes | |
| `product_model` | string | yes | |
| `length_cm`, `width_cm`, `height_cm` | number | yes | Validated 5–600 cm on device |
| `wood_type` | string | yes | |
| `color_finish` | string | yes | |
| `fabric` | string | no | |
| `accessories` | array\<string\> | yes | JSON text on device; default `[]` |
| `quantity` | integer | yes | |
| `notes` | string | no | |
| `created_at` | datetime | yes | |

### 2.5 Order BOM (scaled, versioned, approvable) — `order_boms` + `order_bom_items`

```json
{
  "id": "obom-2a9e…",
  "order_id": "so-17",
  "version": 2,
  "is_approved": true,
  "materials_cost": 3150000,
  "waste_percent": 10.0,
  "labor_hours": 96.0,
  "labor_rate_per_hour": 7500,
  "labor_cost": 720000,
  "overhead_percent": 15.0,
  "overhead_cost": 580500,
  "total_cost": 4450500,
  "target_margin_percent": 30.0,
  "suggested_price": 6357857,
  "approved_by": "م. أحمد",
  "approved_at": "2026-11-04T10:05:00Z",
  "created_at": "2026-11-04T09:45:00Z",
  "items": [
    {
      "id": "obi-01",
      "order_bom_id": "obom-2a9e…",
      "material_id": "rm-001",
      "material_name_ar": "خشب زان روماني",
      "material_name_en": "Romanian Beech",
      "scaling_type": "surfaceArea",
      "base_quantity": 0.85,
      "scaled_quantity": 0.93,
      "waste_factor_percent": 12.0,
      "final_quantity": 1.04,
      "unit": "متر مكعب (m3)",
      "unit_cost": 2800000,
      "line_cost": 2912000
    }
  ]
}
```

**OrderBom**

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | string | yes | |
| `order_id` | string | yes | |
| `version` | integer | yes | Increments per order |
| `is_approved` | boolean | yes | At most one approved version per order; approving one un-approves the others |
| `materials_cost` | money | yes | Σ `line_cost` |
| `waste_percent` | number | yes | |
| `labor_hours` | number | yes | |
| `labor_rate_per_hour` | money | yes | |
| `labor_cost` | money | yes | `labor_hours × labor_rate_per_hour` |
| `overhead_percent` | number | yes | |
| `overhead_cost` | money | yes | |
| `total_cost` | money | yes | materials + labor + overhead |
| `target_margin_percent` | number | yes | |
| `suggested_price` | money | yes | |
| `approved_by` | string | no | |
| `approved_at` | datetime | no | |
| `created_at` | datetime | yes | |
| `items` | array\<OrderBomItem\> | yes | |

**OrderBomItem**

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | string | yes | |
| `order_bom_id` | string | yes | FK → order_boms (cascade) |
| `material_id` | string | yes | → raw_materials |
| `material_name_ar`, `material_name_en` | string | yes | Snapshot at calculation time |
| `scaling_type` | enum `BomScalingType` | yes | |
| `base_quantity` | number | yes | From the product template |
| `scaled_quantity` | number | yes | After dimensional scaling |
| `waste_factor_percent` | number | yes | |
| `final_quantity` | number | yes | Scaled + waste; used for stock checks and reservations |
| `unit` | string | yes | |
| `unit_cost` | money | yes | |
| `line_cost` | money | yes | |

### 2.6 Sales order — `sales_orders` + `order_items`

```json
{
  "id": "so-17",
  "order_number": "SO-2026-0017",
  "customer_id": "cust-001",
  "total_amount": 8500000,
  "advance_payment": 3000000,
  "remaining_balance": 5500000,
  "status": "inProduction",
  "order_date": "2026-10-20T09:00:00Z",
  "promised_delivery_date": "2026-11-25T15:00:00Z",
  "notes": null,
  "items": [
    {
      "id": "item-17",
      "order_id": "so-17",
      "product_id": "prod-001",
      "quantity": 1,
      "unit_price": 8500000,
      "customization_notes": null
    }
  ]
}
```

**SalesOrder**

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | string | yes | |
| `order_number` | string | yes | Unique, `SO-{yyyy}-{0000}` |
| `customer_id` | string | yes | FK → customers |
| `total_amount` | money | yes | |
| `advance_payment` | money | yes | Validated `0 ≤ advance ≤ total` on device |
| `remaining_balance` | money | yes | `total − advance` |
| `status` | enum `OrderStatus` | yes | |
| `order_date` | datetime | yes | |
| `promised_delivery_date` | datetime | yes | Delay is **derived** (promised date passed and not delivered/cancelled), not stored |
| `notes` | string | no | |
| `items` | array\<OrderItem\> | yes | |

**OrderItem**

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | string | yes | |
| `order_id` | string | yes | FK (cascade) |
| `product_id` | string | yes | FK → products |
| `quantity` | integer | yes | |
| `unit_price` | money | yes | |
| `customization_notes` | string | no | |

### 2.7 Manufacturing order — `manufacturing_orders`

```json
{
  "id": "mo-9c2d…",
  "mo_number": "MO-2026-0017",
  "sales_order_id": "so-17",
  "product_id": "prod-001",
  "bom_id": "bom-001",
  "quantity": 1,
  "status": "inProgress",
  "start_date": "2026-10-21T08:00:00Z",
  "target_date": "2026-11-25T15:00:00Z",
  "actual_completion_date": null,
  "estimated_cost": 4450500,
  "actual_cost": 1210000
}
```

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | string | yes | |
| `mo_number` | string | yes | Unique |
| `sales_order_id` | string | yes | FK |
| `product_id` | string | yes | FK |
| `bom_id` | string | yes | FK → boms (template) |
| `quantity` | integer | yes | |
| `status` | enum `MoStatus` | yes | |
| `start_date`, `target_date` | datetime | yes | |
| `actual_completion_date` | datetime | no | Set when status becomes `completed` |
| `estimated_cost` | money | yes | Overwritten with the approved order BOM `total_cost` |
| `actual_cost` | money | yes | Incremented by each cost-ledger entry |

### 2.8 Work order (production stage) — `work_orders`

```json
{
  "id": "wo-1",
  "mo_id": "mo-9c2d…",
  "step_number": 1,
  "work_center": "carpentry",
  "assigned_artisan": "الأسطى حسني",
  "status": "completed",
  "planned_hours": 32.0,
  "actual_hours": 30.5,
  "notes": null
}
```

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | string | yes | |
| `mo_id` | string | yes | FK (cascade) |
| `step_number` | integer | yes | 1–6, in `WorkCenterType` order |
| `work_center` | enum `WorkCenterType` | yes | The production **stage** |
| `assigned_artisan` | string | no | Free-text name (no users table yet) |
| `status` | enum `WorkOrderStatus` | yes | |
| `planned_hours`, `actual_hours` | number | yes | |
| `notes` | string | no | |

### 2.9 Raw material — `raw_materials`

```json
{
  "id": "rm-001",
  "code": "TMB-BEECH-RO",
  "name_ar": "خشب زان روماني",
  "name_en": "Romanian Beech",
  "category": "Timber",
  "unit": "متر مكعب (m3)",
  "current_stock": 4.2,
  "min_threshold": 2.0,
  "average_cost": 2800000,
  "updated_at": "2026-11-04T08:00:00Z"
}
```

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | string | yes | |
| `code` | string | yes | Unique |
| `name_ar`, `name_en` | string | yes | |
| `category` | string | yes | `Timber`, `Veneer`, `Upholstery`, `Hardware`, `Finishes`, … |
| `unit` | string | yes | Bilingual free text — candidate enum (`m3`, `m2`, `m`, `sheet`, `set`, `L`) |
| `current_stock` | number | yes | **On hand**. Available = on hand − active reservations |
| `min_threshold` | number | yes | Low stock when `current_stock ≤ min_threshold` |
| `average_cost` | money | yes | Per unit |
| `updated_at` | datetime | yes | |

### 2.10 Stock move — `stock_moves`

```json
{
  "id": "sm-51e0…",
  "material_id": "rm-001",
  "mo_id": null,
  "move_type": "inboundReceipt",
  "quantity": 2.0,
  "cost_per_unit": 2800000,
  "timestamp": "2026-11-04T12:00:00Z",
  "recorded_by": "أمين المخزن"
}
```

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | string | yes | |
| `material_id` | string | yes | FK |
| `mo_id` | string | no | FK → manufacturing_orders |
| `move_type` | enum `StockMoveType` | yes | `inboundReceipt` adds to stock; all others subtract |
| `quantity` | number | yes | Always positive; direction comes from `move_type` |
| `cost_per_unit` | money | yes | |
| `timestamp` | datetime | yes | |
| `recorded_by` | string | yes | Free-text name |

### 2.11 Stock reservation — `stock_reservations`

```json
{
  "id": "res-3b7a…",
  "order_id": "so-17",
  "material_id": "rm-001",
  "reserved_quantity": 1.04,
  "status": "active",
  "created_at": "2026-11-04T10:10:00Z",
  "updated_at": "2026-11-04T10:10:00Z"
}
```

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | string | yes | |
| `order_id` | string | yes | |
| `material_id` | string | yes | |
| `reserved_quantity` | number | yes | ≤ available at reservation time (partial reservation allowed) |
| `status` | enum `ReservationStatus` | yes | |
| `created_at`, `updated_at` | datetime | yes | |

### 2.12 Supplier — `suppliers`

```json
{
  "id": "sup-001",
  "name": "Damietta Timber Import Co.",
  "name_ar": "شركة دمياط لاستيراد الأخشاب",
  "contact_person": "أ. محمود",
  "phone": "01112223334",
  "email": null,
  "address": "المنطقة الحرة، ميناء دمياط",
  "materials_supplied": "خشب زان روماني، خشب أرو يوغوسلافي",
  "rating": 4.5,
  "created_at": "2026-09-01T08:00:00Z"
}
```

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | string | yes | |
| `name`, `name_ar` | string | yes | |
| `contact_person` | string | yes | |
| `phone` | string | yes | |
| `email` | string | no | |
| `address` | string | yes | |
| `materials_supplied` | string | yes | Free text — candidate many-to-many with raw_materials |
| `rating` | number | yes | 0–5, default 4.5 |
| `created_at` | datetime | yes | |

### 2.13 Purchase request — `purchase_requests` + `purchase_request_items`

```json
{
  "id": "pr-8d4f…",
  "pr_number": "PR-48213",
  "order_id": "so-17",
  "supplier_id": "sup-001",
  "supplier_name": "شركة دمياط لاستيراد الأخشاب",
  "status": "pendingApproval",
  "total_estimated_cost": 980000,
  "notes": "نقص زان لطلب SO-2026-0017",
  "created_by": "أمين المخزن",
  "created_at": "2026-11-04T10:20:00Z",
  "updated_at": "2026-11-04T10:20:00Z",
  "items": [
    {
      "id": "pri-01",
      "pr_id": "pr-8d4f…",
      "material_id": "rm-001",
      "material_name_ar": "خشب زان روماني",
      "material_name_en": "Romanian Beech",
      "quantity_requested": 0.35,
      "quantity_received": 0.0,
      "unit": "متر مكعب (m3)",
      "estimated_unit_cost": 2800000,
      "total_cost": 980000
    }
  ]
}
```

**PurchaseRequest**

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | string | yes | |
| `pr_number` | string | yes | Unique. Device generates `PR-{epochMillis % 100000}` → collision risk, must move to the server |
| `order_id` | string | no | Order that triggered the shortage |
| `supplier_id` | string | no | |
| `supplier_name` | string | no | Snapshot |
| `status` | enum `PurchaseRequestStatus` | yes | |
| `total_estimated_cost` | money | yes | Σ item `total_cost` |
| `notes` | string | no | |
| `created_by` | string | yes | Free-text name |
| `created_at`, `updated_at` | datetime | yes | |
| `items` | array\<PurchaseRequestItem\> | yes | |

**PurchaseRequestItem**

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | string | yes | |
| `pr_id` | string | yes | FK (cascade) |
| `material_id` | string | yes | |
| `material_name_ar`, `material_name_en` | string | yes | |
| `quantity_requested` | number | yes | |
| `quantity_received` | number | yes | Cumulative; default 0 |
| `unit` | string | yes | |
| `estimated_unit_cost` | money | yes | |
| `total_cost` | money | yes | |

### 2.14 Approval — `approvals`

```json
{
  "id": "apv-1",
  "entity_type": "purchase_request",
  "entity_id": "pr-8d4f…",
  "decision": "approved",
  "user_name": "م. أحمد",
  "user_role": "factoryManager",
  "note": null,
  "created_at": "2026-11-04T10:30:00Z"
}
```

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | string | yes | |
| `entity_type` | string | yes | `purchase_request`, `order_bom` → candidate enum |
| `entity_id` | string | yes | |
| `decision` | enum `ApprovalDecision` | yes | |
| `user_name` | string | yes | |
| `user_role` | enum `UserRole` | yes | Stored as text |
| `note` | string | no | |
| `created_at` | datetime | yes | |

### 2.15 Quality check — `quality_checks`

```json
{
  "id": "qc-1",
  "mo_id": "mo-9c2d…",
  "work_order_id": "wo-4",
  "inspector_name": "م. سامي",
  "result": "rework",
  "defect_code": "PAINT-RUN",
  "notes": "سيلان في طبقة الأستر",
  "timestamp": "2026-11-04T13:00:00Z"
}
```

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | string | yes | |
| `mo_id` | string | yes | FK |
| `work_order_id` | string | no | FK |
| `inspector_name` | string | yes | |
| `result` | enum `QcResult` | yes | |
| `defect_code` | string | no | Free text |
| `notes` | string | no | |
| `timestamp` | datetime | yes | |

### 2.16 Cost ledger entry — `cost_ledgers`

```json
{
  "id": "cl-1",
  "mo_id": "mo-9c2d…",
  "cost_category": "directLabor",
  "amount": 450000,
  "description": "أجر مرحلة النجارة",
  "timestamp": "2026-11-04T14:00:00Z"
}
```

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | string | yes | |
| `mo_id` | string | yes | FK |
| `cost_category` | enum `CostCategory` | yes | JSON key is `cost_category` (Dart field: `category`) |
| `amount` | money | yes | Positive; added to MO `actual_cost` in the same transaction |
| `description` | string | no | |
| `timestamp` | datetime | yes | |

### 2.17 Pulse alert — `pulse_alerts`

```json
{
  "id": "pa-6c1e…",
  "type": "material_shortage",
  "severity": "high",
  "title": "Material shortage for SO-2026-0017",
  "title_ar": "نقص خامات للطلب SO-2026-0017",
  "explanation": "Romanian Beech required 1.04 m3, available 0.69 m3.",
  "explanation_ar": "المطلوب 1.04 م3 من الزان الروماني والمتاح 0.69 م3.",
  "recommended_action": "Create a purchase request for 0.35 m3.",
  "recommended_action_ar": "أنشئ طلب شراء بكمية 0.35 م3.",
  "related_order_id": "so-17",
  "related_material_id": "rm-001",
  "shortage_quantity": 0.35,
  "status": "open",
  "created_at": "2026-11-04T10:12:00Z",
  "resolved_at": null
}
```

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | string | yes | |
| `type` | enum `PulseAlertType` | yes | Stored as string; only `material_shortage` is generated today |
| `severity` | enum `PulseAlertSeverity` | yes | |
| `title`, `title_ar` | string | yes | |
| `explanation`, `explanation_ar` | string | yes | |
| `recommended_action`, `recommended_action_ar` | string | yes | |
| `related_order_id` | string | no | |
| `related_material_id` | string | no | |
| `shortage_quantity` | number | yes | Default 0 |
| `status` | enum `PulseAlertStatus` | yes | Becomes `acknowledged` when a purchase request is created from the alert |
| `created_at` | datetime | yes | |
| `resolved_at` | datetime | no | |

### 2.18 Audit log entry — `audit_log`

```json
{
  "id": "al-1",
  "action": "purchase_approved",
  "actor_name": "م. أحمد",
  "actor_role": "factoryManager",
  "entity_type": "purchase_request",
  "entity_id": "pr-8d4f…",
  "details": "اعتماد طلب الشراء PR-48213",
  "timestamp": "2026-11-04T10:30:00Z"
}
```

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | string | yes | |
| `action` | enum `AuditAction` | yes | Stored as string |
| `actor_name` | string | yes | |
| `actor_role` | string | yes | `UserRole` name, or `System Automation` for automatic actions |
| `entity_type` | string | yes | `sales_order`, `order_bom`, `purchase_request` |
| `entity_id` | string | yes | |
| `details` | string | yes | Human-readable (Arabic) description — candidate for structured JSON before/after |
| `timestamp` | datetime | yes | |

### 2.19 Users & roles — *proposal, not in the mobile schema*

The app has **no users table and no login**. The current role is a local demo setting (`UserRole` enum, persisted on device). Actor names in approvals, audit log, stock moves and work orders are **free-text**. Proposed backend model:

```json
{
  "id": "usr-1",
  "full_name": "م. أحمد السيد",
  "phone": "01000000000",
  "email": "ahmed@example.com",
  "role": "factoryManager",
  "is_active": true,
  "created_at": "2026-09-01T08:00:00Z"
}
```

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | string | yes | Replaces free-text actor names (`approved_by`, `user_name`, `actor_name`, `recorded_by`, `created_by`, `assigned_artisan`, `inspector_name`) with user IDs |
| `full_name` | string | yes | |
| `phone`, `email` | string | no | |
| `role` | enum `UserRole` | yes | Extend to the 7 roles planned in the project form |
| `is_active` | boolean | yes | |
| `created_at` | datetime | yes | |

### 2.20 Device-only entities (not part of the shared contract)

- `chat_messages`: local AI assistant history (`id`, `text`, `is_user`, `timestamp`, `metadata_json`).
- `AiInsight`: an in-memory list returned by `getAiInsights()`; not persisted. Will be superseded by Pulse alerts.

---

## 3. Enums (exact values)

| Enum | Values | Used by |
|---|---|---|
| `OrderStatus` | `draft`, `confirmed`, `inProduction`, `readyForDelivery`, `delivered`, `cancelled` | `sales_orders.status` |
| `MoStatus` | `scheduled`, `inProgress`, `qualityInspection`, `completed` | `manufacturing_orders.status` |
| `WorkOrderStatus` | `pending`, `inProgress`, `completed`, `reworkRequired` | `work_orders.status` |
| `WorkCenterType` (production stages, in order) | `carpentry`, `cncMachining`, `prepSanding`, `paintingFinishing`, `upholstery`, `assembly` | `work_orders.work_center`, `bom_items.work_center` |
| `QcResult` | `passed`, `rework`, `rejected` | `quality_checks.result` |
| `StockMoveType` | `inboundReceipt`, `issueToProduction`, `scrapLoss`, `inventoryAdjustment` | `stock_moves.move_type` |
| `ReservationStatus` | `active`, `released`, `consumed` | `stock_reservations.status` |
| `BomScalingType` | `surfaceArea`, `fabric`, `fixed` | `order_bom_items.scaling_type` |
| `CostCategory` | `rawMaterial`, `directLabor`, `machineTime`, `indirectOverhead` | `cost_ledgers.cost_category` |
| `PurchaseRequestStatus` | `draft`, `pendingApproval`, `approved`, `rejected`, `ordered`, `received` | `purchase_requests.status` |
| `ApprovalDecision` | `approved`, `rejected` | `approvals.decision` |
| `PulseAlertType` (string today) | `material_shortage`, `delivery_delay`, `quality_issue` | `pulse_alerts.type` |
| `PulseAlertSeverity` | `low`, `medium`, `high`, `critical` | `pulse_alerts.severity` |
| `PulseAlertStatus` | `open`, `acknowledged`, `resolved` | `pulse_alerts.status` |
| `UserRole` | `factoryManager`, `productionSupervisor`, `warehouseKeeper`, `accountant` | approvals, audit log, permissions |
| `AuditAction` (string today) | `bom_approval`, `purchase_request_created`, `purchase_approved`, `purchase_rejected`, `goods_received`, `stock_reserved`, `stock_released` (also documented: `order_status_change`) | `audit_log.action` |

### 3.1 Current role permissions (from `user_role.dart`)

| Permission | factoryManager | productionSupervisor | warehouseKeeper | accountant |
|---|:-:|:-:|:-:|:-:|
| View orders | ✅ | ✅ | ✅ | ✅ |
| View financials | ✅ | | | ✅ |
| View manufacturing | ✅ | ✅ | | |
| View inventory | ✅ | ✅ | ✅ | |
| Manage inventory | ✅ | | ✅ | |
| View quality control | ✅ | ✅ | ✅ | |
| View customers / CRM | ✅ | | | ✅ |
| View purchasing | ✅ | | ✅ | ✅ |
| View tasks & approvals | ✅ | ✅ | | |
| Approve BOMs | ✅ | | | |
| Approve purchases | ✅ | | | |
| Manage users | ✅ | | | |

---

## 4. Endpoints — *proposal, to be confirmed with backend*

Base path `/api/v1`. All endpoints require `Authorization: Bearer <token>` except auth. Each row maps to the repository method the mobile app already calls, so a `RemoteFurniFlowRepository` can implement the same interface.

### 4.1 Auth & users (new)

| Method | Path | Request | Response |
|---|---|---|---|
| POST | `/auth/login` | `{ "phone" \| "email", "password" }` | `{ "access_token", "refresh_token", "user": User }` |
| POST | `/auth/refresh` | `{ "refresh_token" }` | `{ "access_token" }` |
| GET | `/me` | — | `User` |
| GET | `/users` | `?role=` | `Page<User>` |

### 4.2 Customers

| Method | Path | Repository method | Request | Response |
|---|---|---|---|---|
| GET | `/customers` | `getCustomers()` | `?q=&page=` | `Page<Customer>` |
| GET | `/customers/{id}` | `getCustomerById(id)` | — | `Customer` |
| PUT | `/customers/{id}` | `saveCustomer(customer)` (upsert) | `Customer` | `Customer` |

### 4.3 Products & BOM templates

| Method | Path | Repository method | Request | Response |
|---|---|---|---|---|
| GET | `/products` | `getProducts()` | `?category=` | `Page<Product>` |
| GET | `/products/{id}` | `getProductById(id)` | — | `Product` |
| GET | `/products/{id}/bom` | `getBomForProduct(productId)` | — | `Bom` (active version, with items) |

### 4.4 Sales orders

| Method | Path | Repository method | Request | Response |
|---|---|---|---|---|
| GET | `/orders` | `getSalesOrders()` | `?status=&customer_id=&delayed=true&page=` | `Page<SalesOrder>` (with customer + items) |
| GET | `/orders/{id}` | `getSalesOrderById(id)` | — | `SalesOrder` |
| POST | `/orders` | `createSalesOrder(...)` | `{ "customer": Customer, "product_id", "quantity", "advance_payment", "promised_delivery_date", "notes" }` | `201 SalesOrder` (server assigns `order_number`, creates the MO + 6 work orders) |
| PATCH | `/orders/{id}/status` | `updateOrderStatus(id, status)` | `{ "status": OrderStatus }` | `SalesOrder` |

### 4.5 Configurator specs

| Method | Path | Repository method | Request | Response |
|---|---|---|---|---|
| GET | `/orders/{id}/specs` | `getOrderItemSpecs(orderId)` | — | `OrderItemSpecs` or `404` |
| PUT | `/orders/{id}/specs` | `saveOrderItemSpecs(specs)` | `OrderItemSpecs` | `OrderItemSpecs` |

### 4.6 Order BOM & cost simulator

| Method | Path | Repository method | Request | Response |
|---|---|---|---|---|
| GET | `/orders/{id}/boms` | `getOrderBoms(orderId)` | — | `OrderBom[]` (all versions) |
| GET | `/orders/{id}/boms/approved` | `getApprovedOrderBom(orderId)` | — | `OrderBom` or `404` |
| POST | `/orders/{id}/boms` | `saveOrderBom(bom)` | Simulator inputs `{ "waste_percent", "labor_hours", "labor_rate_per_hour", "overhead_percent", "target_margin_percent" }` | `201 OrderBom` (server computes items and costs, next `version`) |
| POST | `/order-boms/{id}/approve` | `approveOrderBom(...)` | `{ "note" }` (approver from token) | `OrderBom` (+ approval + audit entry; MO `estimated_cost` updated) |

### 4.7 Stock availability & reservations

| Method | Path | Repository method | Request | Response |
|---|---|---|---|---|
| GET | `/orders/{id}/availability` | `checkMaterialAvailability(orderId)` | — | `{ "has_shortage": bool, "items": MaterialStatus[] }` |
| GET | `/orders/{id}/materials-status` | `getOrderMaterialsStatus(orderId)` | — | `MaterialStatus[]` |
| POST | `/orders/{id}/reservations` | `reserveStockForOrder(...)` | — (actor from token) | `StockReservation[]` (+ shortage alerts) |
| DELETE | `/orders/{id}/reservations` | `releaseStockForOrder(...)` | — | `204` |
| GET | `/orders/{id}/reservations` | `getStockReservations(orderId)` | — | `StockReservation[]` |

`MaterialStatus` (current device keys):

```json
{
  "material_id": "rm-001",
  "material_name": "خشب زان روماني",
  "unit": "متر مكعب (m3)",
  "required_quantity": 1.04,
  "available_stock": 0.69,
  "on_hand": 4.2,
  "shortage_quantity": 0.35,
  "status": "partially_available"
}
```

`status` ∈ `available`, `partially_available`, `shortage`. Note: the device's top-level key is `hasShortage` (camelCase) — the API should use `has_shortage`.

### 4.8 Inventory

| Method | Path | Repository method | Request | Response |
|---|---|---|---|---|
| GET | `/materials` | `getRawMaterials()` | `?low_stock=true&category=` | `Page<RawMaterial>` |
| GET | `/stock-moves` | `getStockMoves()` | `?material_id=&mo_id=&page=` | `Page<StockMove>` (with `material_name`) |
| POST | `/stock-moves` | `recordStockMove(move)` | `StockMove` (without `id`) | `201 StockMove` (stock updated atomically) |

### 4.9 Factory Pulse alerts

| Method | Path | Repository method | Request | Response |
|---|---|---|---|---|
| GET | `/pulse/alerts` | `getPulseAlerts(openOnly)` | `?open_only=true&severity=` | `PulseAlert[]` |
| POST | `/pulse/evaluate` | `evaluateShortageAlerts()` | — | `PulseAlert[]` (new alerts). Long-term this should be a server job, not a client call |
| POST | `/pulse/alerts/{id}/resolve` | `resolvePulseAlert(id)` | — | `PulseAlert` |

### 4.10 Suppliers & purchasing

| Method | Path | Repository method | Request | Response |
|---|---|---|---|---|
| GET | `/suppliers` | `getSuppliers()` | — | `Supplier[]` |
| GET | `/suppliers/{id}` | `getSupplierById(id)` | — | `Supplier` |
| GET | `/purchase-requests` | `getPurchaseRequests()` | `?status=&page=` | `Page<PurchaseRequest>` |
| GET | `/purchase-requests/{id}` | `getPurchaseRequestById(id)` | — | `PurchaseRequest` |
| POST | `/purchase-requests` | `createPurchaseRequest(pr, alertId)` | `PurchaseRequest` (no `pr_number`) + optional `alert_id` | `201 PurchaseRequest` (alert → `acknowledged`) |
| POST | `/purchase-requests/{id}/approve` | `approvePurchaseRequest(...)` | `{ "note" }` | `PurchaseRequest` |
| POST | `/purchase-requests/{id}/reject` | `rejectPurchaseRequest(...)` | `{ "note" }` | `PurchaseRequest` |
| POST | `/purchase-requests/{id}/receive` | `receivePurchaseGoods(...)` | `{ "received_quantity" }` | `PurchaseRequest` (inbound stock moves created, stock updated) |

### 4.11 Approvals & audit log

| Method | Path | Repository method | Request | Response |
|---|---|---|---|---|
| GET | `/approvals` | `getApprovalsForEntity(entityId)` | `?entity_id=` | `Approval[]` |
| GET | `/audit-log` | `getAuditLogs()` | `?entity_id=&action=&page=` | `Page<AuditLogEntry>` |
| POST | `/audit-log` | `recordAuditLog(entry)` | `AuditLogEntry` | `201` — should become server-generated only |

### 4.12 Manufacturing & work orders

| Method | Path | Repository method | Request | Response |
|---|---|---|---|---|
| GET | `/manufacturing-orders` | `getManufacturingOrders()` | `?status=&page=` | `Page<ManufacturingOrder>` (with product + work orders) |
| GET | `/manufacturing-orders/{id}` | `getManufacturingOrderById(id)` | — | `ManufacturingOrder` |
| PATCH | `/manufacturing-orders/{id}/status` | `updateMoStatus(id, status)` | `{ "status": MoStatus }` | `ManufacturingOrder` |
| GET | `/manufacturing-orders/{id}/work-orders` | `getWorkOrdersForMo(moId)` | — | `WorkOrder[]` |
| PATCH | `/work-orders/{id}` | `updateWorkOrderStatus(id, status, actualHours)` | `{ "status": WorkOrderStatus, "actual_hours" }` | `WorkOrder` |

### 4.13 Quality & costing

| Method | Path | Repository method | Request | Response |
|---|---|---|---|---|
| GET | `/quality-checks` | `getQualityChecks()` | `?mo_id=&result=` | `Page<QualityCheck>` |
| POST | `/quality-checks` | `recordQualityCheck(check)` | `QualityCheck` | `201 QualityCheck` |
| GET | `/manufacturing-orders/{id}/cost-ledger` | `getCostLedgers(moId)` | — | `CostLedger[]` |
| POST | `/manufacturing-orders/{id}/cost-ledger` | `recordCostEntry(entry)` | `CostLedger` | `201 CostLedger` (MO `actual_cost` updated) |

### 4.14 Dashboard & assistant

| Method | Path | Repository method | Request | Response |
|---|---|---|---|---|
| GET | `/dashboard/kpis` | `getDashboardMetrics()` | — | `{ "total_orders", "in_production", "ready_orders", "delivered_orders", "active_work_orders" }` (device keys are camelCase today: `totalOrders`, `inProduction`, `readyOrders`, `deliveredOrders`, `activeWorkOrders`) |
| POST | `/assistant/query` | — (`RemoteLlmAiService` stub) | `{ "query", "locale" }` | `{ "text", "metadata" }` |

### 4.15 Device-only operations (no endpoint)

`getChatHistory`, `saveChatMessage`, `clearChatHistory` (local assistant history) and `resetDemoData` (demo seed reset) stay on the device.

---

## 5. Server-authoritative rules

Once the app is connected, the backend must own these. The device may keep a local copy for offline display, but the server value wins on sync.

1. **Business numbering:** `order_number`, `mo_number`, `pr_number` (and future invoice and quotation numbers). The device currently uses a row count (`SO-`/`MO-`) and `epochMillis % 100000` (`PR-`), which can collide across devices.
2. **BOM cost calculation:** scaling of template quantities by dimensions (`surfaceArea`, `fabric`, `fixed`), waste, labor, overhead, total cost and suggested price. Reference implementation: `lib/domain/services/bom_scaling_calculator.dart`. Only one approved order BOM per order.
3. **Stock levels and reservations:** `current_stock` changes only through stock moves. Available = on hand − active reservations. No negative stock. Reservation, release and consumption are atomic.
4. **Approvals and permissions:** who can approve BOMs and purchase requests, enforced by real RBAC on the server. The local demo roles are UI-only.
5. **Purchasing lifecycle:** status transitions (`pendingApproval → approved | rejected → ordered → received`), cumulative receiving, and creating the inbound stock moves.
6. **Final cost and profit:** `actual_cost` aggregation from the cost ledger, MO `estimated_cost` from the approved BOM, variance, and profit per order.
7. **Delay detection and Pulse alerts:** evaluated as a server job so every device sees the same alerts.
8. **Audit log:** written by the server in the same transaction as the action, never accepted from clients as-is.
9. **Timestamps:** server sets `created_at`, `updated_at` and approval times in UTC.

---

## 6. Open questions for the team

1. **Timezone migration:** the device stores local time without an offset. Do we convert existing local data to UTC on first sync, or send `+02:00` offsets?
2. **Sync model:** full offline-first two-way sync (`/sync/push`, `/sync/pull?since=`) or online-first with an offline cache? Who wins on conflict (last-write-wins vs per-field)?
3. **Users and roles:** the 7 roles from the project form — names and permission matrix. Replace free-text actor names with user IDs?
4. **Enums vs free text:** should `customer_type`, product `category`, material `unit`, approval `entity_type`, Pulse `type` and audit `action` become strict enums?
5. **Units:** standardise on codes (`m3`, `m2`, `m`, `sheet`, `set`, `L`) with localisation on the client, instead of bilingual strings like `متر مكعب (m3)`?
6. **Product dimensions:** keep the free-text `products.dimensions`, or add structured `length_cm` / `width_cm` / `height_cm` defaults?
7. **BOM templates:** link `bom_items` to `raw_materials` by `material_id` (today they are matched by name)?
8. **Order creation:** should the backend create the MO and 6 work orders immediately (current device behaviour) or only after BOM approval?
9. **Quotations, invoices and payments:** not in the mobile schema yet. Agree the models before the mobile side adds them.
10. **2D nesting and cutting lists:** server-side jobs? What input and output formats?
11. **Files:** order photos and QC defect photos — upload endpoint and storage (S3-compatible?), max size.
12. **API versioning and error codes:** confirm `/api/v1` and the error envelope in §1.2.
