import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:provider/provider.dart';
import '../../models/product_model.dart';
import '../../models/category_model.dart';
import '../../viewmodel/home_viewmodel.dart';
import '../../viewmodel/cart_viewmodel.dart';
import '../products/product_list_screen.dart'; // Add this import

class HomeScreen extends StatefulWidget {
  static const routeName = '/home';
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String? _selectedAgeStage;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final homeVM = context.read<HomeViewModel>();
      final cartVM = context.read<CartViewModel>();

      // First try to load from API
      homeVM.fetchCategories();
      homeVM.fetchProducts();

      // If no data after 3 seconds, add dummy data for testing
      Future.delayed(const Duration(seconds: 3), () {
        if (homeVM.categories.isEmpty && homeVM.products.isEmpty) {
          homeVM.addDummyData();
        }
      });

      cartVM.fetchCart();
    });

    _searchController.addListener(() {
      final query = _searchController.text.trim();
      if (query.length > 2 || query.isEmpty) {
        context.read<HomeViewModel>().setSearchQuery(query);
      }
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        context.read<HomeViewModel>().fetchMoreProducts();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: Consumer<HomeViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading && viewModel.products.isEmpty) {
            return _buildLoadingScreen();
          }

          return RefreshIndicator(
            onRefresh: () async {
              await viewModel.refreshData();
              await context.read<CartViewModel>().fetchCart();
            },
            color: Colors.pink,
            backgroundColor: Colors.white,
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Search Bar
                      _buildSearchBar(viewModel),
                      const SizedBox(height: 10),

                      // Carousel Slider
                      _buildCarouselSlider(viewModel),
                      const SizedBox(height: 15),

                      // Special Offers
                      _buildSpecialOffers(),
                      const SizedBox(height: 20),

                      // Quick Actions
                      _buildQuickActions(),
                      const SizedBox(height: 20),

                      // Categories
                      _buildCategoriesSection(viewModel),
                      const SizedBox(height: 20),

                      // Baby Age Filter
                      _buildBabyStageFilter(),
                      const SizedBox(height: 20),

                      // Featured Products
                      _buildFeaturedSection(viewModel),
                      const SizedBox(height: 20),

                      // All Products Header
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              viewModel.selectedCategoryId == 0
                                  ? 'All Products'
                                  : 'Category Products',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (viewModel.selectedCategoryId > 0)
                              TextButton(
                                onPressed: () => viewModel.setCategory(0),
                                child: Text(
                                  'Clear Filter',
                                  style: TextStyle(
                                    color: Colors.pink[400],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),

                // All Products Grid - SliverGrid use karein for better performance
                viewModel.products.isEmpty
                    ? SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.shopping_bag_outlined,
                            size: 60,
                            color: Colors.grey[300],
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'No products found',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                    : SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.54, // Mobile friendly aspect ratio
                    ),
                    delegate: SliverChildBuilderDelegate(
                          (context, index) {
                        return _buildProductCardLarge(viewModel.products[index]);
                      },
                      childCount: viewModel.products.length,
                    ),
                  ),
                ),

                // Loading more indicator
                if (viewModel.isFetchingMore)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: CircularProgressIndicator(color: Colors.pink),
                      ),
                    ),
                  ),

                // Bottom padding
                const SliverToBoxAdapter(
                  child: SizedBox(height: 40),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  // ============ APP BAR ============
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 2,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'BabyShopHub',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.pink[400],
            ),
          ),
          Text(
            'Premium Baby Products',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
      actions: [
        Consumer<CartViewModel>(
          builder: (context, cartVM, child) {
            return Stack(
              children: [
                IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.pink[50],
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.pink.shade100, width: 1),
                    ),
                    child: Icon(
                      Icons.shopping_cart_outlined,
                      color: Colors.pink[400],
                      size: 22,
                    ),
                  ),
                  onPressed: () {
                    cartVM.fetchCart().then((_) {
                      Navigator.pushNamed(context, '/cart');
                    });
                  },
                ),
                if (cartVM.itemCount > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        cartVM.itemCount > 99 ? '99+' : cartVM.itemCount.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  // ============ LOADING SCREEN ============
  Widget _buildLoadingScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: Colors.pink[400],
            strokeWidth: 3,
          ),
          const SizedBox(height: 20),
          Text(
            'Loading Baby Products...',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  // ============ SEARCH BAR ============
  Widget _buildSearchBar(HomeViewModel viewModel) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.grey.shade300, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            spreadRadius: 1,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.search, color: Colors.pink[400], size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search diapers, clothes, toys, feeding...',
                hintStyle: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 14,
                ),
                border: InputBorder.none,
              ),
              style: const TextStyle(
                fontSize: 15,
                color: Colors.black87,
              ),
            ),
          ),
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: Icon(Icons.clear, color: Colors.grey.shade500, size: 20),
              onPressed: () {
                _searchController.clear();
                viewModel.setSearchQuery('');
              },
            ),
        ],
      ),
    );
  }

  // ============ CAROUSEL SLIDER ============
  Widget _buildCarouselSlider(HomeViewModel viewModel) {
    return Column(
      children: [
        Container(
          height: 180,
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: CarouselSlider(
            items: viewModel.carouselItems.map((item) {
              return Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    children: [
                      Image.network(
                        item['imageUrl'] as String,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            color: Colors.grey[100],
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: Colors.pink,
                              ),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.pink[50],
                            child: Center(
                              child: Icon(
                                Icons.child_care,
                                size: 60,
                                color: Colors.pink[200],
                              ),
                            ),
                          );
                        },
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.black.withOpacity(0.6),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              item['title'] as String,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item['subtitle'] as String,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
            options: CarouselOptions(
              height: 180,
              aspectRatio: 16 / 9,
              viewportFraction: 0.9,
              enableInfiniteScroll: true,
              autoPlay: true,
              autoPlayInterval: const Duration(seconds: 4),
              enlargeCenterPage: true,
              onPageChanged: (index, reason) {
                viewModel.updateCarouselIndex(index);
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        Consumer<HomeViewModel>(
          builder: (context, viewModel, child) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                viewModel.carouselItems.length,
                    (index) => Container(
                  width: viewModel.currentCarouselIndex == index ? 24 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: viewModel.currentCarouselIndex == index
                        ? Colors.pink[400]!
                        : Colors.grey[300],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // ============ SPECIAL OFFERS ============
  Widget _buildSpecialOffers() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🔥 Special Offers',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 120,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildOfferCard('Flash Sale', '20% OFF', 'Ends soon', Colors.red),
                _buildOfferCard('Weekend Deal', 'Buy 1 Get 1', 'Selected Items', Colors.orange),
                _buildOfferCard('New User', 'Extra 10%', 'Code: BABY10', Colors.green),
                _buildOfferCard('Free Shipping', 'Over \$50', 'Limited Time', Colors.blue),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfferCard(String title, String offer, String subtitle, Color color) {
    return Container(
        width: 180,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              offer,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
    );
  }

  // ============ QUICK ACTIONS ============
  Widget _buildQuickActions() {
    List<Map<String, dynamic>> actions = [
      {'icon': Icons.local_offer_outlined, 'label': 'Deals', 'color': Colors.red},
      {'icon': Icons.card_giftcard_outlined, 'label': 'Gifts', 'color': Colors.purple},
      {'icon': Icons.local_shipping_outlined, 'label': 'Fast Delivery', 'color': Colors.blue},
      {'icon': Icons.support_agent_outlined, 'label': '24/7 Support', 'color': Colors.green},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Services',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1,
            ),
            itemCount: actions.length,
            itemBuilder: (context, index) {
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      actions[index]['icon'] as IconData,
                      color: actions[index]['color'] as Color,
                      size: 24,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      actions[index]['label'] as String,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ============ CATEGORIES SECTION ============
  Widget _buildCategoriesSection(HomeViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Shop by Category',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 50,
            child: viewModel.categories.isEmpty
                ? _buildCategoriesLoading()
                : ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: viewModel.categories.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _buildAllCategoryButton(viewModel);
                }
                return _buildCategoryButton(viewModel, index - 1);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesLoading() {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              color: Colors.pink[400],
              strokeWidth: 2.5,
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'Loading categories...',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllCategoryButton(HomeViewModel viewModel) {
    final isSelected = viewModel.selectedCategoryIndex == 0;
    return GestureDetector(
      onTap: () => viewModel.selectCategory(0),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.pink[400] : Colors.grey[100],
          borderRadius: BorderRadius.circular(25),
        ),
        child: Row(
          children: [
            Icon(
              Icons.grid_view,
              size: 16,
              color: isSelected ? Colors.white : Colors.grey[700],
            ),
            const SizedBox(width: 6),
            Text(
              'All',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: isSelected ? Colors.white : Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryButton(HomeViewModel viewModel, int index) {
    final category = viewModel.categories[index];
    final isSelected = viewModel.selectedCategoryIndex == index + 1;

    return GestureDetector(
      onTap: () => viewModel.selectCategory(index + 1),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.pink[400] : Colors.grey[100],
          borderRadius: BorderRadius.circular(25),
        ),
        child: Text(
          category.name,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: isSelected ? Colors.white : Colors.grey[700],
          ),
        ),
      ),
    );
  }

  // ============ BABY AGE FILTER ============
  Widget _buildBabyStageFilter() {
    final List<Map<String, String>> stages = [
      {'label': '👶 Newborn', 'age': '0-3 Months'},
      {'label': '👶 Infant', 'age': '3-12 Months'},
      {'label': '🧒 Toddler', 'age': '1-3 Years'},
      {'label': '🧑 Preschool', 'age': '3-5 Years'},
      {'label': '🌟 All Ages', 'age': 'All'},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Shop by Baby Age',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: stages.length,
              itemBuilder: (context, index) {
                final isSelected = _selectedAgeStage == stages[index]['label'];
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedAgeStage = stages[index]['label'];
                    });
                    // Implement age-based filtering
                  },
                  child: Container(
                    width: 90,
                    margin: EdgeInsets.only(
                      right: index == stages.length - 1 ? 0 : 12,
                    ),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.pink[50] : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? Colors.pink.shade300 : Colors.grey.shade200,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          stages[index]['label']!.split(' ')[0],
                          style: const TextStyle(fontSize: 24),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          stages[index]['age']!,
                          style: TextStyle(
                            fontSize: 10,
                            color: isSelected ? Colors.pink[400] : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ============ FEATURED SECTION ============
  Widget _buildFeaturedSection(HomeViewModel viewModel) {
    final featuredProducts = viewModel.featuredProducts;
    if (featuredProducts.isEmpty) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '⭐ Popular Products',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    ProductListScreen.routeName,
                    arguments: {
                      'categoryName': 'Popular Products',
                      'categoryId': 0,
                    },
                  );
                },
                child: Row(
                  children: [
                    Text(
                      'View All',
                      style: TextStyle(
                        color: Colors.pink[400],
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 14,
                      color: Colors.pink[400],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 260,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: featuredProducts.length,
              itemBuilder: (context, index) {
                final product = featuredProducts[index];
                return Container(
                  width: 170,
                  margin: EdgeInsets.only(
                    right: index == featuredProducts.length - 1 ? 0 : 16,
                  ),
                  child: _buildProductCardSmall(product),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ============ PRODUCT CARD LARGE ============
  Widget _buildProductCardLarge(ProductModel product) {
    return Consumer<CartViewModel>(
      builder: (context, cartVM, child) {
        final isInCart = cartVM.isProductInCart(product.id);
        final cartItem = cartVM.getCartItemForProduct(product.id);

        return Card(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: InkWell(
            onTap: () {
              Navigator.pushNamed(
                context,
                '/product-detail',
                arguments: product.id,
              );
            },
            borderRadius: BorderRadius.circular(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Container - FIXED
                Container(
                  height: 130,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                    color: Colors.grey.shade100,
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                    child: Image.network(
                      _getProductImageUrl(product),
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            color: Colors.pink[400],
                            strokeWidth: 2,
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[200],
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.shopping_bag_outlined,
                                  size: 40,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  product.name.length > 15
                                      ? '${product.name.substring(0, 15)}...'
                                      : product.name,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // Product Details - FIXED
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: SizedBox(
                    height: 70,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Product Name
                        SizedBox(
                          height: 32,
                          child: Text(
                            product.name,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              height: 1.2,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),

                        // Price and Rating
                        Row(
                          children: [
                            Text(
                              '\$${product.price}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.pink[400],
                              ),
                            ),
                            const Spacer(),
                            Row(
                              children: [
                                Icon(
                                  Icons.star,
                                  color: Colors.amber[600],
                                  size: 14,
                                ),
                                const SizedBox(width: 2),
                                const Text(
                                  '4.5',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Add to Cart Button - FIXED
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                  child: SizedBox(
                    height: 35,
                    child: _buildCartButton(cartVM, product, isInCart, cartItem),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============ PRODUCT CARD SMALL ============
  Widget _buildProductCardSmall(ProductModel product) {
    return Consumer<CartViewModel>(
      builder: (context, cartVM, child) {
        final isInCart = cartVM.isProductInCart(product.id);
        final cartItem = cartVM.getCartItemForProduct(product.id);

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: InkWell(
            onTap: () {
              Navigator.pushNamed(
                context,
                '/product-detail',
                arguments: product.id,
              );
            },
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 240,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image Container - FIXED
                  Container(
                    height: 150,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                      color: Colors.grey.shade100,
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                      child: Image.network(
                        _getProductImageUrl(product),
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              color: Colors.pink[400],
                              strokeWidth: 2,
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[200],
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.shopping_bag_outlined,
                                    size: 40,
                                    color: Colors.grey[400],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    product.name.length > 12
                                        ? '${product.name.substring(0, 12)}...'
                                        : product.name,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // Product Details - FIXED
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Product Name
                          Text(
                            product.name,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              height: 1.2,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),

                          // Price and Rating
                          Row(
                            children: [
                              Text(
                                '\$${product.price}',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.pink[400],
                                ),
                              ),
                              const Spacer(),
                              Row(
                                children: [
                                  Icon(
                                    Icons.star,
                                    color: Colors.amber[600],
                                    size: 12,
                                  ),
                                  const SizedBox(width: 2),
                                  const Text(
                                    '4.5',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          // Add to Cart Button
                          SizedBox(
                            height: 32,
                            child: _buildCartButton(cartVM, product, isInCart, cartItem),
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
      },
    );
  }

  // ============ CART BUTTON ============
  Widget _buildCartButton(CartViewModel cartVM, ProductModel product, bool isInCart, cartItem) {
    if (isInCart && cartItem != null) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.pink[50],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.pink.shade100),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              onPressed: () {
                cartVM.updateQuantity(cartItem, cartItem.quantity - 1);
              },
              icon: Icon(
                Icons.remove,
                size: 16,
                color: Colors.pink[400],
              ),
              padding: EdgeInsets.zero,
            ),
            Text(
              cartItem.quantity.toString(),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.pink[400],
              ),
            ),
            IconButton(
              onPressed: () {
                cartVM.updateQuantity(cartItem, cartItem.quantity + 1);
              },
              icon: Icon(
                Icons.add,
                size: 16,
                color: Colors.pink[400],
              ),
              padding: EdgeInsets.zero,
            ),
          ],
        ),
      );
    } else {
      return ElevatedButton(
        onPressed: product.stock > 0
            ? () {
          cartVM.addToCart(product);
        }
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.pink[400],
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 36),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: const Text(
          'Add to Cart',
          style: TextStyle(fontSize: 12),
        ),
      );
    }
  }

  // ============ BOTTOM NAVIGATION BAR ============
  Widget _buildBottomNavigationBar() {
    return Consumer<CartViewModel>(
      builder: (context, cartVM, child) {
        final cartItemCount = cartVM.itemCount;

        return Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                blurRadius: 15,
                spreadRadius: 2,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            child: BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.white,
              selectedItemColor: Colors.pink[400],
              unselectedItemColor: Colors.grey.shade600,
              selectedLabelStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 11,
              ),
              elevation: 0,
              currentIndex: _currentIndex,
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });

                switch (index) {
                  case 0:
                  // Already on home
                    break;
                  case 1:
                    Navigator.pushNamed(context, '/categories');
                    break;
                  case 2:
                  // Refresh cart before navigating
                    cartVM.fetchCart().then((_) {
                      Navigator.pushNamed(context, '/cart');
                    });
                    break;
                  case 3:
                    Navigator.pushNamed(context, '/profile');
                    break;
                }
              },
              items: [
                BottomNavigationBarItem(
                  icon: Icon(
                    _currentIndex == 0
                        ? Icons.home_filled
                        : Icons.home_outlined,
                    size: 24,
                  ),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(
                    _currentIndex == 1
                        ? Icons.category
                        : Icons.category_outlined,
                    size: 24,
                  ),
                  label: 'Categories',
                ),
                BottomNavigationBarItem(
                  icon: Stack(
                    children: [
                      Icon(
                        _currentIndex == 2
                            ? Icons.shopping_bag
                            : Icons.shopping_bag_outlined,
                        size: 24,
                      ),
                      if (cartItemCount > 0)
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            child: Text(
                              cartItemCount > 99 ? '99+' : cartItemCount.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  ),
                  label: 'Cart',
                ),
                BottomNavigationBarItem(
                  icon: Icon(
                    _currentIndex == 3
                        ? Icons.person
                        : Icons.person_outline,
                    size: 24,
                  ),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============ HELPER METHODS ============

  // Product image URL handle karne ke liye helper method
  String _getProductImageUrl(ProductModel product) {
    // Agar product ki image URL valid nahi hai to placeholder use karein
    if (product.imageUrl.isEmpty ||
        !product.imageUrl.startsWith('http') ||
        product.imageUrl.contains('example.com')) {
      return _getPlaceholderImage(product.categoryId);
    }
    return product.imageUrl;
  }

  // Placeholder images ke liye helper method
  String _getPlaceholderImage(int categoryId) {
    switch (categoryId) {
      case 1: // Diapers
        return 'https://i.pinimg.com/736x/12/84/04/1284047544860ef6c485324d1d78620b.jpg';
      case 2: // Clothes
        return 'https://i.pinimg.com/1200x/5f/fd/96/5ffd96009bccfcfdd357443722a89fa3.jpg';
      case 3: // Toys
        return 'https://i.pinimg.com/1200x/8e/2a/2d/8e2a2de81aba2fb0ab009c344a569cf5.jpg';
      default:
        return 'https://i.pinimg.com/736x/12/84/04/1284047544860ef6c485324d1d78620b.jpg';
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}