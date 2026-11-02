enum UserRole {
  factoryManager,
  productionSupervisor,
  warehouseKeeper,
  accountant;

  String localized(bool isArabic) {
    switch (this) {
      case UserRole.factoryManager:
        return isArabic
            ? 'المدير التنفيذي (صلاحية كاملة)'
            : 'Factory Manager (Full Access)';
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
    return this == UserRole.factoryManager ||
        this == UserRole.productionSupervisor;
  }

  bool get canViewInventory {
    return this == UserRole.factoryManager ||
        this == UserRole.warehouseKeeper ||
        this == UserRole.productionSupervisor;
  }

  bool get canViewOrders {
    return true; // All internal factory roles can query general order statuses
  }

  bool get canViewQualityControl {
    return this == UserRole.factoryManager ||
        this == UserRole.productionSupervisor ||
        this == UserRole.warehouseKeeper;
  }

  bool get canViewCustomersCrm {
    return this == UserRole.factoryManager || this == UserRole.accountant;
  }

  bool get canViewPurchasing {
    return this == UserRole.factoryManager ||
        this == UserRole.warehouseKeeper ||
        this == UserRole.accountant;
  }

  bool get canViewTasksApprovals {
    return this == UserRole.factoryManager ||
        this == UserRole.productionSupervisor;
  }

  bool get canManageUsers {
    return this == UserRole.factoryManager;
  }

  bool get canApproveBoms => this == UserRole.factoryManager;
  bool get canApprovePurchases => this == UserRole.factoryManager;
  bool get canManageInventory =>
      this == UserRole.factoryManager || this == UserRole.warehouseKeeper;

  String localizedName(bool isArabic) => localized(isArabic);

  static UserRole fromString(String val) {
    return UserRole.values.firstWhere(
      (r) => r.name.toLowerCase() == val.toLowerCase(),
      orElse: () => UserRole.factoryManager,
    );
  }
}
