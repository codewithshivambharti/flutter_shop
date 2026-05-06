import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<ProductProvider>(context, listen: false);
      provider.fetchCategories();
      provider.fetchProducts();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Search Bar ──────────────────────
          _buildSearchBar(productProvider),

          // ── Categories ──────────────────────
          _buildCategories(productProvider),

          // ── Products Grid ───────────────────
          _buildProductsGrid(productProvider),
        ],
      ),
    );
  }

  // ── Search Bar ──────────────────────────────
  Widget _buildSearchBar(ProductProvider provider) {
    return Padding(
      padding: EdgeInsets.all(16),
      child: TextField(
        controller: _searchCtrl,
        decoration: InputDecoration(
          hintText: 'Search products...',
          prefixIcon: Icon(Icons.search, color: Colors.deepPurple),
          suffixIcon: _searchCtrl.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear),
                  onPressed: () {
                    _searchCtrl.clear();
                    provider.reset();
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide(color: Colors.deepPurple),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide(color: Colors.deepPurple, width: 2),
          ),
          filled: true,
          fillColor: Colors.deepPurple.shade50,
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
        onChanged: (value) {
          setState(() {}); // suffix icon update ke liye
          if (value.isEmpty) {
            provider.reset();
          } else {
            provider.search(value);
          }
        },
      ),
    );
  }

  // ── Categories ───────────────────────────────
  Widget _buildCategories(ProductProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Categories',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(height: 10),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 12),
            itemCount: provider.categories.length + 1, // +1 for "All"
            itemBuilder: (ctx, i) {
              // All button
              if (i == 0) {
                final isSelected = provider.selectedCategory == 0;
                return _CategoryItem(
                  emoji: '🛍️',
                  name: 'All',
                  isSelected: isSelected,
                  onTap: () => provider.selectCategory(0),
                );
              }

              final cat = provider.categories[i - 1];
              final isSelected = provider.selectedCategory == cat.id;

              return _CategoryItem(
                emoji: cat.emoji,
                name: cat.name,
                isSelected: isSelected,
                onTap: () => provider.selectCategory(cat.id),
              );
            },
          ),
        ),
        SizedBox(height: 16),
      ],
    );
  }

  // ── Products Grid ────────────────────────────
  Widget _buildProductsGrid(ProductProvider provider) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title + Count
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  provider.searchQuery.isNotEmpty
                      ? 'Results for "${provider.searchQuery}"'
                      : 'Products',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${provider.products.length} items',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),

          // Loading
          if (provider.loading)
            Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(),
              ),
            )

          // Empty
          else if (provider.products.isEmpty)
            Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: Column(
                  children: [
                    Icon(Icons.search_off, size: 64, color: Colors.grey),
                    SizedBox(height: 12),
                    Text(
                      'Koi product nahi mila',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  ],
                ),
              ),
            )

          // Products Grid
          else
            GridView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: provider.products.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.78,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (ctx, i) {
                return _ProductCard(product: provider.products[i]);
              },
            ),

          SizedBox(height: 80), // Bottom nav space
        ],
      ),
    );
  }
}

// ── Category Item ──────────────────────────────
class _CategoryItem extends StatelessWidget {
  final String emoji;
  final String name;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryItem({
    required this.emoji,
    required this.name,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          children: [
            AnimatedContainer(
              duration: Duration(milliseconds: 200),
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color:
                    isSelected ? Colors.deepPurple : Colors.deepPurple.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? Colors.deepPurple : Colors.transparent,
                  width: 2,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: Colors.deepPurple.withOpacity(0.3),
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        )
                      ]
                    : [],
              ),
              child: Center(
                child: Text(emoji, style: TextStyle(fontSize: 28)),
              ),
            ),
            SizedBox(height: 6),
            Text(
              name,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.deepPurple : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Product Card ───────────────────────────────
class _ProductCard extends StatelessWidget {
  final Product product;
  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context, listen: false);

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Emoji
            Text(product.emoji, style: TextStyle(fontSize: 44)),
            SizedBox(height: 6),

            // Category
            Text(
              product.categoryName,
              style: TextStyle(
                  fontSize: 10,
                  color: Colors.deepPurple,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1),
            ),

            // Name
            Text(
              product.name,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 4),

            // Description
            Text(
              product.description,
              style: TextStyle(color: Colors.grey, fontSize: 11),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

            Spacer(),

            // Price + Add
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '\$${product.price}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.deepPurple,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    cart.add(CartProduct(
                      id: product.id,
                      name: product.name,
                      price: product.price,
                      emoji: product.emoji,
                    ));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${product.name} added! 🛒'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.deepPurple,
                    child: Icon(Icons.add, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
