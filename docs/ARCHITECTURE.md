# FurniFlow AI — System Architecture & Technical Specification

> **Document Version**: 1.0.0  
> **Target Audience**: Core Engineering, QA, System Integrators  
> **Reference Benchmark**: Furniture Industry Research Report (Damietta & Mansoura Industrial Baseline)

---

## 1. Architectural Philosophy

FurniFlow AI adopts **Clean Architecture** to decouple the core business logic from UI frameworks, persistence mechanisms, and third-party plugins.

```
+-------------------------------------------------------------+
|                      Presentation Layer                      |
|    Screens, Widgets, Providers (ChangeNotifier / State)     |
+-------------------------------------------------------------+
                              |
                              v
+-------------------------------------------------------------+
|                        Domain Layer                         |
|        Entities, Repository Contracts, Business Rules       |
+-------------------------------------------------------------+
                              ^
                              |
+-------------------------------------------------------------+
|                         Data Layer                          |
|   DTO Models, SQLite Local Database, Repository Impls       |
+-------------------------------------------------------------+
                              |
                              v
+-------------------------------------------------------------+
|                         Core Layer                          |
|   Database Engine, Localization (AR/EN), Theme System, Utils|
+-------------------------------------------------------------+
```

---

## 2. Relational SQLite Schema

The local SQLite database enforces relational integrity and traceability across the 18 steps of furniture fabrication:

### 2.1 Table: `customers`
- `id` (TEXT PRIMARY KEY)
- `name` (TEXT NOT NULL)
- `phone` (TEXT NOT NULL)
- `city` (TEXT NOT NULL)
- `address` (TEXT)
- `customer_type` (TEXT: Retail, Showroom, Contractor, Wholesale)
- `created_at` (TEXT NOT NULL)

### 2.2 Table: `products`
- `id` (TEXT PRIMARY KEY)
- `sku` (TEXT UNIQUE NOT NULL)
- `name_ar` (TEXT NOT NULL)
- `name_en` (TEXT NOT NULL)
- `category` (TEXT: Bedrooms, Dining, Salons, Living, Kitchens, Hotel Contract)
- `wood_type` (TEXT: Beechwood/زان, Red Oak/أرو, Ash/موسكي, MDF, Pine)
- `dimensions` (TEXT: W x D x H in cm)
- `base_price` (REAL NOT NULL)
- `image_url` (TEXT)
- `created_at` (TEXT NOT NULL)

### 2.3 Table: `boms` (Bill of Materials Header)
- `id` (TEXT PRIMARY KEY)
- `product_id` (TEXT NOT NULL, FOREIGN KEY)
- `version` (TEXT NOT NULL)
- `total_estimated_cost` (REAL NOT NULL)
- `notes` (TEXT)
- `is_active` (INTEGER NOT NULL DEFAULT 1)

### 2.4 Table: `bom_items`
- `id` (TEXT PRIMARY KEY)
- `bom_id` (TEXT NOT NULL, FOREIGN KEY)
- `material_name_ar` (TEXT NOT NULL)
- `material_name_en` (TEXT NOT NULL)
- `unit` (TEXT NOT NULL: m3, sheet, meter, liter, set, kg)
- `standard_quantity` (REAL NOT NULL)
- `scrap_factor_percent` (REAL NOT NULL DEFAULT 0.0)
- `unit_cost` (REAL NOT NULL)
- `work_center` (TEXT NOT NULL)

### 2.5 Table: `raw_materials` (Inventory)
- `id` (TEXT PRIMARY KEY)
- `code` (TEXT UNIQUE NOT NULL)
- `name_ar` (TEXT NOT NULL)
- `name_en` (TEXT NOT NULL)
- `category` (TEXT: Timber, Boards, Finishes, Upholstery, Hardware)
- `unit` (TEXT NOT NULL)
- `current_stock` (REAL NOT NULL DEFAULT 0)
- `min_threshold` (REAL NOT NULL DEFAULT 0)
- `average_cost` (REAL NOT NULL DEFAULT 0)
- `updated_at` (TEXT NOT NULL)

### 2.6 Table: `sales_orders`
- `id` (TEXT PRIMARY KEY)
- `order_number` (TEXT UNIQUE NOT NULL)
- `customer_id` (TEXT NOT NULL, FOREIGN KEY)
- `total_amount` (REAL NOT NULL)
- `advance_payment` (REAL NOT NULL)
- `remaining_balance` (REAL NOT NULL)
- `status` (TEXT NOT NULL: Draft, Confirmed, InProduction, Ready, Delivered, Cancelled)
- `order_date` (TEXT NOT NULL)
- `promised_delivery_date` (TEXT NOT NULL)
- `notes` (TEXT)

### 2.7 Table: `order_items`
- `id` (TEXT PRIMARY KEY)
- `order_id` (TEXT NOT NULL, FOREIGN KEY)
- `product_id` (TEXT NOT NULL, FOREIGN KEY)
- `quantity` (INTEGER NOT NULL)
- `unit_price` (REAL NOT NULL)
- `customization_notes` (TEXT)

