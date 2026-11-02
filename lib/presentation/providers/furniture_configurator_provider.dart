import 'package:flutter/material.dart';
import '../../core/utils/id_generator.dart';
import '../../domain/entities/order_item_specs.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/furniflow_repository.dart';

class FurnitureConfiguratorProvider extends ChangeNotifier {
  final FurniFlowRepository repository;

  FurnitureConfiguratorProvider({required this.repository});

  bool _isLoading = false;
  String? _errorMessage;
  String? _validationError;

  OrderItemSpecs? _specs;
  Product? _selectedProduct;
  List<Product> _availableProducts = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get validationError => _validationError;
  OrderItemSpecs? get specs => _specs;
  Product? get selectedProduct => _selectedProduct;
  List<Product> get availableProducts => _availableProducts;

  // Damietta Workshop Options
  static const List<String> woodTypes = [
    'خشب زان روماني (Romanian Beech)',
    'خشب سويد / بياض (Musi Pine)',
    'خشب آرو أمريكي (American Oak)',
    'خشب ماهوجني (Mahogany)',
    'خشب إم دي إف مكسو قشرة أرو (Veneered MDF)',
  ];

  static const List<String> finishOptions = [
    'دوكو مطفي (Matte Duco)',
    'دوكو لامع (Gloss Duco)',
    'استر طبيعي (Natural French Polish)',
    'استر جوزي (Walnut Stain Polish)',
    'لاكيه مغسول ريترو (Vintage Distressed)',
    'ورنيش بولي يوريثان مقاوم للرطوبة (Polyurethane Clear)',
  ];

  static const List<String> fabricOptions = [
    'بدون أقمشة (No Fabric)',
    'قطيفة تركي ضد البقع (Turkish Velvet)',
    'كتان طبيعي عالي الكثافة (Natural Linen)',
    'جلد طبيعي هندي فاخر (Genuine Leather)',
    'شانيل دمياطي معالج (Egyptian Chenille)',
    'بوكليه إيطالي حديث (Bouclé Fabric)',
  ];

  static const List<String> availableAccessories = [
    'مفصلات هيدروليك بلوم إيطالي (Soft-close Blum Hinges)',
    'مجاري أدراج تليسكوبيك مخفية (Hidden Drawer Runners)',
    'مقابض نحاس يدوي مذهب (Handcrafted Brass Handles)',
    'أرجل نحاس أكسيديه مقاس 15 سم (Brass Tips/Legs)',
    'إضاءة ليد مخفية سنسور (Built-in LED Sensor Strips)',
    'زجاج سيكوريت مشطوف 8 مم (8mm Beveled Tempered Glass)',
  ];

  Future<void> loadSpecs(String orderId, {String? productId, String? orderItemId}) async {
    _isLoading = true;
    _errorMessage = null;
    _validationError = null;
    notifyListeners();

    try {
      _availableProducts = await repository.getProducts();

      final existing = await repository.getOrderItemSpecs(orderId);
      if (existing != null) {
        _specs = existing;
        if (_availableProducts.isNotEmpty) {
          _selectedProduct = _availableProducts.firstWhere(
            (p) => p.sku == existing.productModel || p.id == productId,
            orElse: () => _availableProducts.first,
          );
        }
      } else {
        // Initialize default specs
        final prod = productId != null
            ? _availableProducts.firstWhere((p) => p.id == productId, orElse: () => _availableProducts.first)
            : (_availableProducts.isNotEmpty ? _availableProducts.first : null);
        _selectedProduct = prod;

        _specs = OrderItemSpecs(
          id: IdGenerator.nextUuid(),
          orderId: orderId,
          orderItemId: orderItemId ?? 'item-1',
          productModel: prod?.sku ?? 'CUSTOM-01',
          lengthCm: 200.0,
          widthCm: 160.0,
          heightCm: 100.0,
          woodType: woodTypes.first,
          colorFinish: finishOptions.first,
          fabric: fabricOptions.first,
          accessories: ['مفصلات هيدروليك بلوم إيطالي (Soft-close Blum Hinges)'],
          quantity: 1,
          notes: '',
          createdAt: DateTime.now(),
        );
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void selectProduct(Product product) {
    _selectedProduct = product;
    if (_specs != null) {
      _specs = _specs!.copyWith(
        productModel: product.sku,
        woodType: product.woodType.isNotEmpty ? product.woodType : _specs!.woodType,
      );
      notifyListeners();
    }
  }

  void updateDimensions({double? length, double? width, double? height}) {
    if (_specs == null) return;
    _specs = _specs!.copyWith(
      lengthCm: length ?? _specs!.lengthCm,
      widthCm: width ?? _specs!.widthCm,
      heightCm: height ?? _specs!.heightCm,
    );
    _validateDimensions();
    notifyListeners();
  }

  void updateWoodType(String wood) {
    if (_specs == null) return;
    _specs = _specs!.copyWith(woodType: wood);
    notifyListeners();
  }

  void updateColorFinish(String finish) {
    if (_specs == null) return;
    _specs = _specs!.copyWith(colorFinish: finish);
    notifyListeners();
  }

  void updateFabric(String? fabric) {
    if (_specs == null) return;
    _specs = _specs!.copyWith(fabric: fabric);
    notifyListeners();
  }

  void toggleAccessory(String accessory) {
    if (_specs == null) return;
    final current = List<String>.from(_specs!.accessories);
    if (current.contains(accessory)) {
      current.remove(accessory);
    } else {
      current.add(accessory);
    }
    _specs = _specs!.copyWith(accessories: current);
    notifyListeners();
  }

  void updateQuantity(int quantity) {
    if (_specs == null) return;
    if (quantity < 1) return;
    _specs = _specs!.copyWith(quantity: quantity);
    notifyListeners();
  }

  void updateNotes(String notes) {
    if (_specs == null) return;
    _specs = _specs!.copyWith(notes: notes);
    notifyListeners();
  }

  bool _validateDimensions() {
    if (_specs == null) return false;
    if (_specs!.lengthCm < 5.0 || _specs!.lengthCm > 600.0) {
      _validationError = 'الطول يجب أن يكون بين 5 سم و 600 سم';
      return false;
    }
    if (_specs!.widthCm < 5.0 || _specs!.widthCm > 600.0) {
      _validationError = 'العرض يجب أن يكون بين 5 سم و 600 سم';
      return false;
    }
    if (_specs!.heightCm < 5.0 || _specs!.heightCm > 600.0) {
      _validationError = 'الارتفاع يجب أن يكون بين 5 سم و 600 سم';
      return false;
    }
    if (_specs!.quantity < 1) {
      _validationError = 'الكمية يجب أن تكون 1 على الأقل';
      return false;
    }
    _validationError = null;
    return true;
  }

  Future<bool> saveSpecs() async {
    if (!_validateDimensions()) {
      notifyListeners();
      return false;
    }
    if (_specs == null) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repository.saveOrderItemSpecs(_specs!);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
