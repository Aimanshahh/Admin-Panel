import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:intl/intl.dart';

class DashboardSummary extends StatefulWidget {
  const DashboardSummary({Key? key}) : super(key: key);

  @override
  State<DashboardSummary> createState() => _DashboardSummaryState();
}

class _DashboardSummaryState extends State<DashboardSummary> {
  // Count variables
  int categoryCount = 0;
  int productCount = 0;
  int userCount = 0;
  int orderCount = 0;
  bool isLoading = true;
  List<ActivityLog> activityLogs = [];
  
  // Theme colors
  static const Color _primaryColor = Colors.teal;
  final Color accentColor = Colors.tealAccent[400]!;
  static const Color _backgroundColor = Color(0xFFE0F7FA);

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    try {
      await _fetchCounts();
      await _loadActivityData();
    } catch (e) {
      _showErrorSnackbar('Initialization failed: ${e.toString()}');
    }
  }

  Future<void> _fetchCounts() async {
    try {
      if (!mounted) return;
      setState(() => isLoading = true);
      
      // Using batch processing for better performance
      final counts = await Future.wait([
        _getCollectionCount('categories'),
        _getCollectionCount('products'),
        _getCollectionCount('users'),
        _getCollectionCount('orders'),
      ]);

      if (!mounted) return;
      setState(() {
        categoryCount = counts[0];
        productCount = counts[1];
        userCount = counts[2];
        orderCount = counts[3];
        isLoading = false;
      });
    } catch (e) {
      _showErrorSnackbar('Failed to load counts: ${e.toString()}');
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<int> _getCollectionCount(String collectionName) async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection(collectionName)
          .get(const GetOptions(source: Source.server));
      return querySnapshot.size;
    } catch (e) {
      debugPrint('Error counting $collectionName: $e');
      return 0;
    }
  }

  Future<void> _loadActivityData() async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('activityLogs')
          .orderBy('timestamp', descending: true)
          .limit(5)
          .get();

      final logs = querySnapshot.docs.map((doc) {
        return ActivityLog(
          action: doc['action'] ?? 'No action',
          details: doc['details'] ?? 'No details',
          timestamp: doc['timestamp']?.toDate() ?? DateTime.now(),
          user: doc['user'] ?? 'System',
        );
      }).toList();

      if (mounted) {
        setState(() {
          activityLogs = logs;
        });
      }
    } catch (e) {
      debugPrint('Error loading activity logs: $e');
    }
  }

  void _showErrorSnackbar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red[800],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  Widget _buildSummaryCard(String title, int count, IconData icon) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.teal[50]!,
              Colors.teal[100]!,
            ],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _primaryColor.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: _primaryColor),
                  ),
                  Text(
                    count.toString(),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: _primaryColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: const Text("Dashboard Overview"),
        centerTitle: true,
        elevation: 4,
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(16),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _initializeData,
          ),
        ],
      ),
      body: isLoading
          ? Center(
              child: CircularProgressIndicator(color: _primaryColor),
            )
          : RefreshIndicator(
              color: _primaryColor,
              onRefresh: _initializeData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.9,
                      children: [
                        _buildSummaryCard("Categories", categoryCount, Icons.category),
                        _buildSummaryCard("Products", productCount, Icons.shopping_bag),
                        _buildSummaryCard("Users", userCount, Icons.people),
                        _buildSummaryCard("Orders", orderCount, Icons.receipt),
                      ],
                    ),
                    const SizedBox(height: 24),
                    if (orderCount > 0) _buildOrderChart(),
                    const SizedBox(height: 24),
                    _buildActivitySection(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildOrderChart() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.teal[50]!,
              Colors.teal[100]!,
            ],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Weekly Orders",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _primaryColor,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 250,
              child: SfCartesianChart(
                primaryXAxis: CategoryAxis(),
                primaryYAxis: NumericAxis(
                  minimum: 0,
                  maximum: orderCount.toDouble() * 1.2,
                  interval: (orderCount / 5).toDouble(),
                ),
                tooltipBehavior: TooltipBehavior(enable: true),
                series: <CartesianSeries>[
                  ColumnSeries<WeeklyOrderData, String>(
                    dataSource: _generateWeeklyOrderData(),
                    xValueMapper: (WeeklyOrderData data, _) => data.day,
                    yValueMapper: (WeeklyOrderData data, _) => data.orders,
                    color: _primaryColor,
                    borderRadius: BorderRadius.circular(4),
                    animationDuration: 1000,
                    name: 'Orders',
                    dataLabelSettings: const DataLabelSettings(
                      isVisible: true,
                      labelAlignment: ChartDataLabelAlignment.top,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<WeeklyOrderData> _generateWeeklyOrderData() {
    // Generate realistic weekly data with some variation
    final now = DateTime.now();
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    
    return List.generate(7, (index) {
      startOfWeek.add(Duration(days: index));
      final dayName = days[index];
      
      // Simulate order count with some randomness
      final baseOrders = orderCount ~/ 7;
      final randomFactor = 0.5 + (index % 3) * 0.25;
      final dailyOrders = (baseOrders * randomFactor).round();
      
      return WeeklyOrderData(dayName, dailyOrders);
    });
  }

  Widget _buildActivitySection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.teal[50]!,
              Colors.teal[100]!,
            ],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Recent Activity",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _primaryColor,
                  ),
                ),
                if (activityLogs.isNotEmpty)
                  TextButton(
                    onPressed: _loadActivityData,
                    child: const Text("View All"),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            activityLogs.isNotEmpty
                ? Column(
                    children: activityLogs
                        .map((log) => _buildActivityItem(log))
                        .toList(),
                  )
                : _buildNoActivityPlaceholder(),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(ActivityLog log) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: _primaryColor.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          _getActivityIcon(log.action),
          color: _primaryColor,
          size: 20,
        ),
      ),
      title: Text(
        log.action,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
      ),
      subtitle: Text(
        log.details,
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey[600],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        DateFormat('MMM dd, hh:mm a').format(log.timestamp),
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey[600],
        ),
      ),
    );
  }

  IconData _getActivityIcon(String action) {
    if (action.toLowerCase().contains('add')) return Icons.add_circle;
    if (action.toLowerCase().contains('update')) return Icons.edit;
    if (action.toLowerCase().contains('delete')) return Icons.delete;
    if (action.toLowerCase().contains('login')) return Icons.login;
    return Icons.info;
  }

  Widget _buildNoActivityPlaceholder() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Icon(
            Icons.hourglass_empty,
            size: 48,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 8),
          Text(
            "No recent activity",
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class WeeklyOrderData {
  final String day;
  final int orders;

  WeeklyOrderData(this.day, this.orders);
}

class ActivityLog {
  final String action;
  final String details;
  final DateTime timestamp;
  final String user;

  ActivityLog({
    required this.action,
    required this.details,
    required this.timestamp,
    required this.user,
  });
}