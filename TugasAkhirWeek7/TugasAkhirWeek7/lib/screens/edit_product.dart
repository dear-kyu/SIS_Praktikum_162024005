import 'package:flutter/material.dart';

import '../models/product.dart';
import '../utils/app_theme.dart';
import '../widgets/case_image_widget.dart';
import '../widgets/glass_container.dart';

class EditProductPage extends StatefulWidget {
  final Future<Product> Function(Product product) onSave;
  final Product existingDrink;

  const EditProductPage({
    super.key,
    required this.onSave,
    required this.existingDrink,
  });

  @override
  State<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _priceController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _thumbnailController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.existingDrink.title);
    _priceController = TextEditingController(text: widget.existingDrink.price.toString());
    _descriptionController = TextEditingController(text: widget.existingDrink.description);
    _thumbnailController = TextEditingController(text: widget.existingDrink.thumbnail);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _thumbnailController.dispose();
    super.dispose();
  }

  String? _validateThumbnail(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Thumbnail wajib diisi';
    final uri = Uri.tryParse(text);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https') || uri.host.isEmpty) {
      return 'Masukkan URL gambar yang valid';
    }
    return null;
  }

  Future<void> _submitForm() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;

    final updatedProduct = widget.existingDrink.copyWith(
      title: _titleController.text.trim(),
      price: double.parse(_priceController.text.trim()),
      description: _descriptionController.text.trim(),
      thumbnail: _thumbnailController.text.trim(),
    );

    setState(() => _isSaving = true);
    try {
      final savedProduct = await widget.onSave(updatedProduct);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Produk "${savedProduct.title}" berhasil diperbarui.'),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui produk: $error'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: Row(
                  children: [
                    GlassContainer(
                      width: 44,
                      height: 44,
                      borderRadius: BorderRadius.circular(14),
                      blur: 16,
                      opacity: 0.16,
                      borderColor: Colors.white.withValues(alpha: 0.22),
                      padding: EdgeInsets.zero,
                      child: IconButton(
                        onPressed: _isSaving ? null : () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Text(
                        'Edit Produk',
                        style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                    children: [
                      GlassContainer(
                        padding: const EdgeInsets.all(14),
                        borderRadius: BorderRadius.circular(20),
                        blur: 18,
                        opacity: 0.12,
                        borderColor: Colors.white.withValues(alpha: 0.18),
                        child: Row(
                          children: [
                            CaseImageWidget(
                              imageUrl: _thumbnailController.text,
                              title: _titleController.text,
                              width: 76,
                              height: 82,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                'Mengubah produk dengan ID #${widget.existingDrink.id}. Perubahan akan dikirim melalui request PUT.',
                                style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13, height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _titleController,
                        style: const TextStyle(color: Colors.white),
                        decoration: AppTheme.glassInputDecoration(
                          labelText: 'Nama Produk',
                          prefixIcon: const Icon(Icons.shopping_bag_outlined),
                        ),
                        validator: (value) => value == null || value.trim().isEmpty
                            ? 'Nama produk wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _priceController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: const TextStyle(color: Colors.white),
                        decoration: AppTheme.glassInputDecoration(
                          labelText: 'Harga (USD)',
                          prefixIcon: const Icon(Icons.attach_money_rounded),
                        ),
                        validator: (value) {
                          final price = double.tryParse((value ?? '').trim());
                          if (value == null || value.trim().isEmpty) return 'Harga wajib diisi';
                          if (price == null || !price.isFinite || price <= 0) return 'Harga harus berupa angka lebih dari 0';
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _descriptionController,
                        minLines: 3,
                        maxLines: 5,
                        style: const TextStyle(color: Colors.white),
                        decoration: AppTheme.glassInputDecoration(
                          labelText: 'Deskripsi Produk',
                          prefixIcon: const Icon(Icons.description_outlined),
                        ),
                        validator: (value) => value == null || value.trim().isEmpty
                            ? 'Deskripsi wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _thumbnailController,
                        keyboardType: TextInputType.url,
                        style: const TextStyle(color: Colors.white),
                        decoration: AppTheme.glassInputDecoration(
                          labelText: 'Thumbnail URL',
                          prefixIcon: const Icon(Icons.image_outlined),
                        ),
                        validator: _validateThumbnail,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: _isSaving ? null : _submitForm,
                          icon: _isSaving
                              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Icon(Icons.save_outlined),
                          label: Text(_isSaving ? 'Memperbarui...' : 'Update Produk'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
