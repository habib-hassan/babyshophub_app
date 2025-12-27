// lib/view/categories/categories_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/category_viewmodel.dart';
import '../../models/category_model.dart';

class CategoriesScreen extends StatefulWidget {
  static const routeName = '/categories';
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  bool _initialLoad = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCategories();
    });
  }

  Future<void> _loadCategories() async {
    if (_initialLoad) {
      final categoryVM = Provider.of<CategoryViewModel>(context, listen: false);
      await categoryVM.fetchCategories();
      _initialLoad = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
      floatingActionButton: _buildRefreshButton(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'All Categories',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
      centerTitle: true,
      elevation: 1,
      backgroundColor: Colors.white,
      foregroundColor: Colors.black87,
      actions: [
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: _searchCategories,
        ),
      ],
    );
  }

  Widget _buildBody() {
    return Consumer<CategoryViewModel>(
      builder: (context, categoryVM, child) {
        // Show loading state
        if (categoryVM.isLoading && categoryVM.categories.isEmpty) {
          return _buildLoadingState();
        }

        // Show error state
        if (categoryVM.errorMessage != null && categoryVM.categories.isEmpty) {
          return _buildErrorState(categoryVM.errorMessage!);
        }

        // Show empty state
        if (categoryVM.categories.isEmpty) {
          return _buildEmptyState();
        }

        // Show categories list
        return _buildCategoriesList(categoryVM);
      },
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: Colors.pink[400],
            strokeWidth: 3,
          ),
          const SizedBox(height: 20),
          const Text(
            'Loading Categories from Server...',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Please wait while we fetch your categories',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.wifi_off,
              size: 80,
              color: Colors.red[300],
            ),
            const SizedBox(height: 20),
            const Text(
              'Connection Error',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                error,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    final categoryVM = Provider.of<CategoryViewModel>(context, listen: false);
                    categoryVM.fetchCategories();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pink[400],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: const Text(
                    'Retry',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                OutlinedButton(
                  onPressed: () {
                    // Navigate to home
                    Navigator.pop(context);
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    side: BorderSide(color: Colors.pink[400]!),
                  ),
                  child: Text(
                    'Go Home',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.pink[400],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.category_outlined,
              size: 100,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 20),
            const Text(
              'No Categories Available',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 10),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Categories will appear here once added by the admin',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                final categoryVM = Provider.of<CategoryViewModel>(context, listen: false);
                categoryVM.fetchCategories();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink[400],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: const Text(
                'Refresh',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoriesList(CategoryViewModel categoryVM) {
    return RefreshIndicator(
      onRefresh: () async {
        await categoryVM.fetchCategories();
      },
      color: Colors.pink[400],
      backgroundColor: Colors.white,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: categoryVM.categories.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final category = categoryVM.categories[index];
          return _buildCategoryCard(category);
        },
      ),
    );
  }

  Widget _buildCategoryCard(CategoryModel category) {
    final color = _getCategoryColor(category.slug);
    final icon = _getCategoryIcon(category.slug);

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      child: InkWell(
        onTap: () {
          _navigateToCategoryProducts(category);
        },
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Category Icon
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      color.withOpacity(0.8),
                      color.withOpacity(0.4),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),

              // Category Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 16,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${category.productsCount} products',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // View Button
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: color.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 14,
                      color: color,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRefreshButton() {
    return FloatingActionButton(
      onPressed: () {
        final categoryVM = Provider.of<CategoryViewModel>(context, listen: false);
        categoryVM.fetchCategories();
      },
      backgroundColor: Colors.pink[400],
      foregroundColor: Colors.white,
      child: const Icon(Icons.refresh),
    );
  }

  void _searchCategories() {
    showSearch(
      context: context,
      delegate: _CategorySearchDelegate(),
    );
  }

  void _navigateToCategoryProducts(CategoryModel category) {
    Navigator.pushNamed(
      context,
      '/product-list',
      arguments: {
        'category': category,
        'categoryId': category.id,
        'categoryName': category.name,
      },
    );
  }

  Color _getCategoryColor(String slug) {
    // Generate color based on slug
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.pink,
      Colors.amber,
      Colors.teal,
      Colors.purple,
      Colors.orange,
      Colors.indigo,
      Colors.cyan,
      Colors.deepOrange,
    ];

    // Create a hash from slug to get consistent color
    int hash = 0;
    for (int i = 0; i < slug.length; i++) {
      hash = slug.codeUnitAt(i) + ((hash << 5) - hash);
    }

    return colors[hash.abs() % colors.length];
  }

  IconData _getCategoryIcon(String slug) {
    final iconMap = {
      'diapers': Icons.child_friendly,
      'feeding': Icons.restaurant,
      'clothes': Icons.checkroom,
      'toys': Icons.toys,
      'bath': Icons.bathtub,
      'safety': Icons.security,
      'furniture': Icons.crib,
      'strollers': Icons.directions_walk,
      'car-seats': Icons.car_rental,
      'feeding-essentials': Icons.local_dining,
      'nursing': Icons.family_restroom,
      'bedding': Icons.bed,
      'health': Icons.medical_services,
      'gifts': Icons.card_giftcard,
    };

    return iconMap[slug.toLowerCase()] ?? Icons.category;
  }
}

class _CategorySearchDelegate extends SearchDelegate {
  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return Consumer<CategoryViewModel>(
      builder: (context, categoryVM, child) {
        final results = categoryVM.categories
            .where((category) =>
        category.name.toLowerCase().contains(query.toLowerCase()) ||
            category.slug.toLowerCase().contains(query.toLowerCase()))
            .toList();

        return ListView.builder(
          itemCount: results.length,
          itemBuilder: (context, index) {
            final category = results[index];
            return ListTile(
              title: Text(category.name),
              subtitle: Text('${category.productsCount} products'),
              onTap: () {
                Navigator.pushNamed(
                  context,
                  '/product-list',
                  arguments: {
                    'category': category,
                    'categoryId': category.id,
                    'categoryName': category.name,
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return Consumer<CategoryViewModel>(
      builder: (context, categoryVM, child) {
        final suggestions = categoryVM.categories
            .where((category) =>
            category.name.toLowerCase().contains(query.toLowerCase()))
            .toList();

        return ListView.builder(
          itemCount: suggestions.length,
          itemBuilder: (context, index) {
            final category = suggestions[index];
            return ListTile(
              leading: const Icon(Icons.category),
              title: Text(category.name),
              onTap: () {
                query = category.name;
                showResults(context);
              },
            );
          },
        );
      },
    );
  }
}