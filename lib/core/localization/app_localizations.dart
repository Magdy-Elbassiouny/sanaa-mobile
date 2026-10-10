import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('ar'));
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  bool get isArabic => locale.languageCode == 'ar';

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'app_title': 'FURNIFLOW AI',
      'factory_dashboard': 'Factory Dashboard',
      'in_production': 'In Production',
      'total_orders': 'Total Orders',
      'create_new_order': 'Create New Order +',
      'completed_orders': 'Completed Orders',
      'ready_delivery': 'Ready for Delivery',
      'active_work_orders': 'Active Work Orders',
      'timber_inventory': 'Raw Timber Stock',
      'recent_orders': 'Recent Orders',
      'production_pipeline': 'Production Pipeline',
      'view_all': 'View All',
      'search_orders': 'Search orders, customers...',
      'filter_status': 'Filter Status',
      'order_id': 'Order ID',
      'customer': 'Customer',
      'product': 'Product',
      'status': 'Status',
      'due_date': 'Due Date',
      'total_price': 'Total Price',
      'advance_paid': 'Advance Paid',
      'remaining_balance': 'Remaining',
      'carpentry': 'Carpentry',
      'cnc_machining': 'CNC Machining',
      'prep_sanding': 'Prep & Sanding',
      'painting_finishing': 'Finishing & Lacquer',
      'upholstery': 'Upholstery',
      'assembly': 'Final Assembly',
      'quality_control': 'Quality Control',
      'qc_passed': 'QC Passed',
      'qc_rework': 'Rework Required',
      'cost_variance': 'Cost Variance',
      'estimated_cost': 'Estimated Cost',
      'actual_cost': 'Actual Cost',
      'ai_insights': 'Smart AI Insights',
      'language': 'Language',
      'arabic': 'العربية (Arabic)',
      'english': 'English',
      'switch_theme': 'Toggle Theme',
      'settings': 'Settings',
      'save': 'Save',
      'cancel': 'Cancel',
      'success': 'Success',
      'confirm': 'Confirm',
      'close': 'Close',
      'no_data': 'No data available',
      'quantity': 'Quantity',
      'wood_type': 'Wood Type',
      'dimensions': 'Dimensions',
      'notes': 'Notes',
      'new_order_title': 'New Furniture Sales Order',
      'customer_name': 'Customer Name',
      'customer_phone': 'Phone Number',
      'customer_city': 'City / Industrial Zone',
      'damietta': 'Damietta',
      'mansoura': 'Mansoura',
      'cairo': 'Cairo',
      'select_product': 'Select Furniture Model',
      'order_created_success':
          'Order created successfully and scheduled for production!',
      'start_production': 'Start Production',
      'advance_amount': 'Advance Payment (EGP)',
      'inventory_status': 'Inventory & Raw Materials',
      'material_name': 'Material Name',
      'stock_level': 'Available Stock',
      'min_alert': 'Reorder Level',
      'cost_per_unit': 'Unit Cost',
      'adjust_stock': 'Adjust Stock',
      'add_material': 'Add Material',
      'ai_timber_optimization': 'Wood Nesting & Cut Optimization',
      'ai_bottleneck_alert': 'Shop Floor Bottleneck Detected',
      'ai_cost_warning': 'Material Cost Variance Alert',
      'dashboard_error_title': "Couldn't load dashboard data",
      'dashboard_error_hint': 'Check the local database and try again.',
      'retry': 'Retry',
      'no_orders_yet': 'No orders yet',
      'no_orders_hint': 'Create your first order to start tracking production.',
      'create_first_order': 'Create First Order',
      'delayed_orders': 'Delayed Orders',
      'low_stock_materials': 'Low-Stock Materials',
      'delayed_orders_alert':
          'Orders past their promised delivery date: {count}',
      'review_orders': 'Review orders',
      'ai_business_assistant': 'AI Business Assistant',
      'explore_material_savings': 'Explore Material Saving Opportunities',
      'explore_material_savings_hint':
          'Review cut-optimization recommendations for active batches.',
      'open_menu': 'Open navigation menu',
      'more_options': 'More options',
      'switch_language': 'التحويل للعربية',
      'light_mode': 'Light Mode',
      'dark_mode': 'Dark Mode',
    },
    'ar': {
      'app_title': 'فورنيفلو للذكاء الصناعي',
      'factory_dashboard': 'لوحة تحكم المصنع',
      'in_production': 'قيد التصنيع',
      'total_orders': 'إجمالي الطلبات',
      'create_new_order': 'إنشاء طلب جديد +',
      'completed_orders': 'أوامر مكتملة',
      'ready_delivery': 'جاهز للتسليم',
      'active_work_orders': 'كروت التشغيل النشطة',
      'timber_inventory': 'مخزون الأخشاب الخام',
      'recent_orders': 'أحدث طلبات التصنيع',
      'production_pipeline': 'مسار خطوط الإنتاج',
      'view_all': 'عرض الكل',
      'search_orders': 'بحث بالرقم أو اسم العميل...',
      'filter_status': 'تصفية الحالة',
      'order_id': 'رقم الطلب',
      'customer': 'العميل',
      'product': 'الموديل / الصنف',
      'status': 'الحالة',
      'due_date': 'تاريخ التسليم',
      'total_price': 'إجمالي السعر',
      'advance_paid': 'العربون المدفوع',
      'remaining_balance': 'المتبقي',
      'carpentry': 'النجارة وهيكل الشاسيه',
      'cnc_machining': 'التفريغ وماكينات CNC',
      'prep_sanding': 'التحضير والصنفرة والقشرة',
      'painting_finishing': 'الدهان والتشطيب (أستر/دوكو)',
      'upholstery': 'التنجيد والأقمشة',
      'assembly': 'التجميع النهائي والتغليف',
      'quality_control': 'مراقبة الجودة (QC)',
      'qc_passed': 'مطابق للمواصفات',
      'qc_rework': 'إعادة تشغيل (Rework)',
      'cost_variance': 'انحراف التكلفة الفعلية',
      'estimated_cost': 'التكلفة التقديرية (BOM)',
      'actual_cost': 'التكلفة الفعلية',
      'ai_insights': 'توصيات الذكاء الصناعي',
      'language': 'اللغة',
      'arabic': 'العربية',
      'english': 'English',
      'switch_theme': 'تبديل المظهر',
      'settings': 'الإعدادات',
      'save': 'حفظ',
      'cancel': 'إلغاء',
      'success': 'تم بنجاح',
      'confirm': 'تأكيد',
      'close': 'إغلاق',
      'no_data': 'لا توجد بيانات حالياً',
      'quantity': 'الكمية المطلوبة',
      'wood_type': 'نوع الخشب',
      'dimensions': 'المقاسات (سم)',
      'notes': 'المواصفات والمالحظات',
      'new_order_title': 'تسجيل أمر طلب تصنيع جديد',
      'customer_name': 'اسم العميل / المعرض',
      'customer_phone': 'رقم الهاتف / الواتساب',
      'customer_city': 'المدينة / المنطقة الصناعية',
      'damietta': 'دمياط (شطا / دمياط الجديدة)',
      'mansoura': 'المنصورة (سندوب / طلخا)',
      'cairo': 'القاهرة الكبرى',
      'select_product': 'اختر موديل الأثاث',
      'order_created_success':
          'تم إنشاء أمر الطلب وجدولته على خطوط الإنتاج بنجاح!',
      'start_production': 'بدء التشغيل',
      'advance_amount': 'مبلغ العربون / الدفعة المقدمة (ج.م)',
      'inventory_status': 'حركة المخازن والخامات',
      'material_name': 'اسم الخامة',
      'stock_level': 'الرصيد المتاح',
      'min_alert': 'حد إعادة الطلب',
      'cost_per_unit': 'تكلفة الوحدة',
      'adjust_stock': 'تسوية مخزنية',
      'add_material': 'إضافة خامة',
      'ai_timber_optimization': 'تحسين هدر قص الخشب (Nesting)',
      'ai_bottleneck_alert': 'تنبيه: تكدس في مرحلة الدهانات',
      'ai_cost_warning': 'تنبيه: ارتفاع استهلاك الإسفنج عن المقايسة',
      'dashboard_error_title': 'تعذّر تحميل بيانات لوحة التحكم',
      'dashboard_error_hint': 'تحقق من قاعدة البيانات المحلية ثم أعد المحاولة.',
      'retry': 'إعادة المحاولة',
      'no_orders_yet': 'لا توجد طلبات بعد',
      'no_orders_hint': 'أنشئ أول طلب لبدء متابعة الإنتاج.',
      'create_first_order': 'إنشاء أول طلب',
      'delayed_orders': 'طلبات متأخرة',
      'low_stock_materials': 'خامات تحت حد الطلب',
      'delayed_orders_alert': 'طلبات تجاوزت موعد التسليم المتفق عليه: {count}',
      'review_orders': 'مراجعة الطلبات',
      'ai_business_assistant': 'مساعد الأعمال الذكي',
      'explore_material_savings': 'استكشف فرص توفير الخامات',
      'explore_material_savings_hint':
          'راجع توصيات تحسين القص للدفعات الجارية.',
      'open_menu': 'فتح قائمة التنقل',
      'more_options': 'خيارات أخرى',
      'switch_language': 'Switch to English',
      'light_mode': 'الوضع الفاتح',
      'dark_mode': 'الوضع الداكن',
    },
  };

  String text(String key) {
    final lang = locale.languageCode;
    return _localizedValues[lang]?[key] ??
        _localizedValues['ar']?[key] ??
        _localizedValues['en']?[key] ??
        key;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['ar', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
