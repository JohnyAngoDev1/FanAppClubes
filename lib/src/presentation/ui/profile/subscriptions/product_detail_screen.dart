import 'package:fan_app_base/global.dart';
import 'package:fan_app_base/helpers/hex_color.dart';
import 'package:fan_app_base/src/domain/models/subscription.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/src/presentation/widgets/predefined_image.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

const kTShirtIcon =
    '''<svg width="21" height="18" viewBox="0 0 21 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M4.48333 7.95L3.48333 8.5C3.25 8.63333 3 8.66667 2.73333 8.6C2.46667 8.53333 2.26667 8.38333 2.13333 8.15L0.133333 4.65C0 4.41667 -0.0333333 4.16667 0.0333333 3.9C0.1 3.63333 0.25 3.43333 0.483333 3.3L6.23333 0H7.98333C8.13333 0 8.25417 0.0458333 8.34583 0.1375C8.4375 0.229167 8.48333 0.35 8.48333 0.5V1C8.48333 1.55 8.67917 2.02083 9.07083 2.4125C9.4625 2.80417 9.93333 3 10.4833 3C11.0333 3 11.5042 2.80417 11.8958 2.4125C12.2875 2.02083 12.4833 1.55 12.4833 1V0.5C12.4833 0.35 12.5292 0.229167 12.6208 0.1375C12.7125 0.0458333 12.8333 0 12.9833 0H14.7333L20.4833 3.3C20.7167 3.43333 20.8667 3.63333 20.9333 3.9C21 4.16667 20.9667 4.41667 20.8333 4.65L18.8333 8.15C18.7 8.38333 18.5042 8.52917 18.2458 8.5875C17.9875 8.64583 17.7333 8.60833 17.4833 8.475L16.4833 7.975V17C16.4833 17.2833 16.3875 17.5208 16.1958 17.7125C16.0042 17.9042 15.7667 18 15.4833 18H5.48333C5.2 18 4.9625 17.9042 4.77083 17.7125C4.57917 17.5208 4.48333 17.2833 4.48333 17V7.95ZM6.48333 4.6V16H14.4833V4.6L17.5833 6.3L18.6333 4.55L14.3333 2.05C14.0833 2.9 13.6125 3.60417 12.9208 4.1625C12.2292 4.72083 11.4167 5 10.4833 5C9.55 5 8.7375 4.72083 8.04583 4.1625C7.35417 3.60417 6.88333 2.9 6.63333 2.05L2.33333 4.55L3.38333 6.3L6.48333 4.6Z" fill="#1C1B1F"/>
</svg>
''';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.product,
    this.initialSelections,
  });

  final Product product;
  final Map<String, dynamic>? initialSelections;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  String? _selectedGender;
  final Map<String, int> _variantQuantities = {};
  int _simpleProductQuantity = 0; // Para productos sin variantes

  @override
  void initState() {
    super.initState();

    // Si hay selecciones previas, cargarlas
    if (widget.initialSelections != null) {
      _selectedGender = widget.initialSelections!['gender'] as String?;
      final previousQuantities =
          widget.initialSelections!['quantities'] as Map<String, int>?;
      if (previousQuantities != null) {
        _variantQuantities.addAll(previousQuantities);
      }
      // Cargar cantidad simple si existe (productos sin variantes usan 'quantity')
      if (!_hasVariants) {
        _simpleProductQuantity =
            widget.initialSelections!['quantity'] as int? ?? 0;
      }
    }
  }

  bool get _hasVariants => widget.product.variants.isNotEmpty;

  List<String> get _availableGenders {
    final genders = <String>{};
    for (final variant in widget.product.variants) {
      genders.add(variant.gender);
    }
    return genders.toList();
  }

  List<ProductVariant> get _filteredVariants {
    if (_selectedGender == null) return [];
    return widget.product.variants
        .where((v) => v.gender == _selectedGender)
        .toList();
  }

  int get _totalQuantity {
    if (!_hasVariants) return _simpleProductQuantity;
    return _variantQuantities.values.fold(0, (sum, qty) => sum + qty);
  }

  double get _totalPrice {
    if (!_hasVariants) {
      return widget.product.price * _simpleProductQuantity;
    }

    double total = 0;
    for (final entry in _variantQuantities.entries) {
      final variant = widget.product.variants.firstWhere(
        (v) => v.id == entry.key,
      );
      total += variant.price * entry.value;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: AppTheme.lightModeBackground,
      appBar: AppBar(
        centerTitle: false,
        title: Text(widget.product.name, style: robotoTitleLargeStyle(context)),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        backgroundColor: AppTheme.lightModeBackground,
      ),
      body: Padding(
        padding: GlobalWidgets.pagePadding(),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Imagen del producto
                    Container(
                      height: 150,
                      width: 150,
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.all(
                          Radius.circular(20),
                        ),
                        border: Border.all(color: hexOrRGBToColor('#757780')),
                      ),
                      child: widget.product.images.isEmpty
                          ? Center(
                              child: Icon(
                                Icons.image_not_supported,
                                color: hexOrRGBToColor('#757780'),
                                size: 40,
                              ),
                            )
                          : ClipRRect(
                              borderRadius: const BorderRadius.all(
                                Radius.circular(20),
                              ),
                              child: PredefinedImage(
                                imgUrl: widget.product.images.first,
                                imgId: widget.product.id,
                                imgAsset:
                                    'assets/images/${Global.clubKey}/team_logo.png',
                              ),
                            ),
                    ),

                    const SizedBox(height: 20),

                    // Producto sin variantes: mostrar solo contador
                    if (!_hasVariants)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            Text('Cantidad', style: robotoStyle(600, 16)),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '\$${widget.product.price.toStringAsFixed(2)}',
                                    style: robotoStyle(
                                      600,
                                      18,
                                      color: AppTheme.lightModePrimaryColor,
                                    ),
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: Colors.grey.shade300,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.remove,
                                            size: 20,
                                          ),
                                          onPressed: _simpleProductQuantity > 0
                                              ? () {
                                                  setState(() {
                                                    _simpleProductQuantity--;
                                                  });
                                                }
                                              : null,
                                          padding: const EdgeInsets.all(8),
                                          constraints: const BoxConstraints(
                                            minWidth: 40,
                                            minHeight: 40,
                                          ),
                                        ),
                                        Container(
                                          width: 50,
                                          alignment: Alignment.center,
                                          child: Text(
                                            '$_simpleProductQuantity',
                                            style: robotoStyle(500, 18),
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.add, size: 20),
                                          onPressed: () {
                                            setState(() {
                                              _simpleProductQuantity++;
                                            });
                                          },
                                          padding: const EdgeInsets.all(8),
                                          constraints: const BoxConstraints(
                                            minWidth: 40,
                                            minHeight: 40,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Producto con variantes: mostrar selector de género y tallas
                    if (_hasVariants) ...[
                      // Selector de género
                      Row(
                        children: _availableGenders.map((gender) {
                          final isSelected = _selectedGender == gender;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: ChoiceChip(
                                label: SizedBox(
                                  width: double.infinity,
                                  child: Text(
                                    _getGenderLabel(gender),
                                    textAlign: TextAlign.center,
                                    style: robotoLabelLargeStyle(
                                      context,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.black87,
                                    ),
                                  ),
                                ),
                                selected: isSelected,
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedGender = selected ? gender : null;
                                  });
                                },
                                selectedColor: cs.primary,
                                showCheckmark: false,
                                backgroundColor: hexOrRGBToColor('#EEEDF4'),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  side: BorderSide(
                                    color: isSelected
                                        ? AppTheme.lightModePrimaryColor
                                        : Colors.transparent,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 24),

                      // Lista de tallas con contadores
                      if (_selectedGender != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _filteredVariants.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final variant = _filteredVariants[index];
                              return _buildVariantRow(variant);
                            },
                          ),
                        ),

                      if (_selectedGender == null)
                        Padding(
                          padding: const EdgeInsets.all(32),
                          child: Text(
                            'Selecciona un género para ver las tallas disponibles',
                            style: robotoStyle(400, 14, color: Colors.grey),
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],

                    const SizedBox(height: 24),

                    // Total
                    if (_totalQuantity > 0)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withValues(alpha: .1),
                                spreadRadius: 1,
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Total', style: robotoStyle(700, 18)),
                              Text(
                                '\$${_totalPrice.toStringAsFixed(2)}',
                                style: robotoStyle(700, 18),
                              ),
                            ],
                          ),
                        ),
                      ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // Botón "Guardar y continuar"
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed:
                      (_totalQuantity > 0 || widget.initialSelections != null)
                      ? _saveAndContinue
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cs.primary,
                    disabledBackgroundColor: Colors.grey.shade300,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text(
                    'Guardar y continuar',
                    style: robotoStyle(500, 16, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVariantRow(ProductVariant variant) {
    final variantId = variant.id;
    final quantity = _variantQuantities[variantId] ?? 0;
    final isOutOfStock = variant.stock <= 0;

    return Row(
      children: [
        SvgPicture.string(kTShirtIcon, width: 20, height: 20),
        const SizedBox(width: 12),

        // Información de la talla
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                variant.size,
                style: robotoTitleSmallStyle(
                  context,
                  fontWeight: FontWeight.w500,
                  color: isOutOfStock
                      ? Colors.grey.shade400
                      : AppTheme.lightModeBlack,
                ),
              ),
              if (isOutOfStock)
                Text(
                  'Agotado',
                  style: robotoLabelLargeStyle(context, color: Colors.red),
                ),
              Text(
                '\$${variant.price.toStringAsFixed(2)}',
                style: robotoTitleSmallStyle(
                  context,
                  fontWeight: FontWeight.w500,
                  color: isOutOfStock
                      ? Colors.grey.shade400
                      : AppTheme.lightModeBlack,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 12),

        // Controles de cantidad
        if (!isOutOfStock)
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.lightModeBlack),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove, size: 18),
                  onPressed: quantity > 0
                      ? () {
                          setState(() {
                            _variantQuantities[variantId] = quantity - 1;
                            if (_variantQuantities[variantId]! <= 0) {
                              _variantQuantities.remove(variantId);
                            }
                          });
                        }
                      : null,
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                ),
                Container(
                  width: 32,
                  alignment: Alignment.center,
                  child: Text('$quantity', style: robotoStyle(500, 16)),
                ),
                IconButton(
                  icon: const Icon(Icons.add, size: 18),
                  onPressed: quantity < variant.stock
                      ? () {
                          setState(() {
                            _variantQuantities[variantId] = quantity + 1;
                          });
                        }
                      : null,
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  String _getGenderLabel(String gender) {
    switch (gender.toLowerCase()) {
      case 'male':
      case 'hombre':
        return 'Hombre';
      case 'female':
      case 'mujer':
        return 'Mujer';
      case 'unisex':
      case 'niño':
      case 'niña':
        return 'Niño o niña';
      default:
        return gender;
    }
  }

  void _saveAndContinue() {
    // Si el producto no tiene variantes, devolver información simple
    if (!_hasVariants) {
      Navigator.pop(context, {
        'productId': widget.product.id,
        'name': widget.product.name,
        'price': widget.product.price,
        'quantity': _simpleProductQuantity,
        'gender': null,
        'variant': null,
        'quantities': null,
      });
      return;
    }

    // Construir la información agrupada por género (para productos con variantes)
    final Map<String, List<String>> genderSizes = {};

    for (final entry in _variantQuantities.entries) {
      if (entry.value > 0) {
        final variant = widget.product.variants.firstWhere(
          (v) => v.id == entry.key,
        );
        final gender = variant.gender;

        if (!genderSizes.containsKey(gender)) {
          genderSizes[gender] = [];
        }
        genderSizes[gender]!.add('${variant.size} (${entry.value})');
      }
    }

    // Construir el texto descriptivo
    final variantInfoParts = <String>[];
    for (final entry in genderSizes.entries) {
      final genderLabel = _getGenderLabel(entry.key);
      final sizes = entry.value.join(', ');
      variantInfoParts.add('$genderLabel: $sizes');
    }
    final variantInfo = variantInfoParts.join(' | ');

    // Calcular el precio promedio ponderado de las variantes seleccionadas
    double totalPrice = 0;
    int totalQuantity = 0;
    for (final entry in _variantQuantities.entries) {
      if (entry.value > 0) {
        final variant = widget.product.variants.firstWhere(
          (v) => v.id == entry.key,
        );
        totalPrice += variant.price * entry.value;
        totalQuantity += entry.value;
      }
    }
    final averagePrice = totalQuantity > 0 ? totalPrice / totalQuantity : 0.0;

    // Retornar los datos seleccionados
    Navigator.pop(context, {
      'productId': widget.product.id,
      'name': widget.product.name,
      'price': averagePrice,
      'quantity': _totalQuantity,
      'gender': _selectedGender,
      'variant': variantInfo,
      'quantities': Map<String, int>.from(_variantQuantities),
    });
  }
}
