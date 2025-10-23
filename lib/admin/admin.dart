import 'package:flutter/material.dart';
import 'package:miniproject2308f2/admin/categoryAdd.dart';
import 'package:miniproject2308f2/admin/categoryList.dart';
import 'package:miniproject2308f2/admin/productadd.dart';
import 'package:miniproject2308f2/admin/productlist.dart';
import 'package:miniproject2308f2/admin/DashboardSummary.dart';
import 'package:miniproject2308f2/login.dart';

class Admin extends StatelessWidget {
  const Admin({Key? key}) : super(key: key);

  Future<void> _showLogoutConfirmation(BuildContext context) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Logout"),
        content: const Text("Are you sure you want to logout?"),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const Login()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text("Logout"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Panel"),
        centerTitle: true,
        backgroundColor: Colors.teal,
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(16),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE0F7FA),
              Color(0xFFB2EBF2),
              Color(0xFF80DEEA),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.admin_panel_settings,
                size: 80,
                color: Colors.teal,
              ),
              const SizedBox(height: 20),
              Text(
                "Welcome to Admin Dashboard",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal[800],
                ),
              ),
              const SizedBox(height: 10),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  "Manage categories, products, orders and feedback from this panel",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      drawer: Drawer(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFE0F7FA),
                Color(0xFFB2EBF2),
              ],
            ),
          ),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(
                  color: Colors.teal[700],
                  borderRadius: const BorderRadius.only(
                    bottomRight: Radius.circular(20),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CircleAvatar(
                      backgroundColor: Colors.white,
                      radius: 28,
                      child: Icon(Icons.person, size: 30, color: Colors.teal),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Admin Account",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "aiman@example.com",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

              // Category Management
              _buildSectionHeader("Category Management"),
              _buildDrawerItem(
                icon: Icons.add,
                title: "Add Category",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CatAdd()),
                ),
              ),
              _buildDrawerItem(
                icon: Icons.list,
                title: "Category List",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CategoryList()),
                ),
              ),

              // Product Management
              _buildSectionHeader("Product Management"),
              _buildDrawerItem(
                icon: Icons.add_box,
                title: "Add Product",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ProductAdd()),
                ),
              ),
              _buildDrawerItem(
                icon: Icons.add_box,
                title: "Product List",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ProductList()),
                ),
              ),

              // Order Management
              _buildSectionHeader("Order Management"),
              _buildDrawerItem(
                icon: Icons.list_alt,
                title: "Order List",
                onTap: () {},
              ),

                  // DashBoard Summary
              _buildSectionHeader("Dashboard Summary"),
              _buildDrawerItem(
                icon: Icons.add,
                title: "Summary",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const DashboardSummary()),
                ),
              ),

              // Feedback Management
              _buildSectionHeader("Feedback Management"),
              _buildDrawerItem(
                icon: Icons.feedback,
                title: "Feedback List",
                onTap: () {},
              ),

              const Spacer(),
              const Divider(),
              _buildDrawerItem(
                icon: Icons.logout,
                title: "Logout",
                color: Colors.red,
                onTap: () => _showLogoutConfirmation(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, top: 16, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.teal[800],
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ListTile(
      leading: Icon(icon, color: color ?? Colors.teal[700]),
      title: Text(
        title,
        style: TextStyle(
          color: color ?? Colors.black87,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}