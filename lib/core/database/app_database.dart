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
      version: 1,
      onCreate: (db, version) async {
        await createTables(db);
        await seedInitialFactoryData(db);
      },
    );
    // Ensure chat messages table exists if upgrading an existing db instance
    await db.execute(DatabaseTables.createChatMessagesSql);
    return db;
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
  }

  Future<void> seedInitialFactoryData(Database db) async {
    final now = DateTime.now().toIso8601String();

    // 1. Seed Raw Materials
    final rawMaterials = [
      {
        'id': 'mat-001',
        'code': 'TIM-BEECH-01',
        'name_ar': 'خشب زان روماني مجفف',
        'name_en': 'Romanian Steamed Beechwood',
        'category': 'Timber',
        'unit': 'متر مكعب (m3)',
        'current_stock': 24.5,
        'min_threshold': 8.0,
        'average_cost': 28500.0,
        'updated_at': now,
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
        'average_cost': 48000.0,
        'updated_at': now,
      },
      {
        'id': 'mat-003',
        'code': 'BRD-MDF-18',
        'name_ar': 'ألواح MDF تايلاندي 18مم',
        'name_en': 'Thai MDF Boards 18mm',
        'category': 'Boards',
        'unit': 'لوح (Sheet)',
        'current_stock': 180.0,
        'min_threshold': 50.0,
        'average_cost': 920.0,
        'updated_at': now,
      },
      {
        'id': 'mat-004',
        'code': 'VNR-OAK-06',
        'name_ar': 'قشرة خشب أرو طبيعي 0.6مم',
        'name_en': 'Natural Oak Wood Veneer',
        'category': 'Veneer',
        'unit': 'متر مربع (m2)',
        'current_stock': 650.0,
        'min_threshold': 150.0,
        'average_cost': 140.0,
        'updated_at': now,
      },
      {
        'id': 'mat-005',
        'code': 'UPH-FOAM-33',
        'name_ar': 'إسفنج مضغوط كثافة 33',
        'name_en': 'High-Density Foam D33',
        'category': 'Upholstery',
        'unit': 'متر مكعب (m3)',
        'current_stock': 16.5,
        'min_threshold': 6.0,
        'average_cost': 5800.0,
        'updated_at': now,
      },
      {
        'id': 'mat-006',
        'code': 'UPH-VEL-TURK',
        'name_ar': 'أقمشة تنجيد قطيفة تركي مقاوم للبقع',
        'name_en': 'Stain-Resistant Velvet Fabric',
        'category': 'Upholstery',
        'unit': 'متر طولي (m)',
        'current_stock': 320.0,
        'min_threshold': 80.0,
        'average_cost': 260.0,
        'updated_at': now,
      },
      {
        'id': 'mat-007',
        'code': 'PNT-LACK-POLY',
        'name_ar': 'دهان بولي يوريثان + ورنيش أستر إيطالي',
        'name_en': 'Italian Polyurethane & Lacquer',
        'category': 'Finishes',
        'unit': 'لتر (L)',
        'current_stock': 95.0,
        'min_threshold': 30.0,
        'average_cost': 380.0,
        'updated_at': now,
      },
      {
        'id': 'mat-008',
        'code': 'HRD-BLUM-01',
        'name_ar': 'مفصلات وسكك إدراج بلوم هيدروليك',
        'name_en': 'Soft-Close Concealed Hinges & Slides',
        'category': 'Hardware',
        'unit': 'طقم (Set)',
        'current_stock': 240.0,
        'min_threshold': 60.0,
        'average_cost': 350.0,
        'updated_at': now,
      },
    ];

    for (final mat in rawMaterials) {
      await db.insert(DatabaseTables.tableRawMaterials, mat);
    }

    // 2. Seed Customers in Damietta & Mansoura & Cairo
    final customers = [
      {
        'id': 'cust-001',
        'name': 'معرض روتانا للأثاث الفاخر - شطا',
        'phone': '01009876543',
        'city': 'دمياط (مدينة دمياط للأثاث)',
        'address': 'هنجر 12، مجمع معارض شطا',
        'customer_type': 'Showroom',
        'created_at': now,
      },
      {
        'id': 'cust-002',
        'name': 'شركة الأندلس للتجهيزات الفندقية',
        'phone': '01223456789',
        'city': 'المنصورة',
        'address': 'شارع المشاية السفلية، أمام نادي الجزيرة',
        'customer_type': 'Contractor',
        'created_at': now,
      },
      {
        'id': 'cust-003',
        'name': 'مجموعة قصر الدشاش للتصدير',
        'phone': '01112223344',
        'city': 'دمياط الجديدة',
        'address': 'المنطقة الصناعية الثانية، بلوك 14',
        'customer_type': 'Wholesale',
        'created_at': now,
      },
      {
        'id': 'cust-004',
        'name': 'المهندس كريم التميمي (فيلا التجمع)',
        'phone': '01055566778',
        'city': 'القاهرة',
        'address': 'حي النرجس، التجمع الخامس',
        'customer_type': 'Retail',
        'created_at': now,
      },
    ];

    for (final cust in customers) {
      await db.insert(DatabaseTables.tableCustomers, cust);
    }

    // 3. Seed Products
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
        'base_price': 85000.0,
        'image_url': 'assets/images/bedroom_classic.jpg',
        'created_at': now,
      },
      {
        'id': 'prod-002',
        'sku': 'FURN-DIN-002',
        'name_ar': 'غرفة سفرة نيوكلاسيك 8 كراسي + بوفيه رخام كرارا',
        'name_en': 'Neo-Classic Dining Set 8 Chairs + Marble Buffet',
        'category': 'Dining',
        'wood_type': 'زان مبخر روماني',
        'dimensions': 'سفرة: 240x110x78 سم / بوفيه: 220x55x95 سم',
        'base_price': 72000.0,
        'image_url': 'assets/images/dining_set.jpg',
        'created_at': now,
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
        'base_price': 58000.0,
        'image_url': 'assets/images/salon_set.jpg',
        'created_at': now,
      },
      {
        'id': 'prod-004',
        'sku': 'FURN-LIV-004',
        'name_ar': 'ركنة ليفنج كورنر أمريكان بشكل L مع سحارة وميكانيزم سرير',
        'name_en': 'L-Shaped Modern Living Corner with Storage Bed',
        'category': 'Living',
        'wood_type': 'زان أحمر + كونتر',
        'dimensions': '320x240x85 سم',
        'base_price': 42000.0,
        'image_url': 'assets/images/living_corner.jpg',
        'created_at': now,
      },
      {
        'id': 'prod-005',
        'sku': 'FURN-KIT-005',
        'name_ar': 'مطبخ أكريليك تركي خشب كونتر جودوود مقاوم للرطوبة',
        'name_en': 'Premium Acrylic Waterproof Kitchen Modules',
        'category': 'Kitchens',
        'wood_type': 'كونتر طبقات + أكريليك',
        'dimensions': 'حسب مقاسات المعاينة (وحدات علوية وسفلية)',
        'base_price': 65000.0,
        'image_url': 'assets/images/kitchen_acrylic.jpg',
        'created_at': now,
      },
    ];

    for (final prod in products) {
      await db.insert(DatabaseTables.tableProducts, prod);
    }

    // 4. Seed BOM & Items for Product 1 (Bedroom)
    await db.insert(DatabaseTables.tableBoms, {
      'id': 'bom-001',
      'product_id': 'prod-001',
      'version': 'v3.2-Final-Approved',
      'total_estimated_cost': 46800.0,
      'notes': 'معيار دمياط لغرفة النوم الكلاسيكية: فاقد خشب 7%، فاقد قشرة 8%',
      'is_active': 1,
    });

    final bomItems = [
      {
        'id': 'bi-001',
        'bom_id': 'bom-001',
        'material_name_ar': 'خشب زان روماني مجفف للشاسيه والهياكل',
        'material_name_en': 'Romanian Beechwood Structure',
        'unit': 'متر مكعب (m3)',
        'standard_quantity': 0.85,
        'scrap_factor_percent': 7.0,
        'unit_cost': 28500.0,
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
        'unit_cost': 920.0,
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
        'unit_cost': 140.0,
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
        'unit_cost': 380.0,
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
        'unit_cost': 3500.0,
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
        'unit_cost': 2400.0,
        'work_center': 'assembly',
      },
    ];

    for (final bi in bomItems) {
      await db.insert(DatabaseTables.tableBomItems, bi);
    }

    // 5. Seed Initial Sales Orders to precisely match the user reference metrics:
    // "In Production: 34", "Total Orders: 128"
    // We create realistic entries with 34 inProduction and 94 completed/ready/confirmed = total 128!
    // To ensure blazing performance, we insert active detailed records and bulk statistical balance.

    final detailedOrders = [
      {
        'id': 'so-1001',
        'order_number': 'SO-2026-1042',
        'customer_id': 'cust-001',
        'total_amount': 170000.0,
        'advance_payment': 80000.0,
        'remaining_balance': 90000.0,
        'status': 'inProduction',
        'order_date': '2026-10-01T10:00:00',
        'promised_delivery_date': '2026-10-25T18:00:00',
        'notes':
            'أوردر غرفتين نوم ماستر كلاسيك لمعرض شطا بدمياط، دهان بني بندقي نصف لامع.',
      },
      {
        'id': 'so-1002',
        'order_number': 'SO-2026-1043',
        'customer_id': 'cust-002',
        'total_amount': 216000.0,
        'advance_payment': 100000.0,
        'remaining_balance': 116000.0,
        'status': 'inProduction',
        'order_date': '2026-10-03T11:30:00',
        'promised_delivery_date': '2026-10-28T16:00:00',
        'notes':
            '3 غرف سفرة نيوكلاسيك لفندق الجزيرة بالمنصورة مع شحن وتركيب بالموقع.',
      },
      {
        'id': 'so-1003',
        'order_number': 'SO-2026-1044',
        'customer_id': 'cust-003',
        'total_amount': 116000.0,
        'advance_payment': 60000.0,
        'remaining_balance': 56000.0,
        'status': 'inProduction',
        'order_date': '2026-10-05T09:15:00',
        'promised_delivery_date': '2026-10-30T17:00:00',
        'notes': 'صالونين مودرن قماش قطيفة رمادي بيترولي لتصدير الخليج.',
      },
      {
        'id': 'so-1004',
        'order_number': 'SO-2026-1045',
        'customer_id': 'cust-004',
        'total_amount': 85000.0,
        'advance_payment': 50000.0,
        'remaining_balance': 35000.0,
        'status': 'readyForDelivery',
        'order_date': '2026-09-20T14:00:00',
        'promised_delivery_date': '2026-10-12T12:00:00',
        'notes': 'غرفة نوم كاملة مع دولاب مفصلي لفيلا التجمع الخامس.',
      },
      {
        'id': 'so-1005',
        'order_number': 'SO-2026-1046',
        'customer_id': 'cust-001',
        'total_amount': 65000.0,
        'advance_payment': 35000.0,
        'remaining_balance': 30000.0,
        'status': 'confirmed',
        'order_date': '2026-10-08T15:00:00',
        'promised_delivery_date': '2026-11-05T14:00:00',
        'notes': 'مطبخ أكريليك متكامل لمعرض دمياط مع وحدات ليد مخفية.',
      },
    ];

    for (final ord in detailedOrders) {
      await db.insert(DatabaseTables.tableSalesOrders, ord);
    }

    // Seed Order Items for detailed orders
    await db.insert(DatabaseTables.tableOrderItems, {
      'id': 'item-001',
      'order_id': 'so-1001',
      'product_id': 'prod-001',
      'quantity': 2,
      'unit_price': 85000.0,
      'customization_notes': 'دهان أستر إيطالي بندقي، قشرة أرو مفرودة بدقة',
    });

    await db.insert(DatabaseTables.tableOrderItems, {
      'id': 'item-002',
      'order_id': 'so-1002',
      'product_id': 'prod-002',
      'quantity': 3,
      'unit_price': 72000.0,
      'customization_notes':
          'كراسي سفرة تنجيد جلد مقلوب زيتي ورخام كرارا طبيعي',
    });

    // Populate remaining to ensure:
    // In Production total = 34
    // Total Orders = 128
    // 3 inProduction detailed inserted above -> insert 31 more inProduction
    final batch = db.batch();
    for (int i = 1; i <= 31; i++) {
      final id = 'so-inprod-$i';
      final seq = 1046 + i;
      batch.insert(DatabaseTables.tableSalesOrders, {
        'id': id,
        'order_number': 'SO-2026-$seq',
        'customer_id': i % 2 == 0 ? 'cust-001' : 'cust-002',
        'total_amount': 55000.0 + (i * 1200),
        'advance_payment': 30000.0,
        'remaining_balance': 25000.0 + (i * 1200),
        'status': 'inProduction',
        'order_date': '2026-10-02T08:00:00',
        'promised_delivery_date': '2026-10-29T16:00:00',
        'notes': 'أمر تشغيل قيد المراحل الإنتاجية - ورش دمياط والمنصورة',
      });
      batch.insert(DatabaseTables.tableOrderItems, {
        'id': 'item-inprod-$i',
        'order_id': id,
        'product_id': i % 3 == 0
            ? 'prod-003'
            : (i % 2 == 0 ? 'prod-002' : 'prod-001'),
        'quantity': 1,
        'unit_price': 55000.0 + (i * 1200),
        'customization_notes': 'مواصفات قياسية معتمدة',
      });
    }

    // Now insert completed/delivered orders so that total orders = 128
    // We already have 5 detailed orders + 31 batch = 36 total orders.
    // 128 - 36 = 92 orders to insert.
    for (int i = 1; i <= 92; i++) {
      final id = 'so-comp-$i';
      final seq = 1077 + i;
      final isDelivered = i % 2 == 0;
      batch.insert(DatabaseTables.tableSalesOrders, {
        'id': id,
        'order_number': 'SO-2026-$seq',
        'customer_id': i % 4 == 0
            ? 'cust-004'
            : (i % 3 == 0 ? 'cust-003' : 'cust-001'),
        'total_amount': 60000.0 + (i * 800),
        'advance_payment': 60000.0 + (i * 800),
        'remaining_balance': 0.0,
        'status': isDelivered ? 'delivered' : 'readyForDelivery',
        'order_date': '2026-08-15T09:00:00',
        'promised_delivery_date': '2026-09-10T15:00:00',
        'notes': 'طلب منتهي ومسلم بالكامل مع شهادة الضمان ومحضر الاستلام POD.',
      });
    }
    await batch.commit(noResult: true);

    // 6. Seed Manufacturing Order & Routing Work Centers for MO-2026-0889
    await db.insert(DatabaseTables.tableManufacturingOrders, {
      'id': 'mo-001',
      'mo_number': 'MO-2026-0889',
      'sales_order_id': 'so-1001',
      'product_id': 'prod-001',
      'bom_id': 'bom-001',
      'quantity': 2,
      'status': 'inProgress',
      'start_date': '2026-10-02T08:00:00',
      'target_date': '2026-10-24T18:00:00',
      'estimated_cost': 93600.0,
      'actual_cost': 96200.0,
    });

    // 6 Routing Steps (Work Centers)
    final workOrders = [
      {
        'id': 'wo-001',
        'mo_id': 'mo-001',
        'step_number': 1,
        'work_center': 'carpentry',
        'assigned_artisan': 'الأسطى حسني الدسوقي',
        'status': 'completed',
        'planned_hours': 36.0,
        'actual_hours': 35.5,
        'notes':
            'تم قص الشاسيهات وتجميع الهياكل بنجاح مع مطابقة زوايا النقر واللسان.',
      },
      {
        'id': 'wo-002',
        'mo_id': 'mo-001',
        'step_number': 2,
        'work_center': 'cncMachining',
        'assigned_artisan': 'م. أحمد شلبي',
        'status': 'completed',
        'planned_hours': 14.0,
        'actual_hours': 13.0,
        'notes':
            'تفريغ ونحت حلايا الأويمة والرسم الهندسي على ماكينة 5-Axis CNC.',
      },
      {
        'id': 'wo-003',
        'mo_id': 'mo-001',
        'step_number': 3,
        'work_center': 'prepSanding',
        'assigned_artisan': 'الأسطى فريد البنا',
        'status': 'completed',
        'planned_hours': 24.0,
        'actual_hours': 26.0,
        'notes': 'كبس قشرة الأرو الطبيعي وصنفرة دقيقة بحبيبات 180 ثم 320.',
      },
      {
        'id': 'wo-004',
        'mo_id': 'mo-001',
        'step_number': 4,
        'work_center': 'paintingFinishing',
        'assigned_artisan': 'المعلم شعبان رضوان',
        'status': 'inProgress',
        'planned_hours': 40.0,
        'actual_hours': 28.0,
        'notes':
            'تطبيق أساس البولي يوريثان وتعتيق الأستر باللون البندقي الفاخر.',
      },
      {
        'id': 'wo-005',
        'mo_id': 'mo-001',
        'step_number': 5,
        'work_center': 'upholstery',
        'assigned_artisan': 'الأسطى رامي السعيد',
        'status': 'pending',
        'planned_hours': 18.0,
        'actual_hours': 0.0,
        'notes': 'تنجيد كابوتينيه رأس السرير مع إسفنج كثافة 33.',
      },
      {
        'id': 'wo-006',
        'mo_id': 'mo-001',
        'step_number': 6,
        'work_center': 'assembly',
        'assigned_artisan': 'فريق التركيبات 1',
        'status': 'pending',
        'planned_hours': 16.0,
        'actual_hours': 0.0,
        'notes':
            'تجميع الأدراج، مفصلات بلوم، والفحص النهائي قبل التغليف بالكرتون والفوم.',
      },
    ];

    for (final wo in workOrders) {
      await db.insert(DatabaseTables.tableWorkOrders, wo);
    }

    // 7. Seed Quality Checks
    await db.insert(DatabaseTables.tableQualityChecks, {
      'id': 'qc-001',
      'mo_id': 'mo-001',
      'work_order_id': 'wo-003',
      'inspector_name': 'م. طارق العشري (مهندس الجودة)',
      'result': 'passed',
      'defect_code': 'NONE',
      'notes':
          'مستوى استواء القشرة واللحامات مطابق تماماً لرسومات المكتب الفني.',
      'timestamp': '2026-10-06T14:30:00',
    });

    // 8. Seed Cost Ledgers
    final costEntries = [
      {
        'id': 'cost-001',
        'mo_id': 'mo-001',
        'cost_category': 'rawMaterial',
        'amount': 54200.0,
        'description':
            'صرف أخشاب زان وألواح MDF وقشرة أرو حسب أمر الصرف رقم MO-889',
        'timestamp': '2026-10-02T12:00:00',
      },
      {
        'id': 'cost-002',
        'mo_id': 'mo-001',
        'cost_category': 'directLabor',
        'amount': 22500.0,
        'description': 'أجور مراحل النجارة والتفريغ والصنفرة',
        'timestamp': '2026-10-06T18:00:00',
      },
      {
        'id': 'cost-003',
        'mo_id': 'mo-001',
        'cost_category': 'machineTime',
        'amount': 11500.0,
        'description': 'استهلاك ماكينات CNC ومكبس القشرة الحراري',
        'timestamp': '2026-10-05T17:00:00',
      },
      {
        'id': 'cost-004',
        'mo_id': 'mo-001',
        'cost_category': 'indirectOverhead',
        'amount': 8000.0,
        'description': 'طاقة كهربائية ومرافق المصنع موزعة على أمر التشغيل',
        'timestamp': '2026-10-06T19:00:00',
      },
    ];

    for (final cost in costEntries) {
      await db.insert(DatabaseTables.tableCostLedgers, cost);
    }
  }
}
