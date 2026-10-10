# FurniFlow AI (فورنيفلو للذكاء الصناعي)

> **Furniture Manufacturing & Operations Execution System (MES / ERP)**  
> Engineered specifically for furniture clusters in Egypt (Damietta & Mansoura) and custom-order furniture enterprises.

---

## 🛋️ Overview

FurniFlow AI is an industrial-grade mobile and desktop application built with Flutter, Clean Architecture, and SQLite persistence. It resolves the core operational bottlenecks of custom and batch furniture manufacturers:
- Multi-stage manufacturing order routing (Carpentry, CNC, Prep & Sanding, Painting, Upholstery, Assembly).
- Real-time order traceability from lead and quotation to delivery.
- Bill of Materials (BOM) management with timber wood loss factors (فاقد الخشب) and variant customizations.
- Warehouse raw materials tracking (Beechwood/زان, Red Oak/أرو, MDF, foam, fabrics, lacquers/أستر والكاكيه).
- Quality Control inspection checkpoints (Pass / Rework / Scrap tracking).
- Costing Ledger comparing Estimated BOM Cost vs Actual Material, Labor, and Overhead.
- AI Smart Operations: Timber nesting waste alerts, order bottleneck predictions, and dynamic cost forecasting.

---

## 🎨 Approved Visual Identity

FurniFlow AI incorporates the approved artisanal woodworking design language:
- **Light Theme**:
  - Background: `#F8F5F0` (Artisanal Parchment Sand)
  - Cards & Surfaces: `#FFFFFF` with warm `#E8E2D9` borders
  - Primary Action / Accent: `#654321` / `#6E4F3E` (Rich Walnut / Moroccan Leather)
  - Typography: Deep charcoal `#241E1A` and walnut muted `#756A63`
- **Dark Theme**:
  - Background: `#2A201B` (Deep Espresso Smoke)
  - Cards & Surfaces: `#3B2D25` (Dark Timber Walnut)
  - Primary Action / Accent: `#E5D3C1` (Warm Golden Birch Sand)
  - Typography: Crisp ivory `#F9F5F0` and muted beige `#BBAFA6`

---

## 🏛️ Clean Architecture & Core Modules

1. **Sales & CRM Module**: Customer database, Sales Orders (SO), advance payments, promised deadlines.
2. **Product & BOM Module**: Multi-level Bill of Materials with timber cubic meters ($m^3$), sheet boards, finish lacquers, and hardware fittings.
3. **MRP & Manufacturing Orders**: Work orders across 6 specialized work centers:
   - النجارة (Carpentry)
   - ماكينات الأخشاب والـ CNC (Machining & CNC)
   - التحضير والصنفرة (Prep & Sanding)
   - الدهان والتشطيب (Finishing & Painting)
   - التنجيد (Upholstery)
   - التجميع والتركيب (Final Assembly)
4. **Warehouse & Stock Ledger**: FIFO material tracking, minimum stock thresholds, stock issues tied strictly to MOs.
5. **Quality Control (QC)**: Checklists, defects logging, photographic notes, rework assignment.
6. **Costing & Profitability Engine**: Estimated vs Actual Cost variance with gross margin calculations.
7. **AI Industrial Intelligence**: Heuristic rules and smart operational insights for scrap reduction, bottleneck mitigation, and capacity planning.

---

## 🌍 Localization

- **Arabic (العربية)**: Default locale with native RTL layout and authentic Egyptian furniture industry terminology (شاسيه، قشرة، أسفنج، فاقد، أمر تشغيل، مقايسة).
- **English**: Full LTR localization for international operations and executive reporting.

---

## 🚀 Getting Started

```bash
# Get dependencies
flutter pub get

# Run static analysis
flutter analyze

# Run unit and integration tests
flutter test

# Run application
flutter run
```
