import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:garage_billing/Models/garage_profile.dart';

import '../services/storage_service.dart';
import 'customer_screen.dart';
import 'history_screen.dart';
import 'customer_dashboard_screen.dart';
import 'income_management_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  GarageProfile? profile;
  int billCount = 0;
  double totalIncome = 0.0;

  @override
  void initState() {
    super.initState();
    loadProfile();
    loadStats();
  }

  Future<void> loadProfile() async {
    final data = await StorageService.getProfile();

    if (!mounted) return;

    setState(() {
      profile = data;
    });
  }

  Future<void> loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();

    final serviceIncome = await StorageService.getTotalServiceIncome();

    if (!mounted) return;

    setState(() {
      totalIncome = serviceIncome;
      billCount = prefs.getInt('bill_count') ?? 0;
    });

    debugPrint(
      'Dashboard refreshed: $billCount bills, '
      'Service Income: ₹$totalIncome',
    );
  }

  Future<void> openNewBill() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CustomerScreen()),
    );

    await loadStats();
  }

  Future<void> openCustomers() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CustomerDashboardScreen()),
    );

    await loadStats();
  }

  Future<void> openHistory() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HistoryScreen()),
    );

    await loadStats();
  }

  Future<void> openIncomeManagement() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const IncomeManagementScreen()),
    );

    await loadStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: profile == null
          ? const Center(child: CircularProgressIndicator())
          : Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF512DA8), Color(0xFF2962FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1200),
                          child: Padding(
                            padding: EdgeInsets.all(
                              constraints.maxWidth < 600 ? 16 : 28,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildHeader(),
                                const SizedBox(height: 28),

                                _buildStatistics(constraints.maxWidth),

                                const SizedBox(height: 30),

                                const Text(
                                  'Quick Actions',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 18),

                                _buildActionGrid(constraints.maxWidth),

                                const SizedBox(height: 24),

                                Center(
                                  child: Text(
                                    'AP MOTORS • Your vehicle, our responsibility',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.75,
                                      ),
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
    );
  }

  // GARAGE HEADER

  Widget _buildHeader() {
    return Row(
      children: [
        _buildGarageLogo(),

        const SizedBox(width: 14),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile!.garageName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                'Owner: ${profile!.ownerName}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        ),

        const SizedBox(width: 8),

        IconButton(
          tooltip: 'Refresh dashboard',
          onPressed: loadStats,
          icon: const Icon(Icons.refresh, color: Colors.white, size: 26),
        ),
      ],
    );
  }

  // WEB-COMPATIBLE GARAGE LOGO

  Widget _buildGarageLogo() {
    final logoPath = profile!.logoPath;

    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: ClipOval(
        child: logoPath.startsWith('assets/')
            ? Image.asset(
                logoPath,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) {
                  return const Icon(
                    Icons.build,
                    size: 32,
                    color: Colors.deepPurple,
                  );
                },
              )
            : const Icon(Icons.build, size: 32, color: Colors.deepPurple),
      ),
    );
  }

  // STATISTICS SECTION

  Widget _buildStatistics(double screenWidth) {
    final billCard = _statCard(
      'Total Bills',
      billCount.toString(),
      Colors.orange,
      Icons.receipt_long,
    );

    final incomeCard = _statCard(
      'Total Service Income',
      '₹${totalIncome.toStringAsFixed(0)}',
      Colors.teal,
      Icons.currency_rupee,
    );

    if (screenWidth < 600) {
      return Column(
        children: [billCard, const SizedBox(height: 14), incomeCard],
      );
    }

    return Row(
      children: [
        Expanded(child: billCard),
        const SizedBox(width: 16),
        Expanded(child: incomeCard),
      ],
    );
  }

  Widget _statCard(String title, String value, Color color, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 34),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 6),

                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // RESPONSIVE QUICK ACTIONS

  Widget _buildActionGrid(double screenWidth) {
    int columns;

    if (screenWidth < 600) {
      columns = 2;
    } else if (screenWidth < 950) {
      columns = 3;
    } else {
      columns = 4;
    }

    return GridView.count(
      crossAxisCount: columns,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: screenWidth < 600 ? 1.15 : 1.35,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        actionCard(Icons.receipt_long, 'New Bill', Colors.orange, openNewBill),

        actionCard(Icons.people, 'Customers', Colors.green, openCustomers),

        actionCard(Icons.history, 'History', Colors.blue, openHistory),

        actionCard(
          Icons.account_balance_wallet,
          'Income Management',
          Colors.purple,
          openIncomeManagement,
        ),
      ],
    );
  }

  // ACTION CARD

  Widget actionCard(
    IconData icon,
    String title,
    Color color,
    VoidCallback onTap,
  ) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      elevation: 4,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 42, color: color),

              const SizedBox(height: 12),

              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
