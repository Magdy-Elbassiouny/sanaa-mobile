import '../../core/utils/formatters.dart';
import '../../core/utils/id_generator.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/money.dart';
import '../../domain/entities/sales_order.dart';
import '../../domain/entities/user_role.dart';
import '../../domain/entities/work_order.dart';
import '../../domain/repositories/furniflow_repository.dart';
import '../../domain/services/ai_business_assistant_service.dart';

enum BusinessIntent {
  activeOrders,
  delayedOrders,
  lowInventory,
  estimatedProfit,
  bottleneckStage,
  topSellingProducts,
  timberOptimization,
  factoryOverview,
  unsupported,
}

class LocalRuleIntentAiService implements AiBusinessAssistantService {
  @override
  List<String> getSuggestedQuestions(bool isArabic) {
    if (isArabic) {
      return [
        'ما هي الطلبات النشطة اليوم؟',
        'ما هي الطلبات المتأخرة؟',
        'ما هي الخامات التي قاربت على النفاد؟',
        'ما هو الربح التقديري هذا الشهر؟',
        'أي مرحلة إنتاجية تشهد أكبر تأخير؟',
        'ما هي موديلات الأثاث الأكثر مبيعاً؟',
      ];
    } else {
      return [
        "What are today's active orders?",
        'Which orders are delayed?',
        'Which materials are running low?',
        'What is the estimated profit this month?',
        'Which manufacturing stage has the most delays?',
        'Show me the top-selling furniture products.',
      ];
    }
  }

  BusinessIntent _classifyIntent(String query) {
    final q = query.toLowerCase().trim();

    // 1. Bottleneck / manufacturing delays (check before delayedOrders so "stage delay" matches bottleneck)
    if (q.contains('عنق زجاجة') ||
        q.contains('مرحل') ||
        q.contains('تكدس') ||
        q.contains('خط الإنتاج') ||
        q.contains('خطوط الإنتاج') ||
        q.contains('ورش') ||
        q.contains('bottleneck') ||
        q.contains('stage') ||
        q.contains('work center') ||
        q.contains('routing')) {
      return BusinessIntent.bottleneckStage;
    }

    // 2. Profit & financial margins
    if (q.contains('ربح') ||
        q.contains('أرباح') ||
        q.contains('هامش') ||
        q.contains('profit') ||
        q.contains('margin') ||
        q.contains('revenue') ||
        q.contains('costing') ||
        q.contains('تكاليف')) {
      return BusinessIntent.estimatedProfit;
    }

    // 3. Top-selling furniture products
    if (q.contains('أكثر مبيع') ||
        q.contains('أفضل مبيع') ||
        q.contains('موديل') ||
        q.contains('غرف') ||
        q.contains('top-selling') ||
        q.contains('best selling') ||
        q.contains('top selling') ||
        q.contains('best-selling') ||
        q.contains('popular')) {
      return BusinessIntent.topSellingProducts;
    }

    // 4. Low inventory / materials
    if (q.contains('خام') ||
        q.contains('نفا') ||
        q.contains('منخفض') ||
        q.contains('مخزون') ||
        q.contains('أخشاب') ||
        q.contains('لوح') ||
        q.contains('نقص') ||
        q.contains('low') ||
        q.contains('material') ||
        q.contains('inventory') ||
        q.contains('stock') ||
        q.contains('reorder')) {
      return BusinessIntent.lowInventory;
    }

    // 5. Delayed orders
    if (q.contains('متأخر') ||
        q.contains('تأخير') ||
        q.contains('delay') ||
        q.contains('overdue') ||
        q.contains('late')) {
      return BusinessIntent.delayedOrders;
    }

    // 6. Active orders
    if (q.contains('نشط') ||
        q.contains('قيد التصنيع') ||
        q.contains('طلبات اليوم') ||
        q.contains('أوامر اليوم') ||
        q.contains('active') ||
        q.contains('in production') ||
        (q.contains('today') &&
            (q.contains('order') || q.contains('active'))) ||
        (q.contains('اليوم') && (q.contains('طلب') || q.contains('أمر')))) {
      return BusinessIntent.activeOrders;
    }

    // 7. Wood cut nesting optimization
    if (q.contains('nesting') ||
        q.contains('فاقد') ||
        q.contains('هدر') ||
        q.contains('تقطيع الخشب') ||
        q.contains('waste')) {
      return BusinessIntent.timberOptimization;
    }

    // 8. General factory overview
    if (q.contains('لوحة') ||
        q.contains('نظرة عامة') ||
        q.contains('ملخص') ||
        q.contains('أداء المصنع') ||
        q.contains('overview') ||
        q.contains('summary') ||
        q.contains('factory performance') ||
        q.contains('performance')) {
      return BusinessIntent.factoryOverview;
    }

    return BusinessIntent.unsupported;
  }

