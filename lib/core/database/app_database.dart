import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'database_tables.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._internal();
  static Database? _database;

  AppDatabase._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Optional factory setter for unit tests
  void setDatabaseForTesting(Database db) {
    _database = db;
  }

  /// Wipes all workshop tables and re-seeds with realistic demo data relative to DateTime.now().
  /// Clearly intended for demo resets only.
  Future<void> resetAndSeedDemoData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.execute('PRAGMA foreign_keys = OFF');
      for (final table in DatabaseTables.allTables) {
        await txn.execute('DELETE FROM $table');
      }
      await txn.execute('PRAGMA foreign_keys = ON');
      await seedInitialFactoryData(txn, force: true);
    });
  }

  Future<Database> _initDatabase() async {
    // Enable FFI on desktop platforms (Windows, Linux, macOS)
    if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    String dbPath;
    if (kIsWeb) {
      dbPath = 'furniflow_factory.db';
    } else {
      final docDir = await getApplicationDocumentsDirectory();
      dbPath = p.join(docDir.path, 'furniflow_factory.db');
    }

    final db = await openDatabase(
      dbPath,
      version: 3,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await createTables(db);
        await seedInitialFactoryData(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await upgradeToVersion2(db);
        }
        if (oldVersion < 3) {
          await upgradeToVersion3(db);
        }
      },
    );
    // Ensure chat messages table exists if upgrading an existing db instance
    await db.execute(DatabaseTables.createChatMessagesSql);
    return db;
  }

  Future<void> upgradeToVersion2(Database db) async {
    // Safely migrate existing REAL values to INTEGER piastres (rounded)
    await db.execute(
      'UPDATE ${DatabaseTables.tableProducts} SET base_price = CAST(ROUND(base_price * 100) AS INTEGER)',
    );
    await db.execute(
      'UPDATE ${DatabaseTables.tableBoms} SET total_estimated_cost = CAST(ROUND(total_estimated_cost * 100) AS INTEGER)',
    );
    await db.execute(
      'UPDATE ${DatabaseTables.tableBomItems} SET unit_cost = CAST(ROUND(unit_cost * 100) AS INTEGER)',
    );
    await db.execute(
      'UPDATE ${DatabaseTables.tableRawMaterials} SET average_cost = CAST(ROUND(average_cost * 100) AS INTEGER)',
    );
    await db.execute(
      'UPDATE ${DatabaseTables.tableSalesOrders} SET '
      'total_amount = CAST(ROUND(total_amount * 100) AS INTEGER), '
      'advance_payment = CAST(ROUND(advance_payment * 100) AS INTEGER), '
      'remaining_balance = CAST(ROUND(remaining_balance * 100) AS INTEGER)',
    );
    await db.execute(
      'UPDATE ${DatabaseTables.tableOrderItems} SET unit_price = CAST(ROUND(unit_price * 100) AS INTEGER)',
    );
    await db.execute(
      'UPDATE ${DatabaseTables.tableManufacturingOrders} SET '
      'estimated_cost = CAST(ROUND(estimated_cost * 100) AS INTEGER), '
      'actual_cost = CAST(ROUND(actual_cost * 100) AS INTEGER)',
    );
    await db.execute(
      'UPDATE ${DatabaseTables.tableStockMoves} SET cost_per_unit = CAST(ROUND(cost_per_unit * 100) AS INTEGER)',
    );
    await db.execute(
      'UPDATE ${DatabaseTables.tableCostLedgers} SET amount = CAST(ROUND(amount * 100) AS INTEGER)',
    );
  }

  Future<void> createTables(Database db) async {
    await db.execute(DatabaseTables.createCustomersSql);
    await db.execute(DatabaseTables.createProductsSql);
    await db.execute(DatabaseTables.createBomsSql);
    await db.execute(DatabaseTables.createBomItemsSql);
    await db.execute(DatabaseTables.createRawMaterialsSql);
    await db.execute(DatabaseTables.createSalesOrdersSql);
    await db.execute(DatabaseTables.createOrderItemsSql);
    await db.execute(DatabaseTables.createManufacturingOrdersSql);
    await db.execute(DatabaseTables.createWorkOrdersSql);
    await db.execute(DatabaseTables.createStockMovesSql);
    await db.execute(DatabaseTables.createQualityChecksSql);
    await db.execute(DatabaseTables.createCostLedgersSql);
    await db.execute(DatabaseTables.createChatMessagesSql);
    await db.execute(DatabaseTables.createOrderItemSpecsSql);
    await db.execute(DatabaseTables.createOrderBomsSql);
    await db.execute(DatabaseTables.createOrderBomItemsSql);
    await db.execute(DatabaseTables.createStockReservationsSql);
    await db.execute(DatabaseTables.createPulseAlertsSql);
    await db.execute(DatabaseTables.createSuppliersSql);
    await db.execute(DatabaseTables.createPurchaseRequestsSql);
    await db.execute(DatabaseTables.createPurchaseRequestItemsSql);
    await db.execute(DatabaseTables.createApprovalsSql);
    await db.execute(DatabaseTables.createAuditLogSql);
  }

  Future<void> upgradeToVersion3(Database db) async {
    // 1. Create all Step 4 Order Journey tables
    await db.execute(DatabaseTables.createOrderItemSpecsSql);
    await db.execute(DatabaseTables.createOrderBomsSql);
    await db.execute(DatabaseTables.createOrderBomItemsSql);
    await db.execute(DatabaseTables.createStockReservationsSql);
    await db.execute(DatabaseTables.createPulseAlertsSql);
    await db.execute(DatabaseTables.createSuppliersSql);
    await db.execute(DatabaseTables.createPurchaseRequestsSql);
    await db.execute(DatabaseTables.createPurchaseRequestItemsSql);
    await db.execute(DatabaseTables.createApprovalsSql);
    await db.execute(DatabaseTables.createAuditLogSql);

    // 2. Task 0: Migrate any legacy stored 'delayed' statuses to their real statuses
    await db.execute(
      "UPDATE ${DatabaseTables.tableManufacturingOrders} SET status = 'inProgress' WHERE status = 'delayed'",
    );
    await db.execute(
      "UPDATE ${DatabaseTables.tableSalesOrders} SET status = 'inProduction' WHERE status = 'delayed'",
    );

    // 3. Seed suppliers if empty
    await _seedSuppliers(db);
  }

  Future<void> _seedSuppliers(DatabaseExecutor db) async {
    final existing = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseTables.tableSuppliers}',
    );
    final count = existing.isNotEmpty ? (existing.first['count'] as int? ?? 0) : 0;
    if (count > 0) return;

    final now = DateTime.now().toIso8601String();
    final suppliers = [
      {
        'id': 'sup-001',
        'name': 'Damietta Steamed Beech & Timber Import Co.',
        'name_ar': 'الشركة الدولية لتجارة واستيراد الأخشاب - دمياط',
        'contact_person': 'حاج محمود السنباطي',
        'phone': '01001234567',
        'email': 'sunbati.timber@damiettawood.com',
        'address': 'شطا - مجمع مخازن الأخشاب، دمياط',
        'materials_supplied': 'خشب زان روماني، خشب أرو يوغوسلافي',
        'rating': 4.9,
        'created_at': now,
      },
      {
        'id': 'sup-002',
        'name': 'Delta Board & Veneer Trading',
        'name_ar': 'شركة الدلتا للألواح والمسطحات وقشرة الخشب',
        'contact_person': 'أ / حسام الدسوقي',
        'phone': '01123456789',
        'email': 'desouky.panels@deltawood.eg',
        'address': 'طريق دمياط / بورسعيد السريع، أمام مدينة الأثاث',
        'materials_supplied': 'ألواح MDF تايلاندي 18مم، قشرة أرو طبيعي',
        'rating': 4.7,
        'created_at': now,
      },
      {
        'id': 'sup-003',
        'name': 'El-Nile Velvet & Upholstery Fabrics',
        'name_ar': 'مؤسسة النيل لأقمشة التنجيد والمخمل الفاخر',
        'contact_person': 'أ / طارق رضوان',
        'phone': '01234567890',
        'email': 'radwan.fabrics@niletextile.com',
        'address': 'شارع الجلاء، ميدان الساعة، دمياط',
        'materials_supplied': 'قماش تنجيد مخمل، إسفنج كثافة عالية',
        'rating': 4.8,
        'created_at': now,
      },
      {
        'id': 'sup-004',
        'name': 'Al-Ahram Architectural Fittings & Blum Hardware',
        'name_ar': 'الأهرام للإكسسوارات والسكك الهيدروليكية',
        'contact_person': 'م / شريف المنشاوي',
        'phone': '01509876543',
        'email': 'minshawy.fittings@ahramhardware.eg',
        'address': 'المنطقة الصناعية، هنجر 7، مدينة دمياط للأثاث',
        'materials_supplied': 'مفصلات وسكك إدراج بلوم هيدروليك، مقابض نحاس أنتيك',
        'rating': 4.9,
        'created_at': now,
      },
    ];

    for (final s in suppliers) {
      await db.insert(DatabaseTables.tableSuppliers, s);
    }
  }

  Future<void> seedInitialFactoryData(DatabaseExecutor db, {bool force = false}) async {
    // Idempotency guard: seed only on a fresh database unless forced
    if (!force) {
      final existingCountResult = await db.rawQuery(
        'SELECT COUNT(*) as count FROM ${DatabaseTables.tableSalesOrders}',
      );
      final count = existingCountResult.isNotEmpty
          ? (existingCountResult.first['count'] as int? ?? 0)
          : 0;
      if (count > 0) return;
    }

    int p(num egp) => (egp * 100).round();
    final now = DateTime.now();
    String d(DateTime dt) => dt.toIso8601String();
    DateTime daysAgo(int days, [int hours = 0]) =>
        now.subtract(Duration(days: days, hours: hours));
    DateTime daysFromNow(int days, [int hours = 0]) =>
        now.add(Duration(days: days, hours: hours));

    // 1. Raw Materials (8 materials)
    // Stock is mathematically consistent: stock = Sum(inbound) - Sum(issues + scrap)
    final rawMaterials = [
      {
        'id': 'mat-001',
        'code': 'TIM-BEECH-01',
        'name_ar': 'خشب زان روماني مجفف',
        'name_en': 'Romanian Steamed Beechwood',
        'category': 'Timber',
        'unit': 'متر مكعب (m3)',
        'current_stock': 24.3,
        'min_threshold': 8.0,
        'average_cost': p(28500.0),
        'updated_at': d(daysAgo(1)),
      },
      {
        'id': 'mat-002',
        'code': 'TIM-OAK-01',
        'name_ar': 'خشب أرو يوغوسلافي طبيعي',
        'name_en': 'Yugoslavian White Oak',
        'category': 'Timber',
        'unit': 'متر مكعب (m3)',
        'current_stock': 12.0,
        'min_threshold': 5.0,
        'average_cost': p(48000.0),
        'updated_at': d(daysAgo(1)),
      },
      {
        'id': 'mat-003',
        'code': 'BRD-MDF-18',
        'name_ar': 'ألواح MDF تايلاندي 18مم',
        'name_en': 'Thai MDF Boards 18mm',
        'category': 'Boards',
        'unit': 'لوح (Sheet)',
        'current_stock': 189.0,
        'min_threshold': 50.0,
        'average_cost': p(920.0),
        'updated_at': d(daysAgo(1)),
      },
      {
        'id': 'mat-004',
        'code': 'VNR-OAK-06',
        'name_ar': 'قشرة خشب أرو طبيعي 0.6مم',
        'name_en': 'Natural Oak Wood Veneer',
        'category': 'Veneer',
        'unit': 'متر مربع (m2)',
        'current_stock': 618.0,
        'min_threshold': 150.0,
        'average_cost': p(140.0),
        'updated_at': d(daysAgo(1)),
      },
      {
        'id': 'mat-005',
        'code': 'UPH-FOAM-33',
        'name_ar': 'إسفنج مضغوط كثافة 33',
        'name_en': 'High-Density Foam D33',
        'category': 'Upholstery',
        'unit': 'متر مكعب (m3)',
        'current_stock': 5.3, // <= 6.0 (Low Stock Alert)
        'min_threshold': 6.0,
        'average_cost': p(5800.0),
        'updated_at': d(daysAgo(1)),
      },
      {
        'id': 'mat-006',
        'code': 'UPH-VEL-TURK',
        'name_ar': 'أقمشة تنجيد قطيفة تركي مقاوم للبقع',
        'name_en': 'Stain-Resistant Velvet Fabric',
        'category': 'Upholstery',
        'unit': 'متر طولي (m)',
        'current_stock': 316.0,
        'min_threshold': 80.0,
        'average_cost': p(260.0),
        'updated_at': d(daysAgo(1)),
      },
      {
        'id': 'mat-007',
        'code': 'PNT-LACK-POLY',
        'name_ar': 'دهان بولي يوريثان + ورنيش أستر إيطالي',
        'name_en': 'Italian Polyurethane & Lacquer',
        'category': 'Finishes',
        'unit': 'لتر (L)',
        'current_stock': 38.0,
        'min_threshold': 30.0,
        'average_cost': p(380.0),
        'updated_at': d(daysAgo(1)),
      },
      {
        'id': 'mat-008',
        'code': 'HRD-BLUM-01',
        'name_ar': 'مفصلات وسكك إدراج بلوم هيدروليك',
        'name_en': 'Soft-Close Concealed Hinges & Slides',
        'category': 'Hardware',
        'unit': 'طقم (Set)',
        'current_stock': 52.0, // <= 60.0 (Low Stock Alert)
        'min_threshold': 60.0,
        'average_cost': p(350.0),
        'updated_at': d(daysAgo(1)),
      },
    ];

    for (final mat in rawMaterials) {
      await db.insert(DatabaseTables.tableRawMaterials, mat);
    }

    // 2. Customers (8 customers across Damietta, Mansoura, New Damietta, Cairo, Gamasa, Tanta)
    final customers = [
      {
        'id': 'cust-001',
        'name': 'معرض روتانا للأثاث الفاخر - شطا',
        'phone': '01009876543',
        'city': 'دمياط (مدينة دمياط للأثاث - شطا)',
        'address': 'هنجر 12، مجمع معارض شطا',
        'customer_type': 'Showroom',
        'created_at': d(daysAgo(60)),
      },
      {
        'id': 'cust-002',
        'name': 'شركة الأندلس للتجهيزات الفندقية',
        'phone': '01223456789',
        'city': 'المنصورة',
        'address': 'شارع المشاية السفلية، أمام جزيرة الورد',
        'customer_type': 'Contractor',
        'created_at': d(daysAgo(55)),
      },
      {
        'id': 'cust-003',
        'name': 'مجموعة قصر الدشاش للتصدير',
        'phone': '01112223344',
        'city': 'دمياط الجديدة',
        'address': 'المنطقة الصناعية الثانية، بلوك 14',
        'customer_type': 'Wholesale',
        'created_at': d(daysAgo(50)),
      },
      {
        'id': 'cust-004',
        'name': 'المهندس كريم التميمي (فيلا التجمع)',
        'phone': '01055566778',
        'city': 'القاهرة',
        'address': 'حي النرجس، التجمع الخامس، فيلا 24',
        'customer_type': 'Retail',
        'created_at': d(daysAgo(45)),
      },
      {
        'id': 'cust-005',
        'name': 'فيلا د. طارق عبد الرحمن',
        'phone': '01099887766',
        'city': 'المنصورة',
        'address': 'حي توريل، شارع سعد زغلول',
        'customer_type': 'Retail',
        'created_at': d(daysAgo(40)),
      },
      {
        'id': 'cust-006',
        'name': 'منتجع وقرية النورس السياحية',
        'phone': '01287654321',
        'city': 'جمصة (الدقهلية)',
        'address': 'شاطئ الكرنك، منطقة الفنادق',
        'customer_type': 'Commercial',
        'created_at': d(daysAgo(35)),
      },
      {
        'id': 'cust-007',
        'name': 'معرض الموبيليا الحديثة',
        'phone': '01144332211',
        'city': 'دمياط',
        'address': 'شارع عبد الرحيم نافع، تقاطع الجلاء',
        'customer_type': 'Showroom',
        'created_at': d(daysAgo(30)),
      },
      {
        'id': 'cust-008',
        'name': 'مكتب الأركان للتصميم والديكور',
        'phone': '01033221144',
        'city': 'طنطا',
        'address': 'شارع الجيش، برج الأطباء',
        'customer_type': 'Designer',
        'created_at': d(daysAgo(25)),
      },
    ];

    for (final cust in customers) {
      await db.insert(DatabaseTables.tableCustomers, cust);
    }

    // 3. Products (5 standard models)
    final products = [
      {
        'id': 'prod-001',
        'sku': 'FURN-BED-001',
        'name_ar':
            'غرفة نوم ماستر كلاسيك رويال (سرير + دولاب 6 ضلفة + 2 كومود + تسريحة)',
        'name_en': 'Master Bedroom Royal Classic Set',
        'category': 'Bedrooms',
        'wood_type': 'خشب زان أحمر + قشرة أرو',
        'dimensions': 'دولاب: 280x65x230 سم / سرير: 180x200 سم',
        'base_price': p(85000.0),
        'image_url': 'assets/images/bedroom_classic.jpg',
        'created_at': d(daysAgo(90)),
      },
      {
        'id': 'prod-002',
        'sku': 'FURN-DIN-002',
        'name_ar': 'غرفة سفرة نيوكلاسيك 8 كراسي + بوفيه رخام كرارا',
        'name_en': 'Neo-Classic Dining Set 8 Chairs + Marble Buffet',
        'category': 'Dining',
        'wood_type': 'زان مبخر روماني',
        'dimensions': 'سفرة: 240x110x78 سم / بوفيه: 220x55x95 سم',
        'base_price': p(72000.0),
        'image_url': 'assets/images/dining_set.jpg',
        'created_at': d(daysAgo(90)),
      },
      {
        'id': 'prod-003',
        'sku': 'FURN-SAL-003',
        'name_ar':
            'صالون مودرن دمياطي فاخر 5 قطع (كنبة ثلاثية + ثنائية + 2 فوتيه + ترابيزة)',
        'name_en': 'Luxury Modern Salon 5 Pieces Set',
        'category': 'Salons',
        'wood_type': 'شاسيه خشب زان مجفف',
        'dimensions': 'كنبة 3: 230x95 سم / فوتيه: 90x85 سم',
        'base_price': p(58000.0),
        'image_url': 'assets/images/salon_set.jpg',
        'created_at': d(daysAgo(90)),
      },
      {
        'id': 'prod-004',
        'sku': 'FURN-LIV-004',
        'name_ar': 'ركنة ليفنج كورنر أمريكان بشكل L مع سحارة وميكانيزم سرير',
        'name_en': 'L-Shaped Modern Living Corner with Storage Bed',
        'category': 'Living',
        'wood_type': 'زان أحمر + كونتر',
        'dimensions': '320x240x85 سم',
        'base_price': p(42000.0),
        'image_url': 'assets/images/living_corner.jpg',
        'created_at': d(daysAgo(90)),
      },
      {
        'id': 'prod-005',
        'sku': 'FURN-KIT-005',
        'name_ar': 'مطبخ أكريليك تركي خشب كونتر جودوود مقاوم للرطوبة',
        'name_en': 'Premium Acrylic Waterproof Kitchen Modules',
        'category': 'Kitchens',
        'wood_type': 'كونتر طبقات + أكريليك',
        'dimensions': 'حسب مقاسات المعاينة (وحدات علوية وسفلية)',
        'base_price': p(65000.0),
        'image_url': 'assets/images/kitchen_acrylic.jpg',
        'created_at': d(daysAgo(90)),
      },
    ];

    for (final prod in products) {
      await db.insert(DatabaseTables.tableProducts, prod);
    }

    // 4. BOMs for all products
    final boms = [
      {
        'id': 'bom-001',
        'product_id': 'prod-001',
        'version': 'v3.2',
        'total_estimated_cost': p(46800.0),
        'notes': 'معيار دمياط لغرفة النوم الكلاسيكية: فاقد خشب 7%، فاقد قشرة 8%',
        'is_active': 1,
      },
      {
        'id': 'bom-002',
        'product_id': 'prod-002',
        'version': 'v2.1',
        'total_estimated_cost': p(39600.0),
        'notes': 'سفرة 8 كراسي وبوفيه: فاقد زان 7%، فاقد رخام ودهان 5%',
        'is_active': 1,
      },
      {
        'id': 'bom-003',
        'product_id': 'prod-003',
        'version': 'v2.0',
        'total_estimated_cost': p(31900.0),
        'notes': 'صالون 5 قطع: شاسيه زان ثقيل، قماش قطيفة تركي، إسفنج 33',
        'is_active': 1,
      },
      {
        'id': 'bom-004',
        'product_id': 'prod-004',
        'version': 'v1.5',
        'total_estimated_cost': p(23100.0),
        'notes': 'ركنة L مع ميكانيزم سرير تركي وسحارة تخزين هيدروليك',
        'is_active': 1,
      },
      {
        'id': 'bom-005',
        'product_id': 'prod-005',
        'version': 'v2.0',
        'total_estimated_cost': p(35750.0),
        'notes': 'مطبخ أكريليك مقاوم للماء، مفصلات وسكك بلوم هيدروليك',
        'is_active': 1,
      },
    ];

    for (final bom in boms) {
      await db.insert(DatabaseTables.tableBoms, bom);
    }

    // BOM Items for Product 1 (Bedroom)
    final bomItems = [
      {
        'id': 'bi-001',
        'bom_id': 'bom-001',
        'material_name_ar': 'خشب زان روماني مجفف للشاسيه والهياكل',
        'material_name_en': 'Romanian Beechwood Structure',
        'unit': 'متر مكعب (m3)',
        'standard_quantity': 0.85,
        'scrap_factor_percent': 7.0,
        'unit_cost': p(28500.0),
        'work_center': 'carpentry',
      },
      {
        'id': 'bi-002',
        'bom_id': 'bom-001',
        'material_name_ar': 'ألواح MDF تايلاندي للقواطع والضلف',
        'material_name_en': 'Thai MDF Panels 18mm',
        'unit': 'لوح (Sheet)',
        'standard_quantity': 6.0,
        'scrap_factor_percent': 5.0,
        'unit_cost': p(920.0),
        'work_center': 'cncMachining',
      },
      {
        'id': 'bi-003',
        'bom_id': 'bom-001',
        'material_name_ar': 'قشرة خشب أرو طبيعي للكسوة الخارجية',
        'material_name_en': 'Natural Oak Veneer Overlay',
        'unit': 'متر مربع (m2)',
        'standard_quantity': 32.0,
        'scrap_factor_percent': 8.0,
        'unit_cost': p(140.0),
        'work_center': 'prepSanding',
      },
      {
        'id': 'bi-004',
        'bom_id': 'bom-001',
        'material_name_ar': 'دهانات بولي يوريثان وأستر إيطالي جوز طبيعي',
        'material_name_en': 'Italian Walnut Lacquer Finish',
        'unit': 'لتر (L)',
        'standard_quantity': 18.0,
        'scrap_factor_percent': 6.0,
        'unit_cost': p(380.0),
        'work_center': 'paintingFinishing',
      },
      {
        'id': 'bi-005',
        'bom_id': 'bom-001',
        'material_name_ar': 'تنجيد كابوتينيه رأس السرير (إسفنج 33 + قماش)',
        'material_name_en': 'Headboard Tufted Foam & Fabric',
        'unit': 'طقم (Set)',
        'standard_quantity': 1.0,
        'scrap_factor_percent': 3.0,
        'unit_cost': p(3500.0),
        'work_center': 'upholstery',
      },
      {
        'id': 'bi-006',
        'bom_id': 'bom-001',
        'material_name_ar': 'إكسسوارات بلوم ومقابض نحاس أنتيك',
        'material_name_en': 'Antique Brass Handles & Soft Slides',
        'unit': 'طقم (Set)',
        'standard_quantity': 1.0,
        'scrap_factor_percent': 0.0,
        'unit_cost': p(2400.0),
        'work_center': 'assembly',
      },
    ];

    for (final bi in bomItems) {
      await db.insert(DatabaseTables.tableBomItems, bi);
    }

    // 5. Sales Orders: 18 realistic orders across all 6 statuses
    // Breakdown: 1 draft, 2 confirmed, 6 inProduction, 4 readyForDelivery, 4 delivered, 1 cancelled = 18 total.
    // 1 order is overdue (so-09 promised date was 2026-10-20), triggering the delayed-order dashboard alert!
    final salesOrders = [
      // 1 Draft
      {
        'id': 'so-01',
        'order_number': 'SO-2026-0101',
        'customer_id': 'cust-005',
        'total_amount': p(72000.0),
        'advance_payment': p(0.0),
        'remaining_balance': p(72000.0),
        'status': 'draft',
        'order_date': d(daysAgo(2, 4)),
        'promised_delivery_date': d(daysFromNow(40)),
        'notes': 'مقايسة مبدئية لغرفة سفرة نيوكلاسيك لفيلا توريل بالمنصورة.',
      },
      // 2 Confirmed
      {
        'id': 'so-02',
        'order_number': 'SO-2026-0102',
        'customer_id': 'cust-008',
        'total_amount': p(85000.0),
        'advance_payment': p(40000.0),
        'remaining_balance': p(45000.0),
        'status': 'confirmed',
        'order_date': d(daysAgo(4, 2)),
        'promised_delivery_date': d(daysFromNow(30)),
        'notes': 'غرفة نوم ماستر كلاسيك لمشروع فيلا بطنطا، تم استلام العربون.',
      },
      {
        'id': 'so-03',
        'order_number': 'SO-2026-0103',
        'customer_id': 'cust-007',
        'total_amount': p(84000.0),
        'advance_payment': p(40000.0),
        'remaining_balance': p(44000.0),
        'status': 'confirmed',
        'order_date': d(daysAgo(3, 5)),
        'promised_delivery_date': d(daysFromNow(28)),
        'notes': 'ركنتان مودرن لمعرض الموبيليا بدمياط، جاري تجهيز الرسومات التنفيذية.',
      },
      // 6 In Production
      {
        'id': 'so-04',
        'order_number': 'SO-2026-0104',
        'customer_id': 'cust-001',
        'total_amount': p(170000.0),
        'advance_payment': p(80000.0),
        'remaining_balance': p(90000.0),
        'status': 'inProduction',
        'order_date': d(daysAgo(15, 2)),
        'promised_delivery_date': d(daysFromNow(6)),
        'notes': 'غرفتان نوم ماستر لمعرض شطا، دهان أستر بندقي فاخر.',
      },
      {
        'id': 'so-05',
        'order_number': 'SO-2026-0105',
        'customer_id': 'cust-002',
        'total_amount': p(216000.0),
        'advance_payment': p(100000.0),
        'remaining_balance': p(116000.0),
        'status': 'inProduction',
        'order_date': d(daysAgo(12, 1)),
        'promised_delivery_date': d(daysFromNow(10)),
        'notes': '3 غرف سفرة نيوكلاسيك لفندق بالمنصورة مع شحن وتركيب بالموقع.',
      },
      {
        'id': 'so-06',
        'order_number': 'SO-2026-0106',
        'customer_id': 'cust-003',
        'total_amount': p(116000.0),
        'advance_payment': p(60000.0),
        'remaining_balance': p(56000.0),
        'status': 'inProduction',
        'order_date': d(daysAgo(10, 4)),
        'promised_delivery_date': d(daysFromNow(12)),
        'notes': 'صالونان مودرن دمياطي قماش قطيفة رمادي بيترولي لتصدير الخليج.',
      },
      {
        'id': 'so-07',
        'order_number': 'SO-2026-0107',
        'customer_id': 'cust-004',
        'total_amount': p(42000.0),
        'advance_payment': p(25000.0),
        'remaining_balance': p(17000.0),
        'status': 'inProduction',
        'order_date': d(daysAgo(8, 3)),
        'promised_delivery_date': d(daysFromNow(16)),
        'notes': 'ركنة ليفنج كورنر أمريكان ميكانيزم تركي لفيلا التجمع.',
      },
      {
        'id': 'so-08',
        'order_number': 'SO-2026-0108',
        'customer_id': 'cust-006',
        'total_amount': p(65000.0),
        'advance_payment': p(35000.0),
        'remaining_balance': p(30000.0),
        'status': 'inProduction',
        'order_date': d(daysAgo(6, 6)),
        'promised_delivery_date': d(daysFromNow(19)),
        'notes': 'مطبخ أكريليك متكامل لمطعم منتجع النورس بجمصة.',
      },
      {
        'id': 'so-09',
        'order_number': 'SO-2026-0109',
        'customer_id': 'cust-001',
        'total_amount': p(85000.0),
        'advance_payment': p(45000.0),
        'remaining_balance': p(40000.0),
        'status': 'inProduction',
        'order_date': d(daysAgo(22, 2)),
        'promised_delivery_date': d(daysAgo(3, 1)), // OVERDUE (Delayed)
        'notes': 'غرفة نوم ماستر متأخرة بسبب إعادة كبس القشرة بمرحلة الصنفرة.',
      },
      // 4 Ready for Delivery
      {
        'id': 'so-10',
        'order_number': 'SO-2026-0110',
        'customer_id': 'cust-004',
        'total_amount': p(85000.0),
        'advance_payment': p(50000.0),
        'remaining_balance': p(35000.0),
        'status': 'readyForDelivery',
        'order_date': d(daysAgo(25, 2)),
        'promised_delivery_date': d(daysFromNow(2)),
        'notes': 'غرفة نوم كاملة اجتازت فحص الجودة ومغلفة بكرتون مقوى وفوم.',
      },
      {
        'id': 'so-11',
        'order_number': 'SO-2026-0111',
        'customer_id': 'cust-005',
        'total_amount': p(58000.0),
        'advance_payment': p(40000.0),
        'remaining_balance': p(18000.0),
        'status': 'readyForDelivery',
        'order_date': d(daysAgo(24, 3)),
        'promised_delivery_date': d(daysFromNow(3)),
        'notes': 'صالون مودرن جاهز بالهنجر في انتظار سيارة النقل للمنصورة.',
      },
      {
        'id': 'so-12',
        'order_number': 'SO-2026-0112',
        'customer_id': 'cust-002',
        'total_amount': p(144000.0),
        'advance_payment': p(100000.0),
        'remaining_balance': p(44000.0),
        'status': 'readyForDelivery',
        'order_date': d(daysAgo(22, 5)),
        'promised_delivery_date': d(daysFromNow(4)),
        'notes': 'غرفتا سفرة فندقية جاهزة بمستودع شطا للتسليم الميداني.',
      },
      {
        'id': 'so-13',
        'order_number': 'SO-2026-0113',
        'customer_id': 'cust-007',
        'total_amount': p(65000.0),
        'advance_payment': p(50000.0),
        'remaining_balance': p(15000.0),
        'status': 'readyForDelivery',
        'order_date': d(daysAgo(20, 1)),
        'promised_delivery_date': d(daysFromNow(5)),
        'notes': 'وحدات مطبخ أكريليك جاهزة بالكرتون للمعاينة والتحميل.',
      },
      // 4 Delivered
      {
        'id': 'so-14',
        'order_number': 'SO-2026-0114',
        'customer_id': 'cust-003',
        'total_amount': p(232000.0),
        'advance_payment': p(232000.0),
        'remaining_balance': p(0.0),
        'status': 'delivered',
        'order_date': d(daysAgo(50, 4)),
        'promised_delivery_date': d(daysAgo(22, 2)),
        'notes': '4 صالونات مودرن شُحنت لميناء دمياط مع إذن الاستلام ومحضر الفحص.',
      },
      {
        'id': 'so-15',
        'order_number': 'SO-2026-0115',
        'customer_id': 'cust-001',
        'total_amount': p(170000.0),
        'advance_payment': p(170000.0),
        'remaining_balance': p(0.0),
        'status': 'delivered',
        'order_date': d(daysAgo(45, 1)),
        'promised_delivery_date': d(daysAgo(18, 3)),
        'notes': 'غرفتان نوم كلاسيك سلمت لمعرض شطا مع شهادة الضمان.',
      },
      {
        'id': 'so-16',
        'order_number': 'SO-2026-0116',
        'customer_id': 'cust-004',
        'total_amount': p(72000.0),
        'advance_payment': p(72000.0),
        'remaining_balance': p(0.0),
        'status': 'delivered',
        'order_date': d(daysAgo(40, 2)),
        'promised_delivery_date': d(daysAgo(15, 1)),
        'notes': 'سفرة كاملة مع 8 كراسي تم تركيبها بفيلا التجمع الخامس بنجاح.',
      },
      {
        'id': 'so-17',
        'order_number': 'SO-2026-0117',
        'customer_id': 'cust-006',
        'total_amount': p(84000.0),
        'advance_payment': p(84000.0),
        'remaining_balance': p(0.0),
        'status': 'delivered',
        'order_date': d(daysAgo(35, 3)),
        'promised_delivery_date': d(daysAgo(10, 2)),
        'notes': 'ركنتان ليفنج سلمت لشاليهات قرية النورس بجمصة وتم السداد بالكامل.',
      },
      // 1 Cancelled
      {
        'id': 'so-18',
        'order_number': 'SO-2026-0118',
        'customer_id': 'cust-005',
        'total_amount': p(85000.0),
        'advance_payment': p(0.0),
        'remaining_balance': p(85000.0),
        'status': 'cancelled',
        'order_date': d(daysAgo(30, 2)),
        'promised_delivery_date': d(daysAgo(5, 4)),
        'notes': 'تم إلغاء الطلب بناءً على رغبة العميل قبل بدء النجارة.',
      },
    ];

    for (final ord in salesOrders) {
      await db.insert(DatabaseTables.tableSalesOrders, ord);
    }

    // Order Items for all 18 sales orders (FKs point to sales_orders and products)
    final orderItems = [
      {'id': 'oi-01', 'order_id': 'so-01', 'product_id': 'prod-002', 'quantity': 1, 'unit_price': p(72000.0), 'customization_notes': 'بوفيه رخام كرارا إيطالي'},
      {'id': 'oi-02', 'order_id': 'so-02', 'product_id': 'prod-001', 'quantity': 1, 'unit_price': p(85000.0), 'customization_notes': 'دهان أستر بني جوزي نصف لامع'},
      {'id': 'oi-03', 'order_id': 'so-03', 'product_id': 'prod-004', 'quantity': 2, 'unit_price': p(42000.0), 'customization_notes': 'قماش قطيفة كافيه مقاوم للماء'},
      {'id': 'oi-04', 'order_id': 'so-04', 'product_id': 'prod-001', 'quantity': 2, 'unit_price': p(85000.0), 'customization_notes': 'قشرة أرو مفرودة بدقة'},
      {'id': 'oi-05', 'order_id': 'so-05', 'product_id': 'prod-002', 'quantity': 3, 'unit_price': p(72000.0), 'customization_notes': 'تنجيد جلد مقلوب زيتي'},
      {'id': 'oi-06', 'order_id': 'so-06', 'product_id': 'prod-003', 'quantity': 2, 'unit_price': p(58000.0), 'customization_notes': 'قماش قطيفة بيترولي وأرجل خشب زان مجفف'},
      {'id': 'oi-07', 'order_id': 'so-07', 'product_id': 'prod-004', 'quantity': 1, 'unit_price': p(42000.0), 'customization_notes': 'ميكانيزم سرير تركي وسحارة هيدروليك'},
      {'id': 'oi-08', 'order_id': 'so-08', 'product_id': 'prod-005', 'quantity': 1, 'unit_price': p(65000.0), 'customization_notes': 'وحدات أكريليك مقاومة للرطوبة وليد مخفي'},
      {'id': 'oi-09', 'order_id': 'so-09', 'product_id': 'prod-001', 'quantity': 1, 'unit_price': p(85000.0), 'customization_notes': 'إعادة معالجة قشرة الأرو في مرحلة الصنفرة'},
      {'id': 'oi-10', 'order_id': 'so-10', 'product_id': 'prod-001', 'quantity': 1, 'unit_price': p(85000.0), 'customization_notes': 'تشطيب فاخر مع فحص جودة نهائي'},
      {'id': 'oi-11', 'order_id': 'so-11', 'product_id': 'prod-003', 'quantity': 1, 'unit_price': p(58000.0), 'customization_notes': 'صالون مودرن دمياطي مع ترابيزة زان'},
      {'id': 'oi-12', 'order_id': 'so-12', 'product_id': 'prod-002', 'quantity': 2, 'unit_price': p(72000.0), 'customization_notes': 'غرفتا سفرة فندقية لفندق المنصورة'},
      {'id': 'oi-13', 'order_id': 'so-13', 'product_id': 'prod-005', 'quantity': 1, 'unit_price': p(65000.0), 'customization_notes': 'مطبخ أكريليك مغلف بالكرتون'},
      {'id': 'oi-14', 'order_id': 'so-14', 'product_id': 'prod-003', 'quantity': 4, 'unit_price': p(58000.0), 'customization_notes': 'صالونات تصدير مغلفة بحماية شحن بحري'},
      {'id': 'oi-15', 'order_id': 'so-15', 'product_id': 'prod-001', 'quantity': 2, 'unit_price': p(85000.0), 'customization_notes': 'غرفتا نوم لمعرض شطا'},
      {'id': 'oi-16', 'order_id': 'so-16', 'product_id': 'prod-002', 'quantity': 1, 'unit_price': p(72000.0), 'customization_notes': 'سفرة 8 كراسي وبوفيه فيلا التجمع'},
      {'id': 'oi-17', 'order_id': 'so-17', 'product_id': 'prod-004', 'quantity': 2, 'unit_price': p(42000.0), 'customization_notes': 'ركنتان ليفنج لشاليهات جمصة'},
      {'id': 'oi-18', 'order_id': 'so-18', 'product_id': 'prod-001', 'quantity': 1, 'unit_price': p(85000.0), 'customization_notes': 'ملغي قبل البدء'},
    ];

    for (final item in orderItems) {
      await db.insert(DatabaseTables.tableOrderItems, item);
    }

    // 6. Manufacturing Orders for In-Production (6), Ready (4), and Delivered (4) = 14 MOs
    final manufacturingOrders = [
      // 6 In-Production MOs
      {
        'id': 'mo-001',
        'mo_number': 'MO-2026-0889',
        'sales_order_id': 'so-04',
        'product_id': 'prod-001',
        'bom_id': 'bom-001',
        'quantity': 2,
        'status': 'inProgress',
        'start_date': d(daysAgo(14)),
        'target_date': d(daysFromNow(6)),
        'estimated_cost': p(93600.0),
        'actual_cost': p(96200.0),
      },
      {
        'id': 'mo-002',
        'mo_number': 'MO-2026-0890',
        'sales_order_id': 'so-05',
        'product_id': 'prod-002',
        'bom_id': 'bom-002',
        'quantity': 3,
        'status': 'inProgress',
        'start_date': d(daysAgo(11)),
        'target_date': d(daysFromNow(10)),
        'estimated_cost': p(118800.0),
        'actual_cost': p(86000.0),
      },
      {
        'id': 'mo-003',
        'mo_number': 'MO-2026-0891',
        'sales_order_id': 'so-06',
        'product_id': 'prod-003',
        'bom_id': 'bom-003',
        'quantity': 2,
        'status': 'inProgress',
        'start_date': d(daysAgo(9)),
        'target_date': d(daysFromNow(12)),
        'estimated_cost': p(63800.0),
        'actual_cost': p(35000.0),
      },
      {
        'id': 'mo-004',
        'mo_number': 'MO-2026-0892',
        'sales_order_id': 'so-07',
        'product_id': 'prod-004',
        'bom_id': 'bom-004',
        'quantity': 1,
        'status': 'inProgress',
        'start_date': d(daysAgo(7)),
        'target_date': d(daysFromNow(16)),
        'estimated_cost': p(23100.0),
        'actual_cost': p(18500.0),
      },
      {
        'id': 'mo-005',
        'mo_number': 'MO-2026-0893',
        'sales_order_id': 'so-08',
        'product_id': 'prod-005',
        'bom_id': 'bom-005',
        'quantity': 1,
        'status': 'inProgress',
        'start_date': d(daysAgo(5)),
        'target_date': d(daysFromNow(19)),
        'estimated_cost': p(35750.0),
        'actual_cost': p(21000.0),
      },
      {
        'id': 'mo-006',
        'mo_number': 'MO-2026-0894',
        'sales_order_id': 'so-09',
        'product_id': 'prod-001',
        'bom_id': 'bom-001',
        'quantity': 1,
        'status': 'inProgress',
        'start_date': d(daysAgo(21)),
        'target_date': d(daysAgo(3, 1)),
        'estimated_cost': p(46800.0),
        'actual_cost': p(42000.0),
      },
      // 4 Ready MOs (Completed production)
      {
        'id': 'mo-007',
        'mo_number': 'MO-2026-0885',
        'sales_order_id': 'so-10',
        'product_id': 'prod-001',
        'bom_id': 'bom-001',
        'quantity': 1,
        'status': 'completed',
        'start_date': d(daysAgo(24)),
        'target_date': d(daysFromNow(2)),
        'actual_completion_date': d(daysAgo(1, 2)),
        'estimated_cost': p(46800.0),
        'actual_cost': p(84500.0),
      },
      {
        'id': 'mo-008',
        'mo_number': 'MO-2026-0886',
        'sales_order_id': 'so-11',
        'product_id': 'prod-003',
        'bom_id': 'bom-003',
        'quantity': 1,
        'status': 'completed',
        'start_date': d(daysAgo(23)),
        'target_date': d(daysFromNow(3)),
        'actual_completion_date': d(daysAgo(1, 4)),
        'estimated_cost': p(31900.0),
        'actual_cost': p(31500.0),
      },
      {
        'id': 'mo-009',
        'mo_number': 'MO-2026-0887',
        'sales_order_id': 'so-12',
        'product_id': 'prod-002',
        'bom_id': 'bom-002',
        'quantity': 2,
        'status': 'completed',
        'start_date': d(daysAgo(21)),
        'target_date': d(daysFromNow(4)),
        'actual_completion_date': d(daysAgo(2, 1)),
        'estimated_cost': p(79200.0),
        'actual_cost': p(78400.0),
      },
      {
        'id': 'mo-010',
        'mo_number': 'MO-2026-0888',
        'sales_order_id': 'so-13',
        'product_id': 'prod-005',
        'bom_id': 'bom-005',
        'quantity': 1,
        'status': 'completed',
        'start_date': d(daysAgo(19)),
        'target_date': d(daysFromNow(5)),
        'actual_completion_date': d(daysAgo(1, 5)),
        'estimated_cost': p(35750.0),
        'actual_cost': p(35200.0),
      },
      // 4 Delivered MOs (Completed)
      {
        'id': 'mo-011',
        'mo_number': 'MO-2026-0870',
        'sales_order_id': 'so-14',
        'product_id': 'prod-003',
        'bom_id': 'bom-003',
        'quantity': 4,
        'status': 'completed',
        'start_date': d(daysAgo(48)),
        'target_date': d(daysAgo(22)),
        'actual_completion_date': d(daysAgo(23)),
        'estimated_cost': p(127600.0),
        'actual_cost': p(125800.0),
      },
      {
        'id': 'mo-012',
        'mo_number': 'MO-2026-0871',
        'sales_order_id': 'so-15',
        'product_id': 'prod-001',
        'bom_id': 'bom-001',
        'quantity': 2,
        'status': 'completed',
        'start_date': d(daysAgo(43)),
        'target_date': d(daysAgo(18)),
        'actual_completion_date': d(daysAgo(19)),
        'estimated_cost': p(93600.0),
        'actual_cost': p(94100.0),
      },
      {
        'id': 'mo-013',
        'mo_number': 'MO-2026-0872',
        'sales_order_id': 'so-16',
        'product_id': 'prod-002',
        'bom_id': 'bom-002',
        'quantity': 1,
        'status': 'completed',
        'start_date': d(daysAgo(38)),
        'target_date': d(daysAgo(15)),
        'actual_completion_date': d(daysAgo(15, 2)),
        'estimated_cost': p(39600.0),
        'actual_cost': p(39100.0),
      },
      {
        'id': 'mo-014',
        'mo_number': 'MO-2026-0873',
        'sales_order_id': 'so-17',
        'product_id': 'prod-004',
        'bom_id': 'bom-004',
        'quantity': 2,
        'status': 'completed',
        'start_date': d(daysAgo(33)),
        'target_date': d(daysAgo(10)),
        'actual_completion_date': d(daysAgo(10, 4)),
        'estimated_cost': p(46200.0),
        'actual_cost': p(45800.0),
      },
    ];

    for (final mo in manufacturingOrders) {
      await db.insert(DatabaseTables.tableManufacturingOrders, mo);
    }

    // 7. Work Orders (6 Routing steps per MO)
    // Progress reflects the MO status:
    // mo-001: Painting is inProgress (1 active)
    // mo-002: CNC is inProgress (1 active)
    // mo-003: Carpentry is inProgress (1 active)
    // mo-004: Upholstery is inProgress (1 active)
    // mo-005: CNC is inProgress (1 active)
    // mo-006: Prep/Sanding is reworkRequired
    // mo-007 to mo-014: All 6 steps are completed
    final workCentersList = [
      {'step': 1, 'center': 'carpentry', 'hours': 32.0, 'artisan': 'الأسطى حسني الدسوقي'},
      {'step': 2, 'center': 'cncMachining', 'hours': 12.0, 'artisan': 'م. أحمد شلبي'},
      {'step': 3, 'center': 'prepSanding', 'hours': 22.0, 'artisan': 'الأسطى فريد البنا'},
      {'step': 4, 'center': 'paintingFinishing', 'hours': 36.0, 'artisan': 'المعلم شعبان رضوان'},
      {'step': 5, 'center': 'upholstery', 'hours': 16.0, 'artisan': 'الأسطى رامي السعيد'},
      {'step': 6, 'center': 'assembly', 'hours': 14.0, 'artisan': 'فريق التركيبات 1'},
    ];

    int woSeq = 1;
    for (final mo in manufacturingOrders) {
      final moId = mo['id'] as String;
      final moStatus = mo['status'] as String;

      for (final wc in workCentersList) {
        final step = wc['step'] as int;
        String status;
        double actualHours = 0.0;
        final plannedHours = wc['hours'] as double;

        if (moStatus == 'completed') {
          status = 'completed';
          actualHours = plannedHours;
        } else if (moId == 'mo-001') {
          if (step < 4) {
            status = 'completed';
            actualHours = plannedHours;
          } else if (step == 4) {
            status = 'inProgress';
            actualHours = 24.0;
          } else {
            status = 'pending';
          }
        } else if (moId == 'mo-002') {
          if (step < 2) {
            status = 'completed';
            actualHours = plannedHours;
          } else if (step == 2) {
            status = 'inProgress';
            actualHours = 8.0;
          } else {
            status = 'pending';
          }
        } else if (moId == 'mo-003') {
          if (step == 1) {
            status = 'inProgress';
            actualHours = 14.0;
          } else {
            status = 'pending';
          }
        } else if (moId == 'mo-004') {
          if (step < 5) {
            status = 'completed';
            actualHours = plannedHours;
          } else if (step == 5) {
            status = 'inProgress';
            actualHours = 10.0;
          } else {
            status = 'pending';
          }
        } else if (moId == 'mo-005') {
          if (step < 2) {
            status = 'completed';
            actualHours = plannedHours;
          } else if (step == 2) {
            status = 'inProgress';
            actualHours = 6.0;
          } else {
            status = 'pending';
          }
        } else if (moId == 'mo-006') {
          if (step < 3) {
            status = 'completed';
            actualHours = plannedHours;
          } else if (step == 3) {
            status = 'reworkRequired';
            actualHours = 18.0;
          } else {
            status = 'pending';
          }
        } else {
          status = 'pending';
        }

        final woId = 'wo-${woSeq.toString().padLeft(3, '0')}';
        woSeq++;

        await db.insert(DatabaseTables.tableWorkOrders, {
          'id': woId,
          'mo_id': moId,
          'step_number': step,
          'work_center': wc['center'],
          'assigned_artisan': wc['artisan'],
          'status': status,
          'planned_hours': plannedHours,
          'actual_hours': actualHours,
          'notes': 'مرحلة ${wc['center']} لأمر التشغيل ${mo['mo_number']}',
        });
      }
    }

    // 8. Stock Moves (Mathematically balanced with raw_materials current_stock)
    final stockMoves = [
      // Beechwood mat-001 (In: 32, Out: 1.7+2.85+1.3+1.7+0.15 = 7.7, Net: 24.3)
      {'id': 'sm-01', 'material_id': 'mat-001', 'mo_id': null, 'move_type': 'inboundReceipt', 'quantity': 32.0, 'cost_per_unit': p(28500.0), 'timestamp': d(daysAgo(50)), 'recorded_by': 'أمين مخزن الأخشاب - دمياط'},
      {'id': 'sm-02', 'material_id': 'mat-001', 'mo_id': 'mo-001', 'move_type': 'issueToProduction', 'quantity': 1.7, 'cost_per_unit': p(28500.0), 'timestamp': d(daysAgo(14, 2)), 'recorded_by': 'أمين مخزن الأخشاب'},
      {'id': 'sm-03', 'material_id': 'mat-001', 'mo_id': 'mo-002', 'move_type': 'issueToProduction', 'quantity': 2.85, 'cost_per_unit': p(28500.0), 'timestamp': d(daysAgo(11, 3)), 'recorded_by': 'أمين مخزن الأخشاب'},
      {'id': 'sm-04', 'material_id': 'mat-001', 'mo_id': 'mo-003', 'move_type': 'issueToProduction', 'quantity': 1.3, 'cost_per_unit': p(28500.0), 'timestamp': d(daysAgo(9, 2)), 'recorded_by': 'أمين مخزن الأخشاب'},
      {'id': 'sm-05', 'material_id': 'mat-001', 'mo_id': 'mo-006', 'move_type': 'issueToProduction', 'quantity': 1.7, 'cost_per_unit': p(28500.0), 'timestamp': d(daysAgo(21, 2)), 'recorded_by': 'أمين مخزن الأخشاب'},
      {'id': 'sm-06', 'material_id': 'mat-001', 'mo_id': 'mo-001', 'move_type': 'scrapLoss', 'quantity': 0.15, 'cost_per_unit': p(28500.0), 'timestamp': d(daysAgo(13, 4)), 'recorded_by': 'أسطى منشار التلسين'},

      // Oak Timber mat-002 (In: 16, Out: 4, Net: 12.0)
      {'id': 'sm-07', 'material_id': 'mat-002', 'mo_id': null, 'move_type': 'inboundReceipt', 'quantity': 16.0, 'cost_per_unit': p(48000.0), 'timestamp': d(daysAgo(48)), 'recorded_by': 'أمين مخزن الأخشاب'},
      {'id': 'sm-08', 'material_id': 'mat-002', 'mo_id': 'mo-007', 'move_type': 'issueToProduction', 'quantity': 4.0, 'cost_per_unit': p(48000.0), 'timestamp': d(daysAgo(24, 2)), 'recorded_by': 'أمين مخزن الأخشاب'},

      // MDF 18mm mat-003 (In: 250, Out: 12+5+14+28+2 = 61, Net: 189.0)
      {'id': 'sm-09', 'material_id': 'mat-003', 'mo_id': null, 'move_type': 'inboundReceipt', 'quantity': 250.0, 'cost_per_unit': p(920.0), 'timestamp': d(daysAgo(46)), 'recorded_by': 'أمين مخزن الألواح'},
      {'id': 'sm-10', 'material_id': 'mat-003', 'mo_id': 'mo-001', 'move_type': 'issueToProduction', 'quantity': 12.0, 'cost_per_unit': p(920.0), 'timestamp': d(daysAgo(14, 4)), 'recorded_by': 'أمين مخزن الألواح'},
      {'id': 'sm-11', 'material_id': 'mat-003', 'mo_id': 'mo-004', 'move_type': 'issueToProduction', 'quantity': 5.0, 'cost_per_unit': p(920.0), 'timestamp': d(daysAgo(7, 3)), 'recorded_by': 'أمين مخزن الألواح'},
      {'id': 'sm-12', 'material_id': 'mat-003', 'mo_id': 'mo-005', 'move_type': 'issueToProduction', 'quantity': 14.0, 'cost_per_unit': p(920.0), 'timestamp': d(daysAgo(5, 2)), 'recorded_by': 'أمين مخزن الألواح'},
      {'id': 'sm-13', 'material_id': 'mat-003', 'mo_id': 'mo-008', 'move_type': 'issueToProduction', 'quantity': 28.0, 'cost_per_unit': p(920.0), 'timestamp': d(daysAgo(23, 2)), 'recorded_by': 'أمين مخزن الألواح'},
      {'id': 'sm-14', 'material_id': 'mat-003', 'mo_id': 'mo-001', 'move_type': 'scrapLoss', 'quantity': 2.0, 'cost_per_unit': p(920.0), 'timestamp': d(daysAgo(13, 3)), 'recorded_by': 'مشغل ماكينة CNC'},

      // Oak Veneer mat-004 (In: 800, Out: 64+54+64 = 182, Net: 618.0)
      {'id': 'sm-15', 'material_id': 'mat-004', 'mo_id': null, 'move_type': 'inboundReceipt', 'quantity': 800.0, 'cost_per_unit': p(140.0), 'timestamp': d(daysAgo(45)), 'recorded_by': 'أمين مخزن القشرة'},
      {'id': 'sm-16', 'material_id': 'mat-004', 'mo_id': 'mo-001', 'move_type': 'issueToProduction', 'quantity': 64.0, 'cost_per_unit': p(140.0), 'timestamp': d(daysAgo(13, 2)), 'recorded_by': 'أمين مخزن القشرة'},
      {'id': 'sm-17', 'material_id': 'mat-004', 'mo_id': 'mo-002', 'move_type': 'issueToProduction', 'quantity': 54.0, 'cost_per_unit': p(140.0), 'timestamp': d(daysAgo(10, 2)), 'recorded_by': 'أمين مخزن القشرة'},
      {'id': 'sm-18', 'material_id': 'mat-004', 'mo_id': 'mo-006', 'move_type': 'issueToProduction', 'quantity': 64.0, 'cost_per_unit': p(140.0), 'timestamp': d(daysAgo(20, 2)), 'recorded_by': 'أمين مخزن القشرة'},

      // Foam D33 mat-005 (In: 18, Out: 2+3.6+1.5+2+3.6 = 12.7, Net: 5.3 -> Low Stock)
      {'id': 'sm-19', 'material_id': 'mat-005', 'mo_id': null, 'move_type': 'inboundReceipt', 'quantity': 18.0, 'cost_per_unit': p(5800.0), 'timestamp': d(daysAgo(44)), 'recorded_by': 'أمين مخزن التنجيد - المنصورة'},
      {'id': 'sm-20', 'material_id': 'mat-005', 'mo_id': 'mo-001', 'move_type': 'issueToProduction', 'quantity': 2.0, 'cost_per_unit': p(5800.0), 'timestamp': d(daysAgo(12, 2)), 'recorded_by': 'أمين مخزن التنجيد'},
      {'id': 'sm-21', 'material_id': 'mat-005', 'mo_id': 'mo-003', 'move_type': 'issueToProduction', 'quantity': 3.6, 'cost_per_unit': p(5800.0), 'timestamp': d(daysAgo(8, 2)), 'recorded_by': 'أمين مخزن التنجيد'},
      {'id': 'sm-22', 'material_id': 'mat-005', 'mo_id': 'mo-004', 'move_type': 'issueToProduction', 'quantity': 1.5, 'cost_per_unit': p(5800.0), 'timestamp': d(daysAgo(6, 2)), 'recorded_by': 'أمين مخزن التنجيد'},
      {'id': 'sm-23', 'material_id': 'mat-005', 'mo_id': 'mo-006', 'move_type': 'issueToProduction', 'quantity': 2.0, 'cost_per_unit': p(5800.0), 'timestamp': d(daysAgo(19, 2)), 'recorded_by': 'أمين مخزن التنجيد'},
      {'id': 'sm-24', 'material_id': 'mat-005', 'mo_id': 'mo-007', 'move_type': 'issueToProduction', 'quantity': 3.6, 'cost_per_unit': p(5800.0), 'timestamp': d(daysAgo(22, 2)), 'recorded_by': 'أمين مخزن التنجيد'},

      // Velvet Fabric mat-006 (In: 450, Out: 56+22+56 = 134, Net: 316.0)
      {'id': 'sm-25', 'material_id': 'mat-006', 'mo_id': null, 'move_type': 'inboundReceipt', 'quantity': 450.0, 'cost_per_unit': p(260.0), 'timestamp': d(daysAgo(43)), 'recorded_by': 'أمين مخزن التنجيد'},
      {'id': 'sm-26', 'material_id': 'mat-006', 'mo_id': 'mo-003', 'move_type': 'issueToProduction', 'quantity': 56.0, 'cost_per_unit': p(260.0), 'timestamp': d(daysAgo(8, 5)), 'recorded_by': 'أمين مخزن التنجيد'},
      {'id': 'sm-27', 'material_id': 'mat-006', 'mo_id': 'mo-004', 'move_type': 'issueToProduction', 'quantity': 22.0, 'cost_per_unit': p(260.0), 'timestamp': d(daysAgo(6, 5)), 'recorded_by': 'أمين مخزن التنجيد'},
      {'id': 'sm-28', 'material_id': 'mat-006', 'mo_id': 'mo-007', 'move_type': 'issueToProduction', 'quantity': 56.0, 'cost_per_unit': p(260.0), 'timestamp': d(daysAgo(21, 5)), 'recorded_by': 'أمين مخزن التنجيد'},

      // Polyurethane Lacquer mat-007 (In: 180, Out: 36+42+16+12+36 = 142, Net: 38.0)
      {'id': 'sm-29', 'material_id': 'mat-007', 'mo_id': null, 'move_type': 'inboundReceipt', 'quantity': 180.0, 'cost_per_unit': p(380.0), 'timestamp': d(daysAgo(42)), 'recorded_by': 'أمين مخزن الكيماويات والدهانات'},
      {'id': 'sm-30', 'material_id': 'mat-007', 'mo_id': 'mo-001', 'move_type': 'issueToProduction', 'quantity': 36.0, 'cost_per_unit': p(380.0), 'timestamp': d(daysAgo(11, 2)), 'recorded_by': 'أمين مخزن الكيماويات'},
      {'id': 'sm-31', 'material_id': 'mat-007', 'mo_id': 'mo-002', 'move_type': 'issueToProduction', 'quantity': 42.0, 'cost_per_unit': p(380.0), 'timestamp': d(daysAgo(9, 2)), 'recorded_by': 'أمين مخزن الكيماويات'},
      {'id': 'sm-32', 'material_id': 'mat-007', 'mo_id': 'mo-003', 'move_type': 'issueToProduction', 'quantity': 16.0, 'cost_per_unit': p(380.0), 'timestamp': d(daysAgo(7, 2)), 'recorded_by': 'أمين مخزن الكيماويات'},
      {'id': 'sm-33', 'material_id': 'mat-007', 'mo_id': 'mo-005', 'move_type': 'issueToProduction', 'quantity': 12.0, 'cost_per_unit': p(380.0), 'timestamp': d(daysAgo(4, 2)), 'recorded_by': 'أمين مخزن الكيماويات'},
      {'id': 'sm-34', 'material_id': 'mat-007', 'mo_id': 'mo-006', 'move_type': 'issueToProduction', 'quantity': 36.0, 'cost_per_unit': p(380.0), 'timestamp': d(daysAgo(18, 2)), 'recorded_by': 'أمين مخزن الكيماويات'},

      // Blum Hardware mat-008 (In: 100, Out: 2+4+2+40 = 48, Net: 52.0 -> Low Stock)
      {'id': 'sm-35', 'material_id': 'mat-008', 'mo_id': null, 'move_type': 'inboundReceipt', 'quantity': 100.0, 'cost_per_unit': p(350.0), 'timestamp': d(daysAgo(40)), 'recorded_by': 'أمين مخزن الإكسسوارات'},
      {'id': 'sm-36', 'material_id': 'mat-008', 'mo_id': 'mo-001', 'move_type': 'issueToProduction', 'quantity': 2.0, 'cost_per_unit': p(350.0), 'timestamp': d(daysAgo(11, 5)), 'recorded_by': 'أمين مخزن الإكسسوارات'},
      {'id': 'sm-37', 'material_id': 'mat-008', 'mo_id': 'mo-005', 'move_type': 'issueToProduction', 'quantity': 4.0, 'cost_per_unit': p(350.0), 'timestamp': d(daysAgo(4, 5)), 'recorded_by': 'أمين مخزن الإكسسوارات'},
      {'id': 'sm-38', 'material_id': 'mat-008', 'mo_id': 'mo-006', 'move_type': 'issueToProduction', 'quantity': 2.0, 'cost_per_unit': p(350.0), 'timestamp': d(daysAgo(18, 5)), 'recorded_by': 'أمين مخزن الإكسسوارات'},
      {'id': 'sm-39', 'material_id': 'mat-008', 'mo_id': 'mo-008', 'move_type': 'issueToProduction', 'quantity': 40.0, 'cost_per_unit': p(350.0), 'timestamp': d(daysAgo(20, 5)), 'recorded_by': 'أمين مخزن الإكسسوارات'},
    ];

    for (final sm in stockMoves) {
      await db.insert(DatabaseTables.tableStockMoves, sm);
    }

    // 9. Quality Checks
    final qualityChecks = [
      {
        'id': 'qc-001',
        'mo_id': 'mo-001',
        'work_order_id': 'wo-003',
        'inspector_name': 'م. طارق العشري (مهندس الجودة)',
        'result': 'passed',
        'defect_code': 'NONE',
        'notes': 'مستوى استواء القشرة واللحامات مطابق تماماً لرسومات المكتب الفني.',
        'timestamp': '2026-10-05T14:30:00',
      },
      {
        'id': 'qc-002',
        'mo_id': 'mo-006',
        'work_order_id': 'wo-033',
        'inspector_name': 'م. طارق العشري (مهندس الجودة)',
        'result': 'rework',
        'defect_code': 'DEF-VNR-02',
        'notes': 'تموج في كبس قشرة الأرو على ضلفة الدولاب الشمال، يلزم إزالة الكبس والصنفرة مجدداً.',
        'timestamp': '2026-10-02T11:00:00',
      },
      {
        'id': 'qc-003',
        'mo_id': 'mo-004',
        'work_order_id': 'wo-022',
        'inspector_name': 'م. طارق العشري (مهندس الجودة)',
        'result': 'passed',
        'defect_code': 'NONE',
        'notes': 'طبقة طلاء الورنيش ناعمة ومطابقة لكود اللون المطلوب.',
        'timestamp': '2026-10-18T16:00:00',
      },
      {
        'id': 'qc-004',
        'mo_id': 'mo-007',
        'work_order_id': 'wo-042',
        'inspector_name': 'م. طارق العشري (مهندس الجودة)',
        'result': 'passed',
        'defect_code': 'NONE',
        'notes': 'فحص نهائي شامل قبل التغليف: المفصلات والمقابض وسكك الإدراج سليمة 100%.',
        'timestamp': '2026-10-24T16:30:00',
      },
      {
        'id': 'qc-005',
        'mo_id': 'mo-008',
        'work_order_id': 'wo-048',
        'inspector_name': 'م. طارق العشري (مهندس الجودة)',
        'result': 'passed',
        'defect_code': 'NONE',
        'notes': 'تنجيد الكابوتينيه مشدود بدون أي تجاعيد، تم وضع ملصق اجتياز الجودة.',
        'timestamp': '2026-10-27T15:00:00',
      },
    ];

    for (final qc in qualityChecks) {
      await db.insert(DatabaseTables.tableQualityChecks, qc);
    }

    // 10. Cost Ledgers
    final costEntries = [
      {
        'id': 'cost-001',
        'mo_id': 'mo-001',
        'cost_category': 'rawMaterial',
        'amount': p(54200.0),
        'description': 'صرف أخشاب زان وألواح MDF وقشرة أرو لأمر التشغيل MO-889',
        'timestamp': d(daysAgo(14, 3)),
      },
      {
        'id': 'cost-002',
        'mo_id': 'mo-001',
        'cost_category': 'directLabor',
        'amount': p(22500.0),
        'description': 'أجور مراحل النجارة والتفريغ والصنفرة والدهان',
        'timestamp': d(daysAgo(11, 2)),
      },
      {
        'id': 'cost-003',
        'mo_id': 'mo-001',
        'cost_category': 'machineTime',
        'amount': p(11500.0),
        'description': 'استهلاك ماكينات CNC ومكبس القشرة الحراري',
        'timestamp': d(daysAgo(12, 1)),
      },
      {
        'id': 'cost-004',
        'mo_id': 'mo-001',
        'cost_category': 'indirectOverhead',
        'amount': p(8000.0),
        'description': 'طاقة كهربائية ومرافق المصنع موزعة على أمر التشغيل',
        'timestamp': d(daysAgo(10, 4)),
      },
      {
        'id': 'cost-005',
        'mo_id': 'mo-002',
        'cost_category': 'rawMaterial',
        'amount': p(68000.0),
        'description': 'صرف خشب زان وقشرة ورخام كرارا لغرف سفرة فندق الجزيرة',
        'timestamp': d(daysAgo(10, 2)),
      },
      {
        'id': 'cost-006',
        'mo_id': 'mo-002',
        'cost_category': 'directLabor',
        'amount': p(18000.0),
        'description': 'أجور نجارة وهياكل كراسي السفرة',
        'timestamp': d(daysAgo(8, 2)),
      },
      {
        'id': 'cost-007',
        'mo_id': 'mo-007',
        'cost_category': 'rawMaterial',
        'amount': p(46800.0),
        'description': 'خامات غرفة نوم فيلا التجمع (زان وقشرة ودهانات ومفصلات)',
        'timestamp': d(daysAgo(24, 4)),
      },
      {
        'id': 'cost-008',
        'mo_id': 'mo-007',
        'cost_category': 'directLabor',
        'amount': p(21000.0),
        'description': 'أجور ورش النجارة والتشطيب والتجميع النهائي',
        'timestamp': d(daysAgo(2, 2)),
      },
      {
        'id': 'cost-009',
        'mo_id': 'mo-007',
        'cost_category': 'machineTime',
        'amount': p(9500.0),
        'description': 'تشغيل ماكينات CNC ومكبس القشرة',
        'timestamp': d(daysAgo(20, 2)),
      },
      {
        'id': 'cost-010',
        'mo_id': 'mo-007',
        'cost_category': 'indirectOverhead',
        'amount': p(7200.0),
        'description': 'حصة أمر التشغيل من تكاليف الهنجر والكهرباء',
        'timestamp': d(daysAgo(1, 4)),
      },
    ];

    for (final cost in costEntries) {
      await db.insert(DatabaseTables.tableCostLedgers, cost);
    }

    // 12. Seed default Damietta suppliers
    await _seedSuppliers(db);

    // 13. Seed custom specs for so-09 (Queen Salon)
    final initialSpecs = {
      'id': 'spec-seed-01',
      'order_id': 'so-09',
      'order_item_id': 'item-so-09',
      'product_model': 'صالون الملكة الفاخر (Queen Salon)',
      'length_cm': 230.0,
      'width_cm': 95.0,
      'height_cm': 90.0,
      'wood_type': 'خشب زان روماني مجفف',
      'color_finish': 'أستر جوزي مطفي + ورق ذهب فرنسي عيار 24',
      'fabric': 'مخمل تركي رمادي كابوتنيه يدوي',
      'accessories': '["مقابض نحاس أنتيك أصلية","أرجل نحاسية منقوشة"]',
      'quantity': 1,
      'notes': 'تعديل خاص لمقاسات الصالة مع زيادة عمق الجلسة 5 سم',
      'created_at': d(daysAgo(25)),
    };
    await db.insert(DatabaseTables.tableOrderItemSpecs, initialSpecs);

    // 14. Seed approved OrderBom for so-09
    final initialOrderBom = {
      'id': 'obom-seed-01',
      'order_id': 'so-09',
      'version': 1,
      'is_approved': 1,
      'materials_cost': p(32500.0),
      'waste_percent': 10.0,
      'labor_hours': 45.0,
      'labor_rate_per_hour': p(150.0),
      'labor_cost': p(6750.0),
      'overhead_percent': 15.0,
      'overhead_cost': p(4875.0),
      'total_cost': p(44125.0),
      'target_margin_percent': 25.0,
      'suggested_price': p(58833.0),
      'approved_by': 'المهندس أحمد الدسوقي (مدير الورشة)',
      'approved_at': d(daysAgo(24)),
      'created_at': d(daysAgo(24)),
    };
    await db.insert(DatabaseTables.tableOrderBoms, initialOrderBom);

    final initialOrderBomItems = [
      {
        'id': 'obomi-01',
        'order_bom_id': 'obom-seed-01',
        'material_id': 'mat-001',
        'material_name_ar': 'خشب زان روماني مجفف',
        'material_name_en': 'Romanian Steamed Beechwood',
        'scaling_type': 'surfaceArea',
        'base_quantity': 0.45,
        'scaled_quantity': 0.50,
        'waste_factor_percent': 10.0,
        'final_quantity': 0.55,
        'unit': 'متر مكعب (m3)',
        'unit_cost': p(28500.0),
        'line_cost': p(15675.0),
      },
      {
        'id': 'obomi-02',
        'order_bom_id': 'obom-seed-01',
        'material_id': 'mat-006',
        'material_name_ar': 'قماش تنجيد مخملي تركي نخب أول',
        'material_name_en': 'Turkish Velvet Fabric',
        'scaling_type': 'fabric',
        'base_quantity': 18.0,
        'scaled_quantity': 19.5,
        'waste_factor_percent': 8.0,
        'final_quantity': 21.0,
        'unit': 'متر طولي (m)',
        'unit_cost': p(260.0),
        'line_cost': p(5460.0),
      },
      {
        'id': 'obomi-03',
        'order_bom_id': 'obom-seed-01',
        'material_id': 'mat-008',
        'material_name_ar': 'إكسسوارات ومقابض نحاس أنتيك',
        'material_name_en': 'Antique Brass Fittings',
        'scaling_type': 'fixed',
        'base_quantity': 1.0,
        'scaled_quantity': 1.0,
        'waste_factor_percent': 0.0,
        'final_quantity': 1.0,
        'unit': 'طقم (Set)',
        'unit_cost': p(2400.0),
        'line_cost': p(2400.0),
      },
    ];
    for (final bi in initialOrderBomItems) {
      await db.insert(DatabaseTables.tableOrderBomItems, bi);
    }
  }
}
