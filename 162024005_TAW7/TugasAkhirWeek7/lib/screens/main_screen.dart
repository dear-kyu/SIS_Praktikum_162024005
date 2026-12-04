import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import '../models/drink.dart';
import '../repositories/product_repository.dart';
import '../utils/app_theme.dart';
import '../utils/page_transitions.dart';
import '../widgets/glass_container.dart';
import 'add_product.dart';
import 'cart_page.dart';
import 'edit_product.dart';
import 'home_page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final ProductRepository _repository = ProductRepository();
  final List<CartItem> _cartItems = [];
  final List<Drink> _drinkList = [];
  final Set<int> _locallyCreatedProductIds = {};

  int _selectedIndex = 0;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchProducts(showLoading: false);
  }

  Future<void> _fetchProducts({bool showLoading = true}) async {
    if (showLoading && mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      // ID awal dari API digunakan agar detail produk bisa dipanggil dengan ID yang sama.
      final products = await _repository.getProducts(limit: 4);
      if (!mounted) return;
      setState(() {
        _drinkList
          ..clear()
          ..addAll(products);
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<Drink> _createProduct(Drink product) async {
    final createdProduct = await _repository.createProduct(
      title: product.title,
      price: product.price,
      description: product.description,
      thumbnail: product.thumbnail,
    );

    if (!mounted) return createdProduct;

    // DummyJSON tidak menyimpan hasil POST. Jika server mengembalikan ID
    // simulasi yang sama untuk beberapa POST, gunakan ID lokal yang unik.
    var productForList = createdProduct;
    if (_drinkList.any((item) => item.id == createdProduct.id)) {
      var localId = 101;
      while (_drinkList.any((item) => item.id == localId)) {
        localId++;
      }
      productForList = createdProduct.copyWith(id: localId);
    }

    setState(() {
      _drinkList.insert(0, productForList);
      _locallyCreatedProductIds.add(productForList.id);
    });
    return productForList;
  }

  Future<Drink> _updateProduct(Drink product) async {
    final updatedProduct = await _repository.updateProduct(product: product);
    if (!mounted) return updatedProduct;

    setState(() {
      final index = _drinkList.indexWhere((item) => item.id == product.id);
      if (index != -1) {
        // copyWith memperbarui list lokal setelah API PUT berhasil.
        _drinkList[index] = _drinkList[index].copyWith(
          title: updatedProduct.title,
          price: updatedProduct.price,
          description: updatedProduct.description,
          thumbnail: updatedProduct.thumbnail,
          category: updatedProduct.category,
          rating: updatedProduct.rating,
        );
      }
    });
    return updatedProduct;
  }

  Future<void> _deleteProduct(int id) async {
    await _repository.deleteProduct(id);
    if (!mounted) return;
    setState(() {
      _drinkList.removeWhere((product) => product.id == id);
      _locallyCreatedProductIds.remove(id);
    });
  }

  Future<Drink> _getProductDetail(int id) {
    // DummyJSON menyimulasikan POST dan tidak menyimpan produk baru secara permanen.
    // Karena itu detail produk yang baru ditambahkan dibaca dari daftar lokal.
    if (_locallyCreatedProductIds.contains(id)) {
      final localProduct = _drinkList.where((product) => product.id == id);
      if (localProduct.isNotEmpty) {
        return Future<Drink>.value(localProduct.first);
      }
    }
    return _repository.getProductDetail(id);
  }

  void _navigateToAddPage() {
    Navigator.push(
      context,
      AppPageRoute.slideUp(AddProductPage(onSave: _createProduct)),
    );
  }

  void _navigateToEditPage(Drink product) {
    Navigator.push(
      context,
      AppPageRoute.slideUp(
        EditProductPage(
          existingDrink: product,
          onSave: _updateProduct,
        ),
      ),
    );
  }

  void _addToCart(Drink product, int quantity) {
    setState(() {
      final index = _cartItems.indexWhere((item) => item.drink.id == product.id);
      if (index != -1) {
        _cartItems[index].quantity += quantity;
      } else {
        _cartItems.add(CartItem(drink: product, quantity: quantity));
      }
    });
  }

  void _removeFromCart(int productId) {
    setState(() {
      _cartItems.removeWhere((item) => item.drink.id == productId);
    });
  }

  void _clearCart() {
    setState(_cartItems.clear);
  }

  Widget _buildLoadingState() {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Color(0xFF38BDF8)),
              SizedBox(height: 14),
              Text('Memuat produk dari API...', style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_rounded, color: Colors.redAccent, size: 54),
                const SizedBox(height: 14),
                const Text(
                  'Produk tidak dapat dimuat',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  _errorMessage ?? 'Terjadi kesalahan saat mengambil data.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFFCBD5E1)),
                ),
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  onPressed: () => _fetchProducts(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildPages() {
    return [
      HomePage(
        drinkList: _drinkList,
        onAddToCart: _addToCart,
        onAdd: _navigateToAddPage,
        onEdit: _navigateToEditPage,
        onDelete: _deleteProduct,
        onFetchDetail: _getProductDetail,
      ),
      CartPage(
        cartItems: _cartItems,
        onRemoveFromCart: _removeFromCart,
        onClearCart: _clearCart,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return _buildLoadingState();
    if (_errorMessage != null) return _buildErrorState();

    final pages = _buildPages();
    final totalCartQuantity = _cartItems.fold<int>(
      0,
      (sum, item) => sum + item.quantity,
    );

    return Scaffold(
      extendBody: true,
      body: GlassBackground(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: pages[_selectedIndex],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
          child: GlassContainer(
            height: 68,
            borderRadius: BorderRadius.circular(26),
            blur: 24,
            opacity: 0.14,
            borderColor: Colors.white.withValues(alpha: 0.22),
            borderWidth: 1.2,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
              BoxShadow(
                color: AppTheme.primary.withValues(alpha: 0.18),
                blurRadius: 16,
                offset: const Offset(0, 2),
              ),
            ],
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  index: 0,
                  icon: Icons.grid_view_rounded,
                  label: 'Katalog Produk',
                  isSelected: _selectedIndex == 0,
                ),
                _buildNavItem(
                  index: 1,
                  icon: Icons.shopping_bag_rounded,
                  label: 'Keranjang',
                  badgeCount: totalCartQuantity,
                  isSelected: _selectedIndex == 1,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
    int badgeCount = 0,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    AppTheme.primary.withValues(alpha: 0.75),
                    AppTheme.accent.withValues(alpha: 0.75),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.primary.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Badge(
              label: Text(
                badgeCount.toString(),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: Colors.white),
              ),
              isLabelVisible: badgeCount > 0,
              backgroundColor: const Color(0xFFEF4444),
              child: Icon(
                icon,
                size: 22,
                color: isSelected ? Colors.white : const Color(0xFF94A3B8),
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Colors.white,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