### 2.8 Table: `manufacturing_orders` (MO)
- `id` (TEXT PRIMARY KEY)
- `mo_number` (TEXT UNIQUE NOT NULL)
- `sales_order_id` (TEXT NOT NULL, FOREIGN KEY)
- `product_id` (TEXT NOT NULL, FOREIGN KEY)
- `bom_id` (TEXT NOT NULL, FOREIGN KEY)
- `quantity` (INTEGER NOT NULL)
- `status` (TEXT NOT NULL: Scheduled, InProgress, QualityInspection, Completed, Delayed)
- `start_date` (TEXT NOT NULL)
- `target_date` (TEXT NOT NULL)
- `actual_completion_date` (TEXT)
- `estimated_cost` (REAL NOT NULL)
- `actual_cost` (REAL NOT NULL DEFAULT 0.0)

### 2.9 Table: `work_orders` (Routing Steps per Work Center)
- `id` (TEXT PRIMARY KEY)
- `mo_id` (TEXT NOT NULL, FOREIGN KEY)
- `step_number` (INTEGER NOT NULL)
- `work_center` (TEXT NOT NULL: Carpentry, CNC, PrepSanding, Painting, Upholstery, Assembly)
- `assigned_artisan` (TEXT)
- `status` (TEXT NOT NULL: Pending, InProgress, Completed, ReworkRequired)
- `planned_hours` (REAL NOT NULL)
- `actual_hours` (REAL NOT NULL DEFAULT 0.0)
- `notes` (TEXT)

### 2.10 Table: `stock_moves`
- `id` (TEXT PRIMARY KEY)
- `material_id` (TEXT NOT NULL, FOREIGN KEY)
- `mo_id` (TEXT, FOREIGN KEY nullable)
- `move_type` (TEXT NOT NULL: InboundReceipt, IssueToProduction, ScrapLoss, InventoryAdjustment)
- `quantity` (REAL NOT NULL)
- `cost_per_unit` (REAL NOT NULL)
- `timestamp` (TEXT NOT NULL)
- `recorded_by` (TEXT NOT NULL)

### 2.11 Table: `quality_checks`
- `id` (TEXT PRIMARY KEY)
- `mo_id` (TEXT NOT NULL, FOREIGN KEY)
- `work_order_id` (TEXT, FOREIGN KEY nullable)
- `inspector_name` (TEXT NOT NULL)
- `result` (TEXT NOT NULL: Passed, Rework, Rejected)
- `defect_code` (TEXT)
- `notes` (TEXT)
- `timestamp` (TEXT NOT NULL)

### 2.12 Table: `cost_ledgers`
- `id` (TEXT PRIMARY KEY)
- `mo_id` (TEXT NOT NULL, FOREIGN KEY)
- `cost_category` (TEXT NOT NULL: RawMaterial, DirectLabor, MachineTime, IndirectOverhead)
- `amount` (REAL NOT NULL)
- `description` (TEXT)
- `timestamp` (TEXT NOT NULL)

---

## 3. Approved UI Theme & Ergonomics

| Design Token | Light Palette | Dark Palette |
| :--- | :--- | :--- |
| **Scaffold Background** | `#F8F5F0` (Warm Cream / Sand) | `#2A201B` (Deep Espresso Smoke) |
| **Card / Surface Background** | `#FFFFFF` (Pure Studio White) | `#3B2D25` (Dark Timber Walnut) |
| **Card Border** | `#E8E2D9` (Warm Greige) | `#4E3C32` (Muted Wood Line) |
| **Primary Action (Button)** | `#6E4F3E` (Rich Walnut Wood) | `#E5D3C1` (Golden Birch Cream) |
| **Button Text** | `#FFFFFF` (Pure White) | `#2A201B` (Deep Espresso) |
| **Text - Primary** | `#241E1A` (Espresso Black) | `#F9F5F0` (Ivory Linen) |
| **Text - Secondary** | `#756A63` (Earth Ash) | `#BBAFA6` (Soft Sand) |
| **Accent / Badge Container** | `#F0E5D8` (Sand Pill) | `#4E3C32` (Charcoal Walnut Pill) |
| **Accent / Badge Icon** | `#6E4F3E` (Walnut Icon) | `#E5D3C1` (Cream Icon) |

---

## 4. Operational Flow Lifecycle

```
[Customer Request / Showroom Visit]
             │
             ▼
[Sales Order (SO) Created & Advance Payment Recorded]
             │
             ▼
[Engineering BOM Verified (Wood Factor, Dimensions, Fabric)]
             │
             ▼
[Manufacturing Order (MO) Scheduled & Stock Issued]
             │
             ├─────────────────────────────────────────────────┐
             ▼                                                 ▼
[Shop Floor Routing Execution]                    [Raw Material Deductions]
   1. Carpentry (نجارة)                              • Beechwood Timber (م3)
   2. CNC & Shaping (قص وتفريغ)                      • MDF Sheet Panels
   3. Prep & Sanding (صنفرة وتجهيز)                  • Glue & Hardware
   4. Finishing & Lacquer (أستر / دهان)              • Paint & Sealers
   5. Upholstery (تنجيد)                             • Foam & Velvet
   6. Final Assembly (تجميع)
             │
             ▼
[Quality Inspection Checkpoint (Pass / Rework / Defect Code)]
             │
             ▼
[Cost Variance Ledger (Estimated BOM vs Actual Material & Labor)]
             │
             ▼
[Packaging & Barcode Dispatch -> Customer Delivery & POD]
```