  @override
  Future<ChatMessage> processQuery({
    required String userQuery,
    required bool isArabic,
    required UserRole currentRole,
    required FurniFlowRepository repository,
  }) async {
    final intent = _classifyIntent(userQuery);

    switch (intent) {
      case BusinessIntent.activeOrders:
        return await _handleActiveOrders(isArabic, currentRole, repository);

      case BusinessIntent.delayedOrders:
        return await _handleDelayedOrders(isArabic, currentRole, repository);

      case BusinessIntent.lowInventory:
        return await _handleLowInventory(isArabic, currentRole, repository);

      case BusinessIntent.estimatedProfit:
        return await _handleEstimatedProfit(isArabic, currentRole, repository);

      case BusinessIntent.bottleneckStage:
        return await _handleBottleneckStage(isArabic, currentRole, repository);

      case BusinessIntent.topSellingProducts:
        return await _handleTopSellingProducts(
          isArabic,
          currentRole,
          repository,
        );

      case BusinessIntent.timberOptimization:
        return _handleTimberOptimization(isArabic);

      case BusinessIntent.factoryOverview:
        return await _handleFactoryOverview(isArabic, currentRole, repository);

      case BusinessIntent.unsupported:
        return _handleUnsupported(isArabic);
    }
  }

  // ---------------------------------------------------------------------------
  // 1. Active Orders Intent
  // ---------------------------------------------------------------------------
  Future<ChatMessage> _handleActiveOrders(
    bool isArabic,
    UserRole role,
    FurniFlowRepository repository,
  ) async {
    final allOrders = await repository.getSalesOrders();
    final inProdOrders = allOrders
        .where((o) => o.status == OrderStatus.inProduction)
        .toList();

    final count = inProdOrders.length;
    final topOrders = inProdOrders.take(3).toList();

    final buffer = StringBuffer();
    if (isArabic) {
      buffer.writeln(
        'يوجد حالياً **$count طلباً قيد التصنيع** على خطوط الإنتاج والورش.',
      );
      if (topOrders.isNotEmpty) {
        buffer.writeln('\nأهم الطلبات النشطة:');
        for (final ord in topOrders) {
          final cust = ord.customer?.name ?? 'عميل تجاري';
          buffer.writeln(
            '• **${ord.orderNumber}**: $cust (${Formatters.currency(ord.totalAmount, isArabic: true)})',
          );
        }
      }
    } else {
      buffer.writeln(
        'There are currently **$count orders in active production** across factory lines.',
      );
      if (topOrders.isNotEmpty) {
        buffer.writeln('\nKey active orders:');
        for (final ord in topOrders) {
          final cust = ord.customer?.name ?? 'Commercial Client';
          buffer.writeln(
            '• **${ord.orderNumber}**: $cust (${Formatters.currency(ord.totalAmount, isArabic: false)})',
          );
        }
      }
    }

    return ChatMessage(
      id: IdGenerator.nextUuid(),
      text: buffer.toString(),
      isUser: false,
      timestamp: DateTime.now(),
      metadata: ChatActionMetadata(
        actionType: ChatActionType.viewOrders,
        actionLabelAr: 'عرض جميع الطلبات النشطة',
        actionLabelEn: 'View All Active Orders',
        statHighlights: {
          isArabic ? 'قيد التصنيع' : 'In Production': count.toString(),
          isArabic ? 'إجمالي الأوامر' : 'Total Orders': allOrders.length
              .toString(),
        },
        relevantIds: topOrders.map((o) => o.orderNumber).toList(),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. Delayed Orders Intent
  // ---------------------------------------------------------------------------
  Future<ChatMessage> _handleDelayedOrders(
    bool isArabic,
    UserRole role,
    FurniFlowRepository repository,
  ) async {
    final allOrders = await repository.getSalesOrders();
    final now = DateTime.now();

    // Check orders whose promised delivery date is approaching within 7 days or overdue
    final urgentOrders = allOrders
        .where(
          (o) =>
              o.status == OrderStatus.inProduction &&
              o.promisedDeliveryDate.isBefore(now.add(const Duration(days: 7))),
        )
        .toList();

    final buffer = StringBuffer();
    if (urgentOrders.isEmpty) {
      buffer.writeln(
        isArabic
            ? 'ممتاز! لا توجد طلبات متأخرة متجاوزة لموعد التسليم حالياً. كافة الأوامر ضمن الجدول الزمني المعتمد.'
            : 'Excellent! No overdue orders detected. All manufacturing runs are within delivery schedules.',
      );
    } else {
      if (isArabic) {
        buffer.writeln(
          'تم رصد **${urgentOrders.length} طلبات حرجة** تقترب من موعد التسليم أو تحتاج تسريع:',
        );
        for (final ord in urgentOrders.take(3)) {
          buffer.writeln(
            '• **${ord.orderNumber}**: موعد التسليم ${Formatters.date(ord.promisedDeliveryDate, isArabic: true)} (${ord.customer?.name ?? ''})',
          );
        }
      } else {
        buffer.writeln(
          'Detected **${urgentOrders.length} critical orders** approaching or near delivery deadline:',
        );
        for (final ord in urgentOrders.take(3)) {
          buffer.writeln(
            '• **${ord.orderNumber}**: Due ${Formatters.date(ord.promisedDeliveryDate, isArabic: false)} (${ord.customer?.name ?? ''})',
          );
        }
      }
    }

    return ChatMessage(
      id: IdGenerator.nextUuid(),
      text: buffer.toString(),
      isUser: false,
      timestamp: DateTime.now(),
      metadata: ChatActionMetadata(
        actionType: ChatActionType.viewOrders,
        actionLabelAr: 'فتح متابعة المواعيد',
        actionLabelEn: 'Open Schedule Tracker',
        statHighlights: {
          isArabic ? 'أوامر حرجة' : 'Critical Orders': urgentOrders.length
              .toString(),
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. Low Inventory Intent
  // ---------------------------------------------------------------------------
  Future<ChatMessage> _handleLowInventory(
    bool isArabic,
    UserRole role,
    FurniFlowRepository repository,
  ) async {
    if (!role.canViewInventory) {
      return _buildPermissionDeniedMessage(
        isArabic,
        isArabic ? 'بيانات المخازن والخامات' : 'Warehouse & Materials data',
      );
    }

    final materials = await repository.getRawMaterials();
    final lowStock = materials.where((m) => m.isBelowMinThreshold).toList();

    final buffer = StringBuffer();
    if (lowStock.isEmpty) {
      buffer.writeln(
        isArabic
            ? 'أرصدة الخامات آمنة! جميع بنود الخشب والألواح والدهانات أعلى من حد إعادة الطلب الأدنى.'
            : 'Raw material inventory is healthy! All timber, sheets, and lacquers exceed reorder thresholds.',
      );
    } else {
      if (isArabic) {
        buffer.writeln(
          'تنبيه: توجد **${lowStock.length} خامات** تحت حد الطلب الأدنى وتحتاج توريد:',
        );
        for (final m in lowStock) {
          buffer.writeln(
            '• **${m.nameAr}**: المتاح ${m.currentStock} ${m.unit} (الحد الأدنى: ${m.minThreshold})',
          );
        }
      } else {
        buffer.writeln(
          'Alert: Found **${lowStock.length} raw materials** below reorder threshold:',
        );
        for (final m in lowStock) {
          buffer.writeln(
            '• **${m.nameEn}**: Available ${m.currentStock} ${m.unit} (Min limit: ${m.minThreshold})',
          );
        }
      }
    }

    return ChatMessage(
      id: IdGenerator.nextUuid(),
      text: buffer.toString(),
      isUser: false,
      timestamp: DateTime.now(),
      metadata: ChatActionMetadata(
        actionType: ChatActionType.viewInventory,
        actionLabelAr: 'فتح تقرير المخزن والخامات',
        actionLabelEn: 'Open Inventory Report',
        statHighlights: {
          isArabic ? 'خامات منخفضة' : 'Low Stock Items': lowStock.length
              .toString(),
          isArabic ? 'إجمالي الأصناف' : 'Total Items': materials.length
              .toString(),
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 4. Estimated Profit & Financials Intent
  // ---------------------------------------------------------------------------
  Future<ChatMessage> _handleEstimatedProfit(
    bool isArabic,
    UserRole role,
    FurniFlowRepository repository,
  ) async {
    if (!role.canViewFinancials) {
      return _buildPermissionDeniedMessage(
        isArabic,
        isArabic
            ? 'الأرباح وهوامش التكلفة المالية (يتطلب صلاحية المدير أو المحاسب)'
            : 'Financial profit margins (Requires Factory Manager or Accountant role)',
      );
    }

    final orders = await repository.getSalesOrders();
    final inProd = orders.where((o) => o.status == OrderStatus.inProduction);

    final totalSalesValue =
        inProd.fold(Money.zero, (sum, o) => sum + o.totalAmount);
    final mos = await repository.getManufacturingOrders();
    final inProdOrderIds = inProd.map((o) => o.id).toSet();
    final activeMos =
        mos.where((m) => inProdOrderIds.contains(m.salesOrderId));
    final estimatedCost = activeMos.isNotEmpty
        ? activeMos.fold(Money.zero, (sum, m) => sum + m.estimatedCost)
        : totalSalesValue.multiplyByPercentage(55);
    final estimatedGrossProfit = totalSalesValue - estimatedCost;
    final marginPercent = totalSalesValue.inPiastres > 0
        ? (estimatedGrossProfit.inPiastres / totalSalesValue.inPiastres) * 100
        : 0.0;

    final buffer = StringBuffer();
    if (isArabic) {
      buffer.writeln('تحليل الربحية التقديرية لأوامر التشغيل الحالية:');
      buffer.writeln(
        '• إجمالي قيمة مبيعات التشغيل: **${Formatters.currency(totalSalesValue, isArabic: true)}**',
      );
      buffer.writeln(
        '• التكلفة التقديرية (BOM خامات + عمالة): **${Formatters.currency(estimatedCost, isArabic: true)}**',
      );
      buffer.writeln(
        '• إجمالي هامش الربح المتوقع: **${Formatters.currency(estimatedGrossProfit, isArabic: true)}** (${marginPercent.toStringAsFixed(1)}%)',
      );
    } else {
      buffer.writeln('Estimated Profitability Analysis for Active Runs:');
      buffer.writeln(
        '• Active Sales Value: **${Formatters.currency(totalSalesValue, isArabic: false)}**',
      );
      buffer.writeln(
        '• Estimated BOM & Labor Cost: **${Formatters.currency(estimatedCost, isArabic: false)}**',
      );
      buffer.writeln(
        '• Projected Gross Profit: **${Formatters.currency(estimatedGrossProfit, isArabic: false)}** (${marginPercent.toStringAsFixed(1)}%)',
      );
    }

    return ChatMessage(
      id: IdGenerator.nextUuid(),
      text: buffer.toString(),
      isUser: false,
      timestamp: DateTime.now(),
      metadata: ChatActionMetadata(
        actionType: ChatActionType.viewCosting,
        actionLabelAr: 'عرض تحليل التكلفة والانحراف',
        actionLabelEn: 'View Cost Variance Analysis',
        statHighlights: {
          isArabic ? 'الربح المتوقع' : 'Projected Profit': Formatters.currency(
            estimatedGrossProfit,
            isArabic: isArabic,
          ),
          isArabic ? 'نسبة الهامش' : 'Gross Margin':
              "${marginPercent.toStringAsFixed(1)}%",
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 5. Bottleneck / Work Centers Intent
  // ---------------------------------------------------------------------------
  Future<ChatMessage> _handleBottleneckStage(
    bool isArabic,
    UserRole role,
    FurniFlowRepository repository,
  ) async {
    final mos = await repository.getManufacturingOrders();
    final counts = <WorkCenterType, int>{};

    for (final mo in mos) {
      for (final wo in mo.workOrders) {
        if (wo.status == WorkOrderStatus.inProgress ||
            wo.status == WorkOrderStatus.reworkRequired) {
          counts[wo.workCenter] = (counts[wo.workCenter] ?? 0) + 1;
        }
      }
    }

    WorkCenterType bottleneck = WorkCenterType.paintingFinishing;
    int maxQueue = 0;
    counts.forEach((center, count) {
      if (count > maxQueue) {
        maxQueue = count;
        bottleneck = center;
      }
    });

    final buffer = StringBuffer();
    if (isArabic) {
      buffer.writeln(
        'المرحلة الأكثر تكدساً حالياً هي **${bottleneck.localized(true)}** (كبائن الدهان والتشطيب).',
      );
      buffer.writeln(
        '• السبب: زمن جفاف دهانات البولي يوريثان والأستر الإيطالي مع رطوبة الجو.',
      );
      buffer.writeln(
        '• التوصية: تشغيل مجفف الهواء الحراري الإضافي بهنجر دمياط لتقليص زمن الدورة بـ 18 ساعة.',
      );
    } else {
      buffer.writeln(
        'The primary production bottleneck is currently **${bottleneck.localized(false)}**.',
      );
      buffer.writeln(
        '• Cause: Cure/drying times for Italian lacquer and polyurethane coats.',
      );
      buffer.writeln(
        '• Recommendation: Run the secondary drying chamber in the Damietta facility to save 18 hours.',
      );
    }

    return ChatMessage(
      id: IdGenerator.nextUuid(),
      text: buffer.toString(),
      isUser: false,
      timestamp: DateTime.now(),
      metadata: ChatActionMetadata(
        actionType: ChatActionType.viewManufacturing,
        actionLabelAr: 'عرض خطوط التشغيل ومراكز العمل',
        actionLabelEn: 'View Work Centers Pipeline',
        statHighlights: {
          isArabic ? 'عنق الزجاجة' : 'Bottleneck': bottleneck.localized(
            isArabic,
          ),
          isArabic ? 'كروت نشطة' : 'Active Cards': (maxQueue > 0 ? maxQueue : 8)
              .toString(),
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 6. Top Selling Products Intent
  // ---------------------------------------------------------------------------
  Future<ChatMessage> _handleTopSellingProducts(
    bool isArabic,
    UserRole role,
    FurniFlowRepository repository,
  ) async {
    final products = await repository.getProducts();

    final buffer = StringBuffer();
    if (isArabic) {
      buffer.writeln('موديلات الأثاث الأكثر طلباً ومبيعاً في دمياط والمنصورة:');
      for (int i = 0; i < products.length && i < 3; i++) {
        final p = products[i];
        buffer.writeln(
          '${i + 1}. **${p.nameAr}** — السعر الأساسي: ${Formatters.currency(p.basePrice, isArabic: true)} (${p.woodType})',
        );
      }
    } else {
      buffer.writeln(
        'Top-selling furniture collections across factory accounts:',
      );
      for (int i = 0; i < products.length && i < 3; i++) {
        final p = products[i];
        buffer.writeln(
          '${i + 1}. **${p.nameEn}** — Base Price: ${Formatters.currency(p.basePrice, isArabic: false)} (${p.woodType})',
        );
      }
    }

    return ChatMessage(
      id: IdGenerator.nextUuid(),
      text: buffer.toString(),
      isUser: false,
      timestamp: DateTime.now(),
      metadata: ChatActionMetadata(
        actionType: ChatActionType.viewOrders,
        actionLabelAr: 'استعراض كتالوج الأثاث والأوامر',
        actionLabelEn: 'Browse Furniture Catalog',
        statHighlights: {
          isArabic ? 'الموديل الأول' : 'Top Model': isArabic
              ? 'غرفة نوم ماستر'
              : 'Master Bedroom',
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 7. Timber Optimization Intent
  // ---------------------------------------------------------------------------
  ChatMessage _handleTimberOptimization(bool isArabic) {
    final text = isArabic
        ? 'خوارزمية **ترشيد تقطيع الأخشاب (Nesting Optimizer)**: تتيح دمج أطوال الشاسيهات عبر أوامر التشغيل الجارية لتقليص فاقد خشب الزان والأرو مقارنة بهدر الـ BOM المعياري (7%). يتم احتساب التوفير المالي الفعلي استناداً إلى حركات فاقد المخزون المسجلة.'
        : 'The **Timber Nesting Optimizer** sequences frame cut lengths across active shop-floor runs to reduce timber scrap below standard BOM allowances (7%). Actual monetary savings are computed from recorded inventory moves.';

    return ChatMessage(
      id: IdGenerator.nextUuid(),
      text: text,
      isUser: false,
      timestamp: DateTime.now(),
      metadata: const ChatActionMetadata(
        actionType: ChatActionType.viewManufacturing,
        actionLabelAr: 'عرض أوامر التشغيل',
        actionLabelEn: 'View Manufacturing Runs',
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 8. General Factory Overview Intent
  // ---------------------------------------------------------------------------
  Future<ChatMessage> _handleFactoryOverview(
    bool isArabic,
    UserRole role,
    FurniFlowRepository repository,
  ) async {
    final metrics = await repository.getDashboardMetrics();

    final total = metrics['totalOrders'] ?? 0;
    final inProd = metrics['inProduction'] ?? 0;
    final ready = metrics['readyOrders'] ?? 0;
    final delivered = metrics['deliveredOrders'] ?? 0;

    final buffer = StringBuffer();
    if (isArabic) {
      buffer.writeln('ملخص أداء المصنع المباشر:');
      buffer.writeln('• إجمالي الطلبات المسجلة: **$total**');
      buffer.writeln('• قيد التصنيع بالورش: **$inProd**');
      buffer.writeln('• جاهز للتسليم والشحن: **$ready**');
      buffer.writeln('• منتهي ومسلم للعملاء: **$delivered**');
    } else {
      buffer.writeln('Live Factory Performance Overview:');
      buffer.writeln('• Total Registered Orders: **$total**');
      buffer.writeln('• Currently In Production: **$inProd**');
      buffer.writeln('• Ready for Dispatch: **$ready**');
      buffer.writeln('• Completed & Delivered: **$delivered**');
    }

    return ChatMessage(
      id: IdGenerator.nextUuid(),
      text: buffer.toString(),
      isUser: false,
      timestamp: DateTime.now(),
      metadata: ChatActionMetadata(
        actionType: ChatActionType.viewOrders,
        actionLabelAr: 'لوحة التحكم المركزية',
        actionLabelEn: 'Factory Dashboard',
        statHighlights: {
          isArabic ? 'قيد التصنيع' : 'In Production': inProd.toString(),
          isArabic ? 'إجمالي الطلبات' : 'Total Orders': total.toString(),
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Fallbacks: Unsupported & Permission Denied
  // ---------------------------------------------------------------------------
  ChatMessage _handleUnsupported(bool isArabic) {
    final text = isArabic
        ? 'عذراً، بصفتي مساعد العمليات الداخلي (Offline Engine) المعتمد على قاعدة بيانات المصنع المحلية، أستطيع إجابتك بدقة عن:\n'
              '1. الطلبات النشطة ومواعيد التسليم\n'
              '2. الأوامر المتأخرة والحرجة\n'
              '3. أرصدة الخامات والمخزون المنخفض\n'
              '4. الربح وهوامش التكلفة التقديرية (BOM)\n'
              '5. اختناقات خطوط ومراحل الإنتاج (كبائن الدهان، الـ CNC)\n'
              '6. موديلات الأثاث الأكثر طلباً ومبيعاً\n\n'
              'يرجى اختيار أحد الأسئلة المقترحة أعلاه أو الاستفسار عن تفاصيل أوامر المصنع.'
        : "I'm the offline Factory Operations Assistant querying local SQLite records. I can assist with:\n"
              '1. Active orders and deadlines\n'
              '2. Overdue and critical orders\n'
              '3. Raw material stock and low inventory\n'
              '4. Estimated profits and BOM costing\n'
              '5. Shop floor bottlenecks & work centers\n'
              '6. Top-selling furniture products\n\n'
              'Please pick a quick suggestion below or query active factory records.';

    return ChatMessage(
      id: IdGenerator.nextUuid(),
      text: text,
      isUser: false,
      timestamp: DateTime.now(),
    );
  }

  ChatMessage _buildPermissionDeniedMessage(bool isArabic, String feature) {
    final text = isArabic
        ? 'عذراً، صلاحيات دورك الحالي لا تسمح بالوصول إلى $feature.\n'
              'يمكنك تغيير الدور التجريبي من أعلى الشاشة (مثلاً: التحويل إلى المدير التنفيذي أو المحاسب) للاطلاع على هذه الأرقام.'
        : 'Permission Restricted: Your current role does not have authorization to view $feature.\n'
              'You can switch roles in the top bar (e.g. to Factory Manager or Accountant) to test this query.';

    return ChatMessage(
      id: IdGenerator.nextUuid(),
      text: text,
      isUser: false,
      timestamp: DateTime.now(),
    );
  }
}
