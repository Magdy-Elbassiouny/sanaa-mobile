import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:furniflow_ai/core/database/database_tables.dart';
import 'package:furniflow_ai/core/database/app_database.dart';
import 'package:furniflow_ai/domain/entities/money.dart';
import 'package:furniflow_ai/domain/entities/bom.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('Money Value Type — Arithmetic & Rounding', () {
    test('Stores integer piastres precisely (1 EGP = 100 piastres)', () {
      final m = Money.fromEgp(1250.75);
      expect(m.inPiastres, equals(125075));
      expect(m.inEgp, equals(1250.75));
    });

    test('Zero constructor', () {
      const zero = Money.zero;
      expect(zero.inPiastres, equals(0));
      expect(zero.inEgp, equals(0.0));
    });

    test('Addition and Subtraction without floating-point precision loss', () {
      final a = Money.fromEgp(0.1);
      final b = Money.fromEgp(0.2);
      final c = a + b;
      expect(c.inPiastres, equals(30));
      expect(c.inEgp, equals(0.3));

      final diff = c - a;
      expect(diff, equals(b));
      expect(-diff.inPiastres, equals(-20));
    });

    test('Multiply by quantity with explicit rounding', () {
      // 3 items at 33.33 EGP each (3333 piastres * 3 = 9999 piastres = 99.99 EGP)
      final unitPrice = Money.fromEgp(33.33);
      final total = unitPrice.multiplyByQuantity(3);
      expect(total.inPiastres, equals(9999));
      expect(total.inEgp, equals(99.99));

      // Fractional quantity e.g. 2.5 meters at 140 EGP/m
      final veneer = Money.fromEgp(140.0);
      final veneerCost = veneer.multiplyByQuantity(2.5);
      expect(veneerCost.inPiastres, equals(35000));
      expect(veneerCost.inEgp, equals(350.0));
    });

    test('Multiply by percentage with explicit rounding', () {
      // 14% tax on 150.50 EGP (15050 piastres * 14 / 100 = 2107 piastres = 21.07 EGP)
      final base = Money.fromEgp(150.50);
      final vat = base.multiplyByPercentage(14);
      expect(vat.inPiastres, equals(2107));
      expect(vat.inEgp, equals(21.07));

      // 7% scrap loss on 28500 EGP = 1995 EGP
      final beech = Money.fromEgp(28500.0);
      final scrapCost = beech.multiplyByPercentage(7);
      expect(scrapCost.inPiastres, equals(199500));
      expect(scrapCost.inEgp, equals(1995.0));
    });

    test('Comparisons and equality', () {
      final m100 = Money.fromEgp(100);
      final m200 = Money.fromEgp(200);
      final m100b = Money.fromPiastres(10000);

      expect(m100 == m100b, isTrue);
      expect(m100 < m200, isTrue);
      expect(m200 > m100, isTrue);
      expect(m100 <= m100b, isTrue);
      expect(m100.compareTo(m200), isNegative);
    });

    test('Formatting in Arabic and English locales', () {
      final m = Money.fromEgp(85000.0);
      final arFormat = m.format(isArabic: true);
      final enFormat = m.format(isArabic: false);

      expect(arFormat, contains('ج.م'));
      expect(enFormat, equals('85,000 EGP'));

      final withPiastres = Money.fromEgp(1250.50);
      expect(withPiastres.format(isArabic: false), equals('1,250.50 EGP'));
    });
  });

  group('BOM Calculations with Money & Scrap Factor', () {
    test('BomItem lineCost computes standard quantity + scrap factor correctly', () {
      // 0.85 m3 Beechwood at 28,500 EGP/m3 with 7% scrap factor
      // effective qty = 0.85 * 1.07 = 0.9095 m3
      // cost = 28,500 * 0.9095 = 25,920.75 EGP -> 2,592,075 piastres
      final item = BomItem(
        id: 'bi-test-01',
        bomId: 'bom-test',
        materialNameAr: 'خشب زان',
        materialNameEn: 'Beechwood',
        unit: 'm3',
        standardQuantity: 0.85,
        scrapFactorPercent: 7.0,
        unitCost: Money.fromEgp(28500.0),
        workCenter: 'carpentry',
      );

      final lineCost = item.lineCost;
      expect(lineCost.inPiastres, equals(2592075));
      expect(lineCost.inEgp, equals(25920.75));
    });

    test('BOM total sum aggregates line costs in piastres without precision drift', () {
      final items = [
        BomItem(
          id: '1',
          bomId: 'b',
          materialNameAr: 'خشب',
          materialNameEn: 'Wood',
          unit: 'm3',
          standardQuantity: 0.85,
          scrapFactorPercent: 7.0,
          unitCost: Money.fromEgp(28500.0),
          workCenter: 'carpentry',
        ), // 25,920.75 EGP
        BomItem(
          id: '2',
          bomId: 'b',
          materialNameAr: 'MDF',
          materialNameEn: 'MDF',
          unit: 'sheet',
          standardQuantity: 6.0,
          scrapFactorPercent: 5.0,
          unitCost: Money.fromEgp(920.0),
          workCenter: 'cncMachining',
        ), // 6 * 1.05 * 920 = 5,796.00 EGP
        BomItem(
          id: '3',
          bomId: 'b',
          materialNameAr: 'قشرة',
          materialNameEn: 'Veneer',
          unit: 'm2',
          standardQuantity: 32.0,
          scrapFactorPercent: 8.0,
          unitCost: Money.fromEgp(140.0),
          workCenter: 'prepSanding',
        ), // 32 * 1.08 * 140 = 4,838.40 EGP
      ];

      final totalBomCost =
          items.fold(Money.zero, (sum, item) => sum + item.lineCost);
      // 25920.75 + 5796.00 + 4838.40 = 36555.15 EGP = 3655515 piastres
      expect(totalBomCost.inPiastres, equals(3655515));
      expect(totalBomCost.inEgp, equals(36555.15));
    });
  });

  group('Database Migration — Version 1 to Version 2', () {
    test('Safely migrates REAL money values to INTEGER piastres', () async {
      final db = await openDatabase(
        inMemoryDatabasePath,
        version: 1,
        onCreate: (db, version) async {
          // Version 1 schema with REAL columns
          await db.execute('CREATE TABLE ${DatabaseTables.tableCustomers} (id TEXT PRIMARY KEY, name TEXT, phone TEXT, city TEXT, address TEXT, customer_type TEXT, created_at TEXT);');
          await db.execute('CREATE TABLE ${DatabaseTables.tableProducts} (id TEXT PRIMARY KEY, sku TEXT UNIQUE NOT NULL, name_ar TEXT, name_en TEXT, category TEXT, wood_type TEXT, dimensions TEXT, base_price REAL NOT NULL, image_url TEXT, created_at TEXT);');
          await db.execute('CREATE TABLE ${DatabaseTables.tableBoms} (id TEXT PRIMARY KEY, product_id TEXT, version TEXT, total_estimated_cost REAL NOT NULL, notes TEXT, is_active INTEGER);');
          await db.execute('CREATE TABLE ${DatabaseTables.tableBomItems} (id TEXT PRIMARY KEY, bom_id TEXT, material_name_ar TEXT, material_name_en TEXT, unit TEXT, standard_quantity REAL, scrap_factor_percent REAL, unit_cost REAL NOT NULL, work_center TEXT);');
          await db.execute('CREATE TABLE ${DatabaseTables.tableRawMaterials} (id TEXT PRIMARY KEY, code TEXT, name_ar TEXT, name_en TEXT, category TEXT, unit TEXT, current_stock REAL, min_threshold REAL, average_cost REAL NOT NULL, updated_at TEXT);');
          await db.execute('CREATE TABLE ${DatabaseTables.tableSalesOrders} (id TEXT PRIMARY KEY, order_number TEXT, customer_id TEXT, total_amount REAL NOT NULL, advance_payment REAL NOT NULL, remaining_balance REAL NOT NULL, status TEXT, order_date TEXT, promised_delivery_date TEXT, notes TEXT);');
          await db.execute('CREATE TABLE ${DatabaseTables.tableOrderItems} (id TEXT PRIMARY KEY, order_id TEXT, product_id TEXT, quantity INTEGER, unit_price REAL NOT NULL, customization_notes TEXT);');
          await db.execute('CREATE TABLE ${DatabaseTables.tableManufacturingOrders} (id TEXT PRIMARY KEY, mo_number TEXT, sales_order_id TEXT, product_id TEXT, bom_id TEXT, quantity INTEGER, status TEXT, start_date TEXT, target_date TEXT, actual_completion_date TEXT, estimated_cost REAL NOT NULL, actual_cost REAL NOT NULL);');
          await db.execute('CREATE TABLE ${DatabaseTables.tableWorkOrders} (id TEXT PRIMARY KEY, mo_id TEXT, step_number INTEGER, work_center TEXT, assigned_artisan TEXT, status TEXT, planned_hours REAL, actual_hours REAL, notes TEXT);');
          await db.execute('CREATE TABLE ${DatabaseTables.tableStockMoves} (id TEXT PRIMARY KEY, material_id TEXT, mo_id TEXT, move_type TEXT, quantity REAL, cost_per_unit REAL NOT NULL, timestamp TEXT, recorded_by TEXT);');
          await db.execute('CREATE TABLE ${DatabaseTables.tableQualityChecks} (id TEXT PRIMARY KEY, mo_id TEXT, work_order_id TEXT, inspector_name TEXT, result TEXT, defect_code TEXT, notes TEXT, timestamp TEXT);');
          await db.execute('CREATE TABLE ${DatabaseTables.tableCostLedgers} (id TEXT PRIMARY KEY, mo_id TEXT, cost_category TEXT, amount REAL NOT NULL, description TEXT, timestamp TEXT);');

          // Insert V1 REAL data
          await db.insert(DatabaseTables.tableProducts, {
            'id': 'p-v1',
            'sku': 'SKU-01',
            'name_ar': 'سرير',
            'name_en': 'Bed',
            'category': 'Bedrooms',
            'wood_type': 'Beech',
            'dimensions': '180x200',
            'base_price': 85000.50, // REAL with decimal
            'created_at': '2026-01-01',
          });
          await db.insert(DatabaseTables.tableSalesOrders, {
            'id': 'so-v1',
            'order_number': 'SO-001',
            'customer_id': 'c-01',
            'total_amount': 85000.50,
            'advance_payment': 40000.25,
            'remaining_balance': 45000.25,
            'status': 'confirmed',
            'order_date': '2026-01-01',
            'promised_delivery_date': '2026-02-01',
          });
        },
      );

      // Perform V2 migration
      await AppDatabase.instance.upgradeToVersion2(db);

      // Query and verify values are now converted to exact integer piastres
      final prodRows = await db.query(DatabaseTables.tableProducts);
      expect(prodRows.first['base_price'], equals(8500050)); // 85000.50 * 100

      final orderRows = await db.query(DatabaseTables.tableSalesOrders);
      expect(orderRows.first['total_amount'], equals(8500050));
      expect(orderRows.first['advance_payment'], equals(4000025));
      expect(orderRows.first['remaining_balance'], equals(4500025));

      await db.close();
    });
  });
}
