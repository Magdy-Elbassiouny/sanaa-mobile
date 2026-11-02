import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/utils/form_validators.dart';
import '../../providers/furniture_configurator_provider.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/loading_skeleton.dart';
import '../../widgets/sanaa_card.dart';
import '../../widgets/sanaa_text_field.dart';

class FurnitureConfiguratorScreen extends StatefulWidget {
  final String? orderId;
  final String? productId;
  final String? orderNumber;

  const FurnitureConfiguratorScreen({
    super.key,
    this.orderId,
    this.productId,
    this.orderNumber,
  });

  @override
  State<FurnitureConfiguratorScreen> createState() =>
      _FurnitureConfiguratorScreenState();
}

class _FurnitureConfiguratorScreenState
    extends State<FurnitureConfiguratorScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _lengthCtrl;
  late TextEditingController _widthCtrl;
  late TextEditingController _heightCtrl;
  late TextEditingController _quantityCtrl;
  late TextEditingController _notesCtrl;

  @override
  void initState() {
    super.initState();
    _lengthCtrl = TextEditingController();
    _widthCtrl = TextEditingController();
    _heightCtrl = TextEditingController();
    _quantityCtrl = TextEditingController();
    _notesCtrl = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final targetOrderId = widget.orderId ?? 'so-09';
      final provider = context.read<FurnitureConfiguratorProvider>();
      provider.loadSpecs(targetOrderId, productId: widget.productId).then((_) {
        if (!mounted) return;
        final specs = provider.specs;
        if (specs != null) {
          _lengthCtrl.text = specs.lengthCm.toStringAsFixed(0);
          _widthCtrl.text = specs.widthCm.toStringAsFixed(0);
          _heightCtrl.text = specs.heightCm.toStringAsFixed(0);
          _quantityCtrl.text = specs.quantity.toString();
          _notesCtrl.text = specs.notes ?? '';
        }
      });
    });
  }

  @override
  void dispose() {
    _lengthCtrl.dispose();
    _widthCtrl.dispose();
    _heightCtrl.dispose();
    _quantityCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<LocaleProvider>().isArabic;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<FurnitureConfiguratorProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.orderNumber != null
              ? (isArabic
                  ? 'مواصفات الطلب ${widget.orderNumber}'
                  : 'Specs: ${widget.orderNumber}')
              : (isArabic ? 'مُهيئ مواصفات الأثاث' : 'Furniture Configurator'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: Builder(
        builder: (context) {
          if (provider.isLoading && provider.specs == null) {
            return const LoadingSkeleton(cardCount: 4);
          }

          if (provider.errorMessage != null && provider.specs == null) {
            return ErrorStateWidget(
              message: provider.errorMessage!,
              onRetry: () {
                final targetOrderId = widget.orderId ?? 'so-09';
                provider.loadSpecs(targetOrderId, productId: widget.productId);
              },
            );
          }

          final specs = provider.specs;
          if (specs == null) {
            return EmptyStateWidget(
              icon: Icons.view_in_ar_outlined,
              title: isArabic ? 'لا توجد مواصفات' : 'No Specifications',
              subtitle: isArabic
                  ? 'لم يتم العثور على مواصفات لهذا الطلب'
                  : 'No custom specs found for this order',
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Dimensions Card
                  _buildDimensionsCard(context, provider, isArabic, isDark),
                  const SizedBox(height: 16),

                  // 2. Wood Type Selection
                  _buildWoodCard(context, provider, isArabic, isDark),
                  const SizedBox(height: 16),

                  // 3. Color & Finish Card
                  _buildFinishCard(context, provider, isArabic, isDark),
                  const SizedBox(height: 16),

                  // 4. Fabric & Upholstery Card
                  _buildFabricCard(context, provider, isArabic, isDark),
                  const SizedBox(height: 16),

                  // 5. Hardware & Accessories
                  _buildAccessoriesCard(context, provider, isArabic, isDark),
                  const SizedBox(height: 16),

                  // 6. Quantity & Notes
                  _buildQuantityAndNotesCard(context, provider, isArabic, isDark),
                  const SizedBox(height: 24),

                  // Save Button
                  FilledButton.icon(
                    onPressed: provider.isLoading ? null : () => _handleSave(provider, isArabic),
                    icon: provider.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.check_circle_outline_rounded),
                    label: Text(
                      isArabic ? 'حفظ المواصفات وتحديث الـ BOM' : 'Save Specs & Update BOM',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDimensionsCard(
    BuildContext context,
    FurnitureConfiguratorProvider provider,
    bool isArabic,
    bool isDark,
  ) {
    final specs = provider.specs!;
    final surfaceAreaM2 = specs.surfaceAreaCm2 / 10000.0;
    final upholsteryAreaM2 = specs.upholsteryAreaCm2 / 10000.0;

    return SanaaCard(
      title: isArabic ? 'الأبعاد الهندسية (سم)' : 'Dimensions (cm)',
      subtitle: isArabic
          ? 'تُحسب مساحة السطح والأقمشة آلياً وتؤثر في مقايسة التكاليف'
          : 'Surface and fabric areas scale BOM materials automatically',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.primary.withAlpha(25),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '${surfaceAreaM2.toStringAsFixed(2)} m²',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: SanaaTextField(
                  label: isArabic ? 'الطول (سم)' : 'Length (cm)',
                  controller: _lengthCtrl,
                  keyboardType: TextInputType.number,
                  validator: FormValidators.dimensionInLimits(minCm: 5, maxCm: 600, isArabic: isArabic),
                  onChanged: (val) {
                    final d = double.tryParse(val);
                    if (d != null) provider.updateDimensions(length: d);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SanaaTextField(
                  label: isArabic ? 'العرض (سم)' : 'Width (cm)',
                  controller: _widthCtrl,
                  keyboardType: TextInputType.number,
                  validator: FormValidators.dimensionInLimits(minCm: 5, maxCm: 600, isArabic: isArabic),
                  onChanged: (val) {
                    final d = double.tryParse(val);
                    if (d != null) provider.updateDimensions(width: d);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SanaaTextField(
                  label: isArabic ? 'الارتفاع (سم)' : 'Height (cm)',
                  controller: _heightCtrl,
                  keyboardType: TextInputType.number,
                  validator: FormValidators.dimensionInLimits(minCm: 5, maxCm: 600, isArabic: isArabic),
                  onChanged: (val) {
                    final d = double.tryParse(val);
                    if (d != null) provider.updateDimensions(height: d);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey.shade900 : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMetric(
                  isArabic ? 'إجمالي مسطح الأخشاب' : 'Wood Surface',
                  '${surfaceAreaM2.toStringAsFixed(2)} م²',
                  Icons.straighten_rounded,
                ),
                _buildMetric(
                  isArabic ? 'مسطح التنجيد' : 'Upholstery',
                  '${upholsteryAreaM2.toStringAsFixed(2)} م²',
                  Icons.chair_rounded,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetric(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  Widget _buildWoodCard(
    BuildContext context,
    FurnitureConfiguratorProvider provider,
    bool isArabic,
    bool isDark,
  ) {
    final currentWood = provider.specs?.woodType ?? '';

    return SanaaCard(
      title: isArabic ? 'نوع الخشب الأساسي' : 'Primary Wood Type',
      subtitle: isArabic ? 'خامات ورش دمياط المعتمدة' : 'Workshop approved timber',
      child: Column(
        children: FurnitureConfiguratorProvider.woodTypes.map((wood) {
          final isSelected = currentWood == wood;
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: InkWell(
              onTap: () => provider.updateWoodType(wood),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : Colors.grey.withAlpha(50),
                    width: isSelected ? 1.5 : 1.0,
                  ),
                  color: isSelected ? AppColors.primary.withAlpha(20) : null,
                ),
                child: Row(
                  children: [
                    Icon(
                      isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                      size: 20,
                      color: isSelected ? AppColors.primary : Colors.grey,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        wood,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFinishCard(
    BuildContext context,
    FurnitureConfiguratorProvider provider,
    bool isArabic,
    bool isDark,
  ) {
    final currentFinish = provider.specs?.colorFinish ?? '';

    return SanaaCard(
      title: isArabic ? 'الدهان والتشطيب النهائي' : 'Color & Finish',
      subtitle: isArabic ? 'مرحلة عنبر الدهانات' : 'Paint shop finish specs',
      child: Column(
        children: FurnitureConfiguratorProvider.finishOptions.map((finish) {
          final isSelected = currentFinish == finish;
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: InkWell(
              onTap: () => provider.updateColorFinish(finish),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : Colors.grey.withAlpha(50),
                    width: isSelected ? 1.5 : 1.0,
                  ),
                  color: isSelected ? AppColors.primary.withAlpha(20) : null,
                ),
                child: Row(
                  children: [
                    Icon(
                      isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
                      size: 18,
                      color: isSelected ? AppColors.primary : Colors.grey,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        finish,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFabricCard(
    BuildContext context,
    FurnitureConfiguratorProvider provider,
    bool isArabic,
    bool isDark,
  ) {
    final currentFabric = provider.specs?.fabric;

    return SanaaCard(
      title: isArabic ? 'قماش التنجيد' : 'Upholstery Fabric',
      subtitle: isArabic ? 'عنبر التنجيد والكسوة' : 'Upholstery workshop choices',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: FurnitureConfiguratorProvider.fabricOptions.map((fabric) {
          final isSelected = currentFabric == fabric;
          return ChoiceChip(
            label: Text(fabric, style: const TextStyle(fontSize: 12)),
            selected: isSelected,
            onSelected: (_) => provider.updateFabric(fabric),
            selectedColor: AppColors.primary.withAlpha(40),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAccessoriesCard(
    BuildContext context,
    FurnitureConfiguratorProvider provider,
    bool isArabic,
    bool isDark,
  ) {
    final selectedAccessories = provider.specs?.accessories ?? [];

    return SanaaCard(
      title: isArabic ? 'الإكسسوارات والمفصلات' : 'Accessories & Hardware',
      subtitle: isArabic ? 'مرحلة التجميع النهائي' : 'Assembly fittings & accessories',
      child: Column(
        children: FurnitureConfiguratorProvider.availableAccessories.map((acc) {
          final isSelected = selectedAccessories.contains(acc);
          return CheckboxListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            value: isSelected,
            activeColor: AppColors.primary,
            title: Text(acc, style: const TextStyle(fontSize: 13)),
            onChanged: (_) => provider.toggleAccessory(acc),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildQuantityAndNotesCard(
    BuildContext context,
    FurnitureConfiguratorProvider provider,
    bool isArabic,
    bool isDark,
  ) {
    return SanaaCard(
      title: isArabic ? 'الكمية والملاحظات الفنية' : 'Quantity & Technical Notes',
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: SanaaTextField(
                  label: isArabic ? 'الكمية (قطع)' : 'Quantity (units)',
                  controller: _quantityCtrl,
                  keyboardType: TextInputType.number,
                  validator: FormValidators.positiveInteger(isArabic: isArabic),
                  onChanged: (val) {
                    final q = int.tryParse(val);
                    if (q != null && q > 0) provider.updateQuantity(q);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SanaaTextField(
            label: isArabic ? 'ملاحظات العميل والتصنيع' : 'Client & Production Notes',
            controller: _notesCtrl,
            maxLines: 3,
            onChanged: (val) => provider.updateNotes(val),
          ),
        ],
      ),
    );
  }

  Future<void> _handleSave(
    FurnitureConfiguratorProvider provider,
    bool isArabic,
  ) async {
    if (!_formKey.currentState!.validate()) return;

    final success = await provider.saveSpecs();
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'تم حفظ مواصفات الموديل بنجاح'
                : 'Furniture specs saved successfully',
          ),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.validationError ??
                provider.errorMessage ??
                (isArabic ? 'فشل حفظ المواصفات' : 'Failed to save specs'),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
}
