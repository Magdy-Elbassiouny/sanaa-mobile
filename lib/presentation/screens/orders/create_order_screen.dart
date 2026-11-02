import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/money.dart';
import '../../../domain/entities/product.dart';
import '../../providers/sales_orders_provider.dart';
import '../../widgets/furniflow_app_bar.dart';

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final _formKey = GlobalKey<FormState>();

  final _customerNameController = TextEditingController();
  final _customerPhoneController = TextEditingController();
  final _customerCityController = TextEditingController(text: 'دمياط - شطا');
  final _advanceController = TextEditingController(text: '20000');
  final _notesController = TextEditingController();

  Product? _selectedProduct;
  int _quantity = 1;
  DateTime _promisedDate = DateTime.now().add(const Duration(days: 21));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<SalesOrdersProvider>();
      await provider.loadOrders();
      if (provider.availableProducts.isNotEmpty) {
        setState(() {
          _selectedProduct = provider.availableProducts.first;
        });
      }
    });
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _customerCityController.dispose();
    _advanceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SalesOrdersProvider>();
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final isArabic = context.watch<LocaleProvider>().isArabic;
    final loc = AppLocalizations.of(context);

    final totalPrice = (_selectedProduct?.basePrice ?? Money.zero) * _quantity;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      appBar: FurniFlowAppBar(
        title: loc.text('create_new_order'),
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Customer Information Card
              _buildSectionCard(
                title: loc.text('customer'),
                isDark: isDark,
                children: [
                  TextFormField(
                    controller: _customerNameController,
                    decoration: InputDecoration(
                      labelText: loc.text('customer_name'),
                      prefixIcon: const Icon(Icons.person_outline_rounded),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? loc.text('customer_name')
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _customerPhoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: loc.text('customer_phone'),
                      prefixIcon: const Icon(Icons.phone_outlined),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? loc.text('customer_phone')
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _customerCityController,
                    decoration: InputDecoration(
                      labelText: loc.text('customer_city'),
                      prefixIcon: const Icon(Icons.location_on_outlined),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Product & Quantity Card
              _buildSectionCard(
                title: loc.text('product'),
                isDark: isDark,
                children: [
                  DropdownButtonFormField<Product>(
                    initialValue: _selectedProduct,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: loc.text('select_product'),
                      prefixIcon: const Icon(Icons.weekend_outlined),
                    ),
                    items: provider.availableProducts.map((p) {
                      return DropdownMenuItem<Product>(
                        value: p,
                        child: Text(
                          "${p.localizedName(isArabic)} (${Formatters.currency(p.basePrice, isArabic: isArabic)})",
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (p) => setState(() => _selectedProduct = p),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Text(
                        loc.text('quantity'),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary,
                        ),
                      ),
                      const Spacer(),
                      IconButton.outlined(
                        icon: const Icon(Icons.remove),
                        onPressed: _quantity > 1
                            ? () => setState(() => _quantity--)
                            : null,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          _quantity.toString(),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                      ),
                      IconButton.outlined(
                        icon: const Icon(Icons.add),
                        onPressed: () => setState(() => _quantity++),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Financials & Delivery Date
              _buildSectionCard(
                title: loc.text('new_order_title'),
                isDark: isDark,
                children: [
                  TextFormField(
                    controller: _advanceController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: loc.text('advance_amount'),
                      prefixIcon: const Icon(Icons.payments_outlined),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? loc.text('advance_amount')
                        : null,
                  ),
                  const SizedBox(height: 14),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      loc.text('due_date'),
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                    subtitle: Text(
                      Formatters.date(_promisedDate, isArabic: isArabic),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                    trailing: const Icon(Icons.calendar_month_rounded),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _promisedDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 180)),
                      );
                      if (picked != null) {
                        setState(() => _promisedDate = picked);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: loc.text('notes'),
                      prefixIcon: const Icon(Icons.note_alt_outlined),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Summary Box
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.woodPillDark
                      : AppColors.woodPillLight,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      loc.text('total_price'),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                    Text(
                      Formatters.currency(totalPrice, isArabic: isArabic),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppColors.woodLight
                            : AppColors.woodPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Submit Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark
                      ? AppColors.darkButtonBg
                      : AppColors.lightButtonBg,
                  foregroundColor: isDark
                      ? AppColors.darkButtonFg
                      : AppColors.lightButtonFg,
                  minimumSize: const Size.fromHeight(54),
                ),
                onPressed: provider.isLoading ? null : _submitOrder,
                child: provider.isLoading
                    ? const CircularProgressIndicator()
                    : Text(
                        loc.text('start_production'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required bool isDark,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: AppDimensions.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Future<void> _submitOrder() async {
    if (!_formKey.currentState!.validate() || _selectedProduct == null) return;

    final advance = double.tryParse(_advanceController.text.trim()) ?? 0.0;
    final success = await context.read<SalesOrdersProvider>().createOrder(
      customerName: _customerNameController.text.trim(),
      customerPhone: _customerPhoneController.text.trim(),
      customerCity: _customerCityController.text.trim(),
      product: _selectedProduct!,
      quantity: _quantity,
      advancePayment: advance,
      promisedDate: _promisedDate,
      notes: _notesController.text.trim(),
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).text('order_created_success'),
          ),
          backgroundColor: AppColors.statusCompleted,
        ),
      );
      Navigator.of(context).pop(true);
    }
  }
}
