enum UserRole {
  factoryManager,
  productionSupervisor,
  warehouseKeeper,
  accountant;

  String localized(bool isArabic) {
    switch (this) {
      case UserRole.factoryManager:
        return isArabic ? 'المدير التنفيذي (صلاحية كاملة)' : 'Factory Manager (Full Access)';
      case UserRole.productionSupervisor:
        return isArabic ? 'مشرف الإنتاج والخطوط' : 'Production Supervisor';
      case UserRole.warehouseKeeper:
        return isArabic ? 'أمين المخزن والخامات' : 'Warehouse Keeper';
      case UserRole.accountant:
        return isArabic ? 'المحاسب المالي والتكاليف' : 'Accountant & Costing';
    }
  }

  bool get canViewFinancials {
    return this == UserRole.factoryManager || this == UserRole.accountant;
  }

  bool get canViewManufacturing {
    return this == UserRole.factoryManager || this == UserRole.productionSupervisor;
  }

  bool get canViewInventory {
    return this == UserRole.factoryManager ||
        this == UserRole.warehouseKeeper ||
        this == UserRole.productionSupervisor;
  }

  bool get canViewOrders {
    return true; // All internal factory roles can query general order statuses
  }

  static UserRole fromString(String val) {
    return UserRole.values.firstWhere(
      (r) => r.name.toLowerCase() == val.toLowerCase(),
      orElse: () => UserRole.factoryManager,
    );
  }
}
