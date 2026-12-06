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
import 'package:suplain_application/core/utils/formatter_number.dart';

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
  late final TextEditingController _skuController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _moqController;

  String? _selectedCategoryId;
  String? _selectedUnitId;
  bool _isAvailable = true;

  List<dynamic> _categories = [];
  List<dynamic> _productUnits = [];

  XFile? _selectedImage;
  String? _currentImageUrl;
  String? _imageError;

  bool _isLoadingCategories = true;
  bool _isLoadingUnits = true;
  bool _isSubmitting = false;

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
    _skuController = TextEditingController(text: p['sku']?.toString() ?? '');
    _descriptionController = TextEditingController(
      text: p['description']?.toString() ?? '',
    );
    _priceController = TextEditingController(
      text: parseNum(p['price']).toString(),
    );
    _stockController = TextEditingController(
      text: parseInt(p['stock']).toString(),
    );
    _moqController = TextEditingController(
      text: parseInt(p['minimum_order_quantity']).toString(),
    );
    _selectedCategoryId = p['category_id']?.toString();
    _selectedUnitId = p['unit_id']?.toString();
    _isAvailable = p['is_available'] ?? false;
    _currentImageUrl = p['image_url']?.toString();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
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
      _categories = parseListResponse(response);
    } catch (_) {
      _categories = [];
    } finally {
      if (mounted) setState(() => _isLoadingCategories = false);
    }
  }

  Future<void> _loadProductUnits() async {
    try {
      final response = await ProductunitsService.getAllProductUnits();
      if (!mounted) return;
      _productUnits = parseListResponse(response);
    } catch (_) {
      _productUnits = [];
    } finally {
      if (mounted) setState(() => _isLoadingUnits = false);
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );

    if (picked != null && mounted) {
      final file = File(picked.path);
      final sizeInMb = await file.length() / (1024 * 1024);

      if (sizeInMb > 5) {
        setState(() {
          _imageError = 'Gambar harus kurang dari 5MB';
          _selectedImage = null;
        });
        return;
      }

      setState(() {
        _selectedImage = picked;
        _imageError = null;
      });
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImage = null;
      _currentImageUrl = null;
      _imageError = null;
    });
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  String? _validatePrice(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Harga wajib diisi';
    }
    final price = double.tryParse(value.replaceAll(',', ''));
    if (price == null || price < 0) {
      return 'Masukkan harga yang valid';
    }
    return null;
  }

  String? _validateStock(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Stok wajib diisi';
    }
    final stock = int.tryParse(value);
    if (stock == null || stock < 0) {
      return 'Masukkan angka stok yang valid';
    }
    return null;
  }

  String? _validateMoq(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'MOQ wajib diisi';
    }
    final moq = int.tryParse(value);
    if (moq == null || moq < 1) {
      return 'MOQ minimal 1';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Silakan pilih kategori'),
          backgroundColor: AppStyle.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_selectedUnitId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Silakan pilih satuan'),
          backgroundColor: AppStyle.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final code = widget.product['code']?.toString();
      if (code == null) throw Exception('Kode produk tidak ditemukan');

      final formData = <String, dynamic>{
        'name': _nameController.text.trim(),
        'sku': _skuController.text.trim(),
        'description': _descriptionController.text.trim(),
        'price': NumberFormat.parseNumericInput(_priceController.text),
        'stock': parseInt(_stockController.text),
        'minimum_order_quantity': parseInt(_moqController.text),
        'category_id': _selectedCategoryId!,
        'unit_id': _selectedUnitId!,
        'is_available': _isAvailable,
      };

      if (_selectedImage != null) {
        formData['image'] = _selectedImage!;
      }

      await ProductService.updateProduct(code, formData);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Produk berhasil diperbarui'),
          backgroundColor: AppStyle.success,
          behavior: SnackBarBehavior.floating,
        ),
      );

      context.pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui produk: ${e.toString()}'),
          backgroundColor: AppStyle.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyle.background,
      appBar: const Appbar(logout: false, title: 'Edit Produk'),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Basic Info Section
              AppSectionHeader(title: 'Informasi Dasar'),
              const SizedBox(height: 16),

              AppTextField(
                controller: _nameController,
                label: 'Nama Produk',
                hintText: 'Masukkan nama produk',
                validator: (v) => _validateRequired(v, 'Nama produk'),
                prefixIcon: const Icon(Icons.inventory_2_outlined),
              ),
              const SizedBox(height: 16),

              AppTextField(
                controller: _skuController,
                label: 'SKU',
                hintText: 'Kode produk unik (opsional)',
                prefixIcon: const Icon(Icons.qr_code_outlined),
              ),
              const SizedBox(height: 16),

              AppTextField(
                controller: _descriptionController,
                label: 'Deskripsi',
                hintText: 'Deskripsi produk',
                maxLines: 4,
                prefixIcon: const Icon(Icons.description_outlined),
              ),
              const SizedBox(height: 24),

              // Pricing & Stock Section
              AppSectionHeader(title: 'Harga & Stok'),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _priceController,
                      label: 'Harga (Rp)',
                      hintText: '0',
                      keyboardType: TextInputType.number,
                      validator: _validatePrice,
                      prefixIcon: const Icon(Icons.attach_money_outlined),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: AppTextField(
                      controller: _stockController,
                      label: 'Stok',
                      hintText: '0',
                      keyboardType: TextInputType.number,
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
                keyboardType: TextInputType.number,
                validator: _validateMoq,
                prefixIcon: const Icon(Icons.shopping_cart_outlined),
              ),
              const SizedBox(height: 24),

              // Category & Unit Section
              AppSectionHeader(title: 'Kategori & Satuan'),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _selectedCategoryId,
                decoration: InputDecoration(
                  labelText: 'Kategori',
                  labelStyle: AppStyle.body.copyWith(
                    color: AppStyle.textSecondary,
                  ),
                  prefixIcon: const Icon(
                    Icons.category_outlined,
                    color: AppStyle.textSecondary,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppStyle.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppStyle.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppStyle.secondary),
                  ),
                ),
                items: [
                  if (_isLoadingCategories)
                    const DropdownMenuItem(
                      value: '',
                      enabled: false,
                      child: Text('Memuat kategori...'),
                    )
                  else
                    ..._categories.map(
                      (cat) => DropdownMenuItem(
                        value: cat['id'].toString(),
                        child: Text(cat['name']?.toString() ?? ''),
                      ),
                    ),
                ],
                onChanged: _isLoadingCategories
                    ? null
                    : (value) => setState(() => _selectedCategoryId = value),
                validator: (value) => value == null || value.isEmpty
                    ? 'Silakan pilih kategori'
                    : null,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _selectedUnitId,
                decoration: InputDecoration(
                  labelText: 'Satuan',
                  labelStyle: AppStyle.body.copyWith(
                    color: AppStyle.textSecondary,
                  ),
                  prefixIcon: const Icon(
                    Icons.straighten_outlined,
                    color: AppStyle.textSecondary,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppStyle.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppStyle.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppStyle.secondary),
                  ),
                ),
                items: [
                  if (_isLoadingUnits)
                    const DropdownMenuItem(
                      value: '',
                      enabled: false,
                      child: Text('Memuat satuan...'),
                    )
                  else
                    ..._productUnits.map(
                      (unit) => DropdownMenuItem(
                        value: unit['id'].toString(),
                        child: Text(
                          '${unit['name']} (${unit['abbreviation']})',
                        ),
                      ),
                    ),
                ],
                onChanged: _isLoadingUnits
                    ? null
                    : (value) => setState(() => _selectedUnitId = value),
                validator: (value) => value == null || value.isEmpty
                    ? 'Silakan pilih satuan'
                    : null,
              ),
              const SizedBox(height: 24),

              // Availability Section
              AppSectionHeader(title: 'Ketersediaan'),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppStyle.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Status Produk',
                            style: AppStyle.body.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _isAvailable
                                ? 'Produk tersedia untuk dibeli'
                                : 'Produk disembunyikan dari katalog',
                            style: AppStyle.caption.copyWith(
                              color: AppStyle.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: _isAvailable,
                      onChanged: (value) =>
                          setState(() => _isAvailable = value),
                      activeThumbColor: AppStyle.primary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Image Section
              AppSectionHeader(title: 'Gambar Produk'),
              const SizedBox(height: 16),

              GestureDetector(
                onTap: _selectedImage == null && _currentImageUrl == null
                    ? _pickImage
                    : null,
                child: Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _imageError != null
                          ? AppStyle.error
                          : (_selectedImage != null || _currentImageUrl != null
                                ? AppStyle.primary
                                : AppStyle.border),
                      width:
                          (_selectedImage != null || _currentImageUrl != null)
                          ? 2
                          : 1,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: (_selectedImage != null || _currentImageUrl != null)
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: _selectedImage != null
                                  ? Image.file(
                                      File(_selectedImage!.path),
                                      fit: BoxFit.cover,
                                    )
                                  : CachedNetworkImage(
                                      imageUrl: _currentImageUrl!,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) =>
                                          const SkeletonLoading(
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
                              child: GestureDetector(
                                onTap: _removeImage,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.cloud_upload_outlined,
                              size: 48,
                              color: AppStyle.textSecondary,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Ketuk untuk mengunggah gambar produk',
                              style: AppStyle.body.copyWith(
                                color: AppStyle.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Maks 5MB • JPG, PNG',
                              style: AppStyle.caption.copyWith(
                                color: AppStyle.textSecondary,
                              ),
                            ),
                          ],
                        ),
                ),
              ),

              if (_imageError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _imageError!,
                  style: AppStyle.caption.copyWith(color: AppStyle.error),
                ),
              ],
              const SizedBox(height: 24),

              // Submit + Cancel Actions
              AppButtonBuilder(
                button: AppButtonBuilder.primary(
                  label: _isSubmitting ? 'Memperbarui…' : 'Perbarui Produk',
                  onPressed: _isSubmitting ? null : _submit,
                  isLoading: _isSubmitting,
                  width: double.infinity,
                ),
              ),
              const SizedBox(height: AppStyle.space3),
              AppButtonBuilder(
                button: AppButtonBuilder.outline(
                  label: 'Batal',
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
