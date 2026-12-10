import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/loading/skeleton_loading.dart';
import 'package:suplain_application/core/widgets/navigation/app_bar.dart';
import 'package:suplain_application/core/widgets/buttons/app_button.dart';
import 'package:suplain_application/core/widgets/inputs/app_text_field.dart';
import 'package:suplain_application/core/widgets/inputs/section_widgets.dart';
import 'package:suplain_application/api/services/product_service.dart';
import 'package:suplain_application/api/services/category_service.dart';
import 'package:suplain_application/api/services/product_units_service.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';

class SupplierEditProductPage extends StatefulWidget {
  final dynamic product;

  const SupplierEditProductPage({super.key, required this.product});

  @override
  State<SupplierEditProductPage> createState() =>
      _SupplierEditProductPageState();
}

class _SupplierEditProductPageState extends State<SupplierEditProductPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _moqController;

  String? _selectedCategoryId;
  String? _selectedUnitId;

  bool _isAvailable = true;
  bool _isLoadingCategories = true;
  bool _isLoadingUnits = true;
  bool _isSubmitting = false;

  List<dynamic> _categories = [];
  List<dynamic> _productUnits = [];

  XFile? _selectedImage;
  String? _currentImageUrl;
  String? _imageError;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _loadCategories();
    _loadProductUnits();
  }

  void _initializeControllers() {
    final p = widget.product;

    _nameController = TextEditingController(text: p['name']?.toString() ?? '');

    _descriptionController = TextEditingController(
      text: p['description']?.toString() ?? '',
    );

    _priceController = TextEditingController(
      text: parseNum(p['price']).toString(),
    );

    _stockController = TextEditingController(
      text: parseNum(p['stock']).toString(),
    );

    _moqController = TextEditingController(
      text: parseNum(p['minimum_order_quantity']).toString(),
    );

    _selectedCategoryId = p['category_id']?.toString();
    _selectedUnitId = p['unit_id']?.toString();

    final availability = p['is_available'];
    _isAvailable =
        availability == true ||
        availability == 1 ||
        availability?.toString().toLowerCase() == 'true' ||
        availability?.toString() == '1';

    _currentImageUrl = p['image_url']?.toString();
    if (_currentImageUrl?.isEmpty == true) {
      _currentImageUrl = null;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _moqController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final response = await CategoriesService.getAllCategories();

      if (!mounted) return;

      setState(() {
        _categories = parseListResponse(response);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _categories = []);
    } finally {
      if (mounted) {
        setState(() => _isLoadingCategories = false);
      }
    }
  }

  Future<void> _loadProductUnits() async {
    try {
      final response = await ProductunitsService.getAllProductUnits();

      if (!mounted) return;

      setState(() {
        _productUnits = parseListResponse(response);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _productUnits = []);
    } finally {
      if (mounted) {
        setState(() => _isLoadingUnits = false);
      }
    }
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );

    if (picked == null || !mounted) return;

    final sizeInMb = await File(picked.path).length() / (1024 * 1024);

    if (sizeInMb > 5) {
      setState(() {
        _imageError = 'Image must be less than 5MB';
        _selectedImage = null;
      });
      return;
    }

    setState(() {
      _selectedImage = picked;
      _imageError = null;
    });
  }

  void _removeSelectedImage() {
    setState(() {
      _selectedImage = null;
      _imageError = null;
    });
  }

  double? _parseDecimal(String value) {
    return double.tryParse(value.trim().replaceAll(',', '.'));
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    if (fieldName == 'Product name' && value.trim().length > 150) {
      return 'Product name cannot exceed 150 characters';
    }
    return null;
  }

  String? _validateDescription(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Product description is required';
    }

    if (value.trim().length > 1000) {
      return 'Description cannot exceed 1,000 characters';
    }

    return null;
  }

  String? _validatePrice(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Price is required';
    }

    final price = _parseDecimal(value);

    if (price == null || price < 0 || price % 1 != 0) {
      return 'Price must be an integer';
    }

    return null;
  }

  String? _validateStock(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Stock is required';
    }

    final stock = _parseDecimal(value);

    if (stock == null || !stock.isFinite || stock < 0) {
      return 'Enter a valid stock quantity';
    }

    final normalized = value.trim().replaceAll(',', '.');
    if (normalized.contains('.') && normalized.split('.').last.length > 3) {
      return 'Stock cannot have more than 3 decimal places';
    }

    if (stock > 999999999.999) {
      return 'Stock exceeds the supported limit';
    }

    return null;
  }

  String? _validateMoq(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'MOQ is required';
    }

    final moq = _parseDecimal(value);

    if (moq == null || !moq.isFinite || moq <= 0) {
      return 'MOQ must be greater than zero';
    }

    final normalized = value.trim().replaceAll(',', '.');
    if (normalized.contains('.') && normalized.split('.').last.length > 3) {
      return 'MOQ cannot have more than 3 decimal places';
    }

    if (moq > 999999999.999) {
      return 'MOQ exceeds the supported limit';
    }

    return null;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppStyle.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategoryId == null || _selectedCategoryId!.isEmpty) {
      _showError('Please select a category');
      return;
    }

    if (_selectedUnitId == null || _selectedUnitId!.isEmpty) {
      _showError('Please select a unit');
      return;
    }

    final code = widget.product['code']?.toString();

    if (code == null || code.isEmpty) {
      _showError('Product code not found');
      return;
    }

    final price = _parseDecimal(_priceController.text);
    final stock = _parseDecimal(_stockController.text);
    final moq = _parseDecimal(_moqController.text);

    if (price == null || stock == null || moq == null) return;

    setState(() => _isSubmitting = true);

    try {
      final formData = <String, dynamic>{
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'price': price.toInt(),
        'stock': stock,
        'minimum_order_quantity': moq,
        'category_id': int.parse(_selectedCategoryId!),
        'unit_id': int.parse(_selectedUnitId!),
        'is_available': _isAvailable,
      };

      if (_selectedImage != null) {
        formData['image'] = _selectedImage!;
      }

      await ProductService.updateProduct(code, formData);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Product updated successfully'),
          backgroundColor: AppStyle.success,
          behavior: SnackBarBehavior.floating,
        ),
      );

      context.pop(true);
    } catch (e) {
      if (!mounted) return;
      _showError(friendlyErrorMessage(e));
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  InputDecoration _dropdownDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: AppStyle.body.copyWith(color: AppStyle.textSecondary),
      prefixIcon: Icon(icon, color: AppStyle.textSecondary),
      filled: true,
      fillColor: AppStyle.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppStyle.radiusInput),
        borderSide: const BorderSide(color: AppStyle.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppStyle.radiusInput),
        borderSide: const BorderSide(color: AppStyle.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppStyle.radiusInput),
        borderSide: const BorderSide(color: AppStyle.secondary),
      ),
    );
  }

  Widget _buildImagePicker() {
    final hasImage = _selectedImage != null || _currentImageUrl != null;

    return Container(
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(
        color: AppStyle.surface,
        borderRadius: BorderRadius.circular(AppStyle.radiusCard),
        border: Border.all(
          color: _imageError != null
              ? AppStyle.error
              : (hasImage ? AppStyle.primary : AppStyle.border),
          width: hasImage ? 2 : 1,
        ),
      ),
      child: hasImage
          ? Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppStyle.radiusCard),
                  child: _selectedImage != null
                      ? Image.file(
                          File(_selectedImage!.path),
                          fit: BoxFit.cover,
                        )
                      : CachedNetworkImage(
                          imageUrl: _currentImageUrl!,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => const SkeletonLoading(
                            height: double.infinity,
                            width: double.infinity,
                            borderRadius: 0,
                          ),
                          errorWidget: (context, url, error) =>
                              const _ImagePlaceholder(),
                        ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: _pickImage,
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black54,
                        ),
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: Colors.white,
                        ),
                      ),
                      if (_selectedImage != null)
                        IconButton(
                          onPressed: _removeSelectedImage,
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black54,
                          ),
                          icon: const Icon(Icons.close, color: Colors.white),
                        ),
                    ],
                  ),
                ),
              ],
            )
          : GestureDetector(
              onTap: _pickImage,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.cloud_upload_outlined,
                    size: 48,
                    color: AppStyle.textSecondary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Tap to upload a product image',
                    style: AppStyle.body.copyWith(
                      color: AppStyle.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Max 5MB • JPG, PNG',
                    style: AppStyle.caption.copyWith(
                      color: AppStyle.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyle.background,
      appBar: const Appbar(logout: false, title: "Edit Product"),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSectionHeader(title: 'Basic Information'),
              const SizedBox(height: 16),

              AppTextField(
                controller: _nameController,
                label: 'Product Name',
                hintText: 'Enter product name',
                validator: (v) => _validateRequired(v, 'Product name'),
                prefixIcon: const Icon(Icons.inventory_2_outlined),
              ),
              const SizedBox(height: 16),

              AppTextField(
                controller: _descriptionController,
                label: "Description",
                hintText: 'Enter product description',
                maxLines: 4,
                validator: _validateDescription,
                prefixIcon: const Icon(Icons.description_outlined),
              ),
              const SizedBox(height: 24),

              AppSectionHeader(title: 'Price & Stock'),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _priceController,
                      label: 'Price (Rp)',
                      hintText: '0',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: false,
                      ),
                      validator: _validatePrice,
                      prefixIcon: const Icon(Icons.attach_money_outlined),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: AppTextField(
                      controller: _stockController,
                      label: "Stock",
                      hintText: '0',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: _validateStock,
                      prefixIcon: const Icon(Icons.inventory_outlined),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              AppTextField(
                controller: _moqController,
                label: 'Minimum Order Quantity (MOQ)',
                hintText: '1',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: _validateMoq,
                prefixIcon: const Icon(Icons.shopping_cart_outlined),
              ),
              const SizedBox(height: 24),

              AppSectionHeader(title: 'Category & Unit'),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                key: ValueKey('category-$_isLoadingCategories'),
                initialValue: _isLoadingCategories ? null : _selectedCategoryId,
                decoration: _dropdownDecoration(
                  'Category',
                  Icons.category_outlined,
                ),
                items: _isLoadingCategories
                    ? const [
                        DropdownMenuItem(
                          value: '',
                          enabled: false,
                          child: Text('Loading categories...'),
                        ),
                      ]
                    : _categories.map<DropdownMenuItem<String>>((cat) {
                        return DropdownMenuItem(
                          value: cat['id'].toString(),
                          child: Text(cat['name']?.toString() ?? ''),
                        );
                      }).toList(),
                onChanged: _isLoadingCategories
                    ? null
                    : (value) {
                        setState(() => _selectedCategoryId = value);
                      },
                validator: (value) => value == null || value.isEmpty
                    ? 'Please select a category'
                    : null,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                key: ValueKey('unit-$_isLoadingUnits'),
                initialValue: _isLoadingUnits ? null : _selectedUnitId,
                decoration: _dropdownDecoration(
                  'Unit',
                  Icons.straighten_outlined,
                ),
                items: _isLoadingUnits
                    ? const [
                        DropdownMenuItem(
                          value: '',
                          enabled: false,
                          child: Text('Loading units...'),
                        ),
                      ]
                    : _productUnits.map<DropdownMenuItem<String>>((unit) {
                        return DropdownMenuItem(
                          value: unit['id'].toString(),
                          child: Text(
                            '${unit['name']} (${unit['abbreviation']})',
                          ),
                        );
                      }).toList(),
                onChanged: _isLoadingUnits
                    ? null
                    : (value) {
                        setState(() => _selectedUnitId = value);
                      },
                validator: (value) => value == null || value.isEmpty
                    ? 'Please select a unit'
                    : null,
              ),
              const SizedBox(height: 24),

              AppSectionHeader(title: 'Availability'),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppStyle.surface,
                  borderRadius: BorderRadius.circular(AppStyle.radiusCard),
                  border: Border.all(color: AppStyle.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Product Status',
                            style: AppStyle.body.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _isAvailable
                                ? 'Product is available for purchase'
                                : 'Product is hidden from the catalog',
                            style: AppStyle.caption.copyWith(
                              color: AppStyle.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: _isAvailable,
                      onChanged: (value) {
                        setState(() => _isAvailable = value);
                      },
                      activeThumbColor: AppStyle.primary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              AppSectionHeader(title: 'Product Image'),
              const SizedBox(height: 16),

              _buildImagePicker(),

              if (_imageError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _imageError!,
                  style: AppStyle.caption.copyWith(color: AppStyle.error),
                ),
              ],
              const SizedBox(height: 24),

              AppButtonBuilder(
                button: AppButtonBuilder.primary(
                  label: _isSubmitting ? 'Updating...' : 'Update Product',
                  onPressed: _isSubmitting ? null : _submit,
                  isLoading: _isSubmitting,
                  width: double.infinity,
                ),
              ),
              const SizedBox(height: AppStyle.space3),

              AppButtonBuilder(
                button: AppButtonBuilder.outline(
                  label: "Cancel",
                  onPressed: _isSubmitting ? null : () => context.pop(false),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(Icons.inventory_2_outlined, color: AppStyle.textSecondary),
    );
  }
}
