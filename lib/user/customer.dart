import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ComputerStoreApp());
}

class ComputerStoreApp extends StatelessWidget {
  const ComputerStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PakistanComputer Store',
      theme: ThemeData.dark().copyWith(
        primaryColor: Colors.deepPurple,
        hintColor: Colors.tealAccent,
        scaffoldBackgroundColor: Colors.grey[900],
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.grey[900],
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        // cardTheme: CardTheme(
        //   color: Colors.grey,
        //   elevation: 2,
        //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        // ),
      ),
      home: const CustomerHomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class CustomerHomePage extends StatefulWidget {
  const CustomerHomePage({super.key});

  @override
  State<CustomerHomePage> createState() => _CustomerHomePageState();
}

class _CustomerHomePageState extends State<CustomerHomePage> {
  int _currentIndex = 0;
  List<Product> products = [];
  bool isLoading = true;
  String? userName;
  String? userEmail;
  double minPrice = 0;
  double maxPrice = 500000;
  String selectedCategory = 'All';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _fetchUserData();
    _fetchProducts();
  }

  Future<void> _fetchUserData() async {
    final user = _auth.currentUser;
    if (user != null) {
      setState(() {
        userEmail = user.email;
        userName = user.displayName ?? 'User';
      });
    }
  }

  Future<void> _fetchProducts() async {
    try {
      final snapshot = await _firestore.collection('products').get();
      
      final List<Product> loadedProducts = [];
      for (var doc in snapshot.docs) {
        loadedProducts.add(Product.fromFirestore(doc));
      }

      setState(() {
        products = loadedProducts;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching products: $e')),
      );
    }
  }

  List<Product> get filteredProducts {
    return products.where((product) {
      final priceMatch = product.price >= minPrice && product.price <= maxPrice;
      final categoryMatch = selectedCategory == 'All' || product.category == selectedCategory;
      return priceMatch && categoryMatch;
    }).toList();
  }

  List<String> get categories {
    final allCategories = products.map((p) => p.category).toSet().toList();
    return ['All', ...allCategories];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: const Text('PakistanComputer Store'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearchDialog(),
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () => _navigateToCart(),
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterDialog(),
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: isLoading ? _buildLoadingIndicator() : _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        backgroundColor: Colors.grey[900],
        selectedItemColor: Colors.tealAccent,
        unselectedItemColor: Colors.grey[400],
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.category), label: 'Categories'),
          BottomNavigationBarItem(icon: Icon(Icons.compare), label: 'Compare'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Account'),
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(Colors.tealAccent),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: Colors.grey[900],
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(userName ?? 'Guest', style: const TextStyle(fontWeight: FontWeight.bold)),
            accountEmail: Text(userEmail ?? 'guest@example.com'),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.deepPurple,
              child: const Icon(Icons.person, color: Colors.white),
            ),
            decoration: BoxDecoration(
              color: Colors.deepPurple[800],
            ),
          ),
          _buildDrawerItem(Icons.home, 'Home', () {
            Navigator.pop(context);
            setState(() => _currentIndex = 0);
          }),
          _buildDrawerItem(Icons.category, 'All Categories', _navigateToCategories),
          _buildDrawerItem(Icons.shopping_cart, 'My Cart', _navigateToCart),
          _buildDrawerItem(Icons.filter_list, 'Price Filter', _showFilterDialog),
          _buildDrawerItem(Icons.compare, 'Compare Products', _navigateToCompare),
          _buildDrawerItem(Icons.favorite, 'My Wishlist', _navigateToWishlist),
          _buildDrawerItem(Icons.history, 'Order History', _navigateToOrderHistory),
          const Divider(color: Colors.grey),
          _buildDrawerItem(Icons.settings, 'Settings', _navigateToSettings),
          _buildDrawerItem(Icons.logout, 'Sign Out', _signOut),
        ],
      ),
    );
  }

  ListTile _buildDrawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.tealAccent),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      onTap: onTap,
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0: return _buildHomePage();
      case 1: return _buildCategoriesPage();
      case 2: return _buildComparePage();
      case 3: return _buildAccountPage();
      default: return _buildHomePage();
    }
  }

  Widget _buildHomePage() {
    return RefreshIndicator(
      onRefresh: _fetchProducts,
      backgroundColor: Colors.deepPurple,
      color: Colors.white,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildPromoBanner()),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Featured Products',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Chip(
                    label: Text('${filteredProducts.length} items'),
                    backgroundColor: Colors.deepPurple,
                  ),
                ],
              ),
            ),
          ),
          filteredProducts.isEmpty
              ? SliverFillRemaining(
                  child: Center(
                    child: Text(
                      'No products found',
                      style: TextStyle(color: Colors.grey[400]),
                    ),
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.7,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _buildProductCard(filteredProducts[index]),
                      childCount: filteredProducts.length,
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildPromoBanner() {
    return Container(
      height: 200,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [Colors.deepPurple[800]!, Colors.purple[900]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.deepPurple.withOpacity(0.5),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -50,
            bottom: -50,
            child: Icon(
              Icons.computer,
              size: 200,
              color: Colors.white.withOpacity(0.1),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'SUMMER SALE',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.tealAccent,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'UP TO 40% OFF\nON ALL LAPTOPS',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.tealAccent,
                    foregroundColor: Colors.black,
                  ),
                  child: const Text('SHOP NOW'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _navigateToProductDetails(product),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Image
              Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  image: DecorationImage(
                    image: NetworkImage(product.image),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              
              // Product Name
              Text(
                product.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 14,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              
              // Category
              Text(
                product.category,
                style: TextStyle(
                  color: Colors.tealAccent,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
              
              // Price
              Text(
                'Rs. ${product.price.toStringAsFixed(0)}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.tealAccent,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              
              // Add to Cart Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _addToCart(product),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                  child: const Text('Add to Cart'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoriesPage() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.2,
        ),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          return Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                setState(() {
                  selectedCategory = category;
                  _currentIndex = 0;
                });
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _getCategoryIcon(category),
                    size: 40,
                    color: Colors.tealAccent,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    category,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${products.where((p) => p.category == category).length} items',
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Laptops': return Icons.laptop;
      case 'Chargers': return Icons.battery_charging_full;
      case 'USBs': return Icons.usb;
      case 'Accessories': return Icons.headset;
      case 'Components': return Icons.memory;
      default: return Icons.category;
    }
  }

  Widget _buildComparePage() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.compare, size: 64, color: Colors.tealAccent),
          const SizedBox(height: 16),
          const Text(
            'Compare Products',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Select up to 2 products to compare features and prices',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[400]),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _navigateToCompare,
            child: const Text('Start Comparing'),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountPage() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.deepPurple,
            child: const Icon(Icons.person, size: 50, color: Colors.white),
          ),
          const SizedBox(height: 16),
          Text(userName ?? 'Guest', 
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          Text(userEmail ?? '', style: TextStyle(color: Colors.grey[400])),
          const SizedBox(height: 32),
          _buildAccountOption(Icons.shopping_cart, 'My Cart', _navigateToCart),
          _buildAccountOption(Icons.favorite, 'Wishlist', _navigateToWishlist),
          _buildAccountOption(Icons.history, 'Order History', _navigateToOrderHistory),
          _buildAccountOption(Icons.settings, 'Settings', _navigateToSettings),
          const Spacer(),
          ElevatedButton(
            onPressed: _signOut,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountOption(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.tealAccent),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
      onTap: onTap,
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.grey[800],
          title: const Text('Filter Products', style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Price Range Filter
              Text('Price Range: Rs. ${minPrice.toInt()} - Rs. ${maxPrice.toInt()}',
                  style: const TextStyle(color: Colors.white)),
              RangeSlider(
                values: RangeValues(minPrice, maxPrice),
                min: 0,
                max: 500000,
                divisions: 50,
                labels: RangeLabels(
                  'Rs. ${minPrice.toInt()}',
                  'Rs. ${maxPrice.toInt()}',
                ),
                onChanged: (values) {
                  setState(() {
                    minPrice = values.start;
                    maxPrice = values.end;
                  });
                },
              ),
              
              // Category Filter
              const Text('Category', style: TextStyle(color: Colors.white)),
              DropdownButton<String>(
                value: selectedCategory,
                dropdownColor: Colors.grey[800],
                onChanged: (value) {
                  setState(() {
                    selectedCategory = value!;
                  });
                },
                items: categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category, style: const TextStyle(color: Colors.white)),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  minPrice = 0;
                  maxPrice = 500000;
                  selectedCategory = 'All';
                });
                Navigator.pop(context);
              },
              child: const Text('Reset', style: TextStyle(color: Colors.tealAccent)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Apply'),
            ),
          ],
        );
      },
    );
  }

  void _showSearchDialog() {
    showSearch(
      context: context,
      delegate: ProductSearchDelegate(products),
    );
  }

  // Navigation methods
  void _navigateToProductDetails(Product product) {
    // TODO: Implement product details navigation
  }
  
  void _navigateToCart() {
    // TODO: Implement cart navigation
  }
  
  void _navigateToCategories() {
    // TODO: Implement categories navigation
  }
  
  void _navigateToCompare() {
    // TODO: Implement compare navigation
  }
  
  void _navigateToWishlist() {
    // TODO: Implement wishlist navigation
  }
  
  void _navigateToOrderHistory() {
    // TODO: Implement order history navigation
  }
  
  void _navigateToSettings() {
    // TODO: Implement settings navigation
  }
  
  void _addToCart(Product product) {
    // TODO: Implement add to cart functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${product.name} added to cart')),
    );
  }

  Future<void> _signOut() async {
    try {
      await _auth.signOut();
      // TODO: Navigate to login screen after sign out
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error signing out: $e')),
      );
    }
  }
}

class Product {
  final String id;
  final String name;
  final double price;
  final String image;
  final String category;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    required this.category,
  });

  factory Product.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Product(
      id: doc.id,
      name: data['name'] ?? 'No Name',
      price: (data['price'] ?? 0).toDouble(),
      image: data['image'] ?? '',
      category: data['category'] ?? 'Uncategorized',
    );
  }
}

class ProductSearchDelegate extends SearchDelegate {
  final List<Product> products;

  ProductSearchDelegate(this.products);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () => query = '',
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchResults();
  }

  Widget _buildSearchResults() {
    final results = products.where((product) =>
        product.name.toLowerCase().contains(query.toLowerCase())).toList();

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final product = results[index];
        return ListTile(
          leading: Image.network(product.image, width: 50, height: 50, fit: BoxFit.cover),
          title: Text(product.name, style: const TextStyle(color: Colors.white)),
          subtitle: Text('Rs. ${product.price.toStringAsFixed(0)}', 
                        style: TextStyle(color: Colors.grey[400])),
          onTap: () {
            close(context, product);
          },
        );
      },
    );
  }
}