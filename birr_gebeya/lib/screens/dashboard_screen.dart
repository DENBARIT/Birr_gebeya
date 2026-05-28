import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/design_system.dart';
import '../models/app_state.dart';
import 'invest_detail_screen.dart';
import 'portfolio_screen.dart';
import 'notifications_screen.dart';
import 'edit_profile_screen.dart';
import 'admin_dashboard_screen.dart';

class AppNavigationShell extends StatefulWidget {
  const AppNavigationShell({super.key});

  @override
  State<AppNavigationShell> createState() => AppNavigationShellState();
}

class AppNavigationShellState extends State<AppNavigationShell> {
  int _selectedIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      const DashboardScreen(),
      const InvestMarketScreen(),
      const PortfolioScreen(),
      const NotificationsScreen(),
      const ProfileScreen(),
    ];
  }

  void onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: BirrTheme.outlineVariant.withAlpha((0.3 * 255).round()),
              width: 1.0,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: onItemTapped,
          type: BottomNavigationBarType.fixed,
          backgroundColor: BirrTheme.surface,
          selectedItemColor: BirrTheme.primary,
          unselectedItemColor: BirrTheme.onSurfaceVariant,
          selectedLabelStyle: BirrTheme.getLabelBold(
            context,
          ).copyWith(color: BirrTheme.primary, fontSize: 11),
          unselectedLabelStyle: BirrTheme.getLabelBold(
            context,
          ).copyWith(color: BirrTheme.onSurfaceVariant, fontSize: 11),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home, color: BirrTheme.primary),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet_outlined),
              activeIcon: Icon(
                Icons.account_balance_wallet,
                color: BirrTheme.primary,
              ),
              label: 'Invest',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.pie_chart_outline),
              activeIcon: Icon(Icons.pie_chart, color: BirrTheme.primary),
              label: 'Portfolio',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.notifications_outlined),
              activeIcon: Icon(Icons.notifications, color: BirrTheme.primary),
              label: 'Alerts',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person, color: BirrTheme.primary),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      backgroundColor: BirrTheme.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: BirrTheme.surface,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: BirrTheme.outlineVariant.withAlpha(
                    (0.5 * 255).round(),
                  ),
                ),
                image: const DecorationImage(
                  image: NetworkImage(
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuCrRmXq_qtBefFzGuF1HQ2qejzQTXURcb58rPpoF-a1RK_e79lwyykK7X4LMtCO41V5EOGwB8-QeXj-vI-wihwX6eHrHOlbolNzOLE_Po4EFnAodFahtvelQAtwmSjncFHP6lHOyznz0wqC6xoCUrb7BuO6_PXy4ZTDTTt-cW7QUJaVT5T9ifT1yT7DX-TAHYJvlh9ZqqJFZi6GMTTPVQo8blcqgBQ2pPAE-lItYzJ5wnYgDLQ1ALbn-xYyMExyZuz_RRGaiCNajQ',
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'ብር Gebeya',
              style: BirrTheme.getHeadlineLgMobile(
                context,
              ).copyWith(color: BirrTheme.primary, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0x33005440)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
              ),
              child: Text(
                'አማርኛ',
                style: BirrTheme.getLabelBold(
                  context,
                ).copyWith(color: BirrTheme.primary),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Greeting Section
                Text(
                  'Good morning,',
                  style: BirrTheme.getBodyMd(
                    context,
                  ).copyWith(color: BirrTheme.onSurfaceVariant),
                ),
                Text(
                  '${appState.userName} 👋',
                  style: BirrTheme.getHeadlineLg(
                    context,
                  ).copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),

                // Summary Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: BirrTheme.primary,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: BirrTheme.primary.withAlpha((0.2 * 255).round()),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -10,
                        top: -10,
                        child: Icon(
                          Icons.account_balance,
                          size: 70,
                          color: Colors.white.withAlpha((0.08 * 255).round()),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TOTAL INVESTED',
                            style: BirrTheme.getLabelBold(context).copyWith(
                              color: Colors.white.withAlpha(
                                (0.8 * 255).round(),
                              ),
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'ETB ${appState.totalInvested.toStringAsFixed(0)}',
                            style: BirrTheme.getDisplayCurrency(
                              context,
                            ).copyWith(color: Colors.white),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            height: 1,
                            color: Colors.white.withAlpha((0.15 * 255).round()),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Expected Return',
                                      style: BirrTheme.getLabelMd(context)
                                          .copyWith(
                                            color: Colors.white.withAlpha(
                                              (0.8 * 255).round(),
                                            ),
                                          ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'ETB ${appState.expectedReturn.toStringAsFixed(0)}',
                                      style: BirrTheme.getHeadlineMd(context)
                                          .copyWith(
                                            color: const Color(0xFF9AEDCF),
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Next Maturity',
                                      style: BirrTheme.getLabelMd(context)
                                          .copyWith(
                                            color: Colors.white.withAlpha(
                                              (0.8 * 255).round(),
                                            ),
                                          ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      appState.holdings.isEmpty
                                          ? 'None'
                                          : '${appState.nextMaturityDays} days',
                                      style: BirrTheme.getHeadlineMd(context)
                                          .copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Quick Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          // Programmatically switch to InvestMarketScreen index (1)
                          final shellState = context
                              .findAncestorStateOfType<
                                AppNavigationShellState
                              >();
                          if (shellState != null) {
                            shellState.onItemTapped(1);
                          }
                        },
                        icon: const Icon(Icons.add_circle_outline, size: 20),
                        label: const Text('New Investment'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: BirrTheme.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                          textStyle: BirrTheme.getLabelBold(context),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _showWithdrawDialog(context, appState),
                        icon: const Icon(
                          Icons.account_balance_wallet_outlined,
                          size: 20,
                        ),
                        label: const Text('Withdraw'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: BirrTheme.secondary,
                          side: const BorderSide(color: BirrTheme.secondary),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: BirrTheme.getLabelBold(context),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Active Treasury Bills Title
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Active Treasury Bills',
                      style: BirrTheme.getHeadlineMd(
                        context,
                      ).copyWith(fontWeight: FontWeight.bold),
                    ),
                    TextButton(
                      onPressed: () {
                        final shellState = context
                            .findAncestorStateOfType<AppNavigationShellState>();
                        if (shellState != null) {
                          shellState.onItemTapped(1);
                        }
                      },
                      child: Text(
                        'View All',
                        style: BirrTheme.getLabelBold(
                          context,
                        ).copyWith(color: BirrTheme.primary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Horizontal List of T-Bills
                SizedBox(
                  height: 195,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: appState.pools.length,
                    itemBuilder: (context, index) {
                      final pool = appState.pools[index];
                      return Container(
                        width: 290,
                        margin: const EdgeInsets.only(right: 16, bottom: 4),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: BirrTheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: BirrTheme.outlineVariant.withAlpha(
                              (0.4 * 255).round(),
                            ),
                          ),
                          boxShadow: BirrTheme.softShadow,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: pool.type == 'Fixed Term'
                                            ? const Color(
                                                0xFFFDD8B1,
                                              ).withAlpha((0.4 * 255).round())
                                            : BirrTheme.surfaceContainerLow,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        pool.type.toUpperCase(),
                                        style: BirrTheme.getLabelBold(context)
                                            .copyWith(
                                              fontSize: 9,
                                              color: pool.type == 'Fixed Term'
                                                  ? BirrTheme.secondary
                                                  : BirrTheme.onSurfaceVariant,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      pool.title,
                                      style: BirrTheme.getHeadlineMdMobile(
                                        context,
                                      ).copyWith(fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${pool.yieldRate}%',
                                      style: BirrTheme.getHeadlineMd(context)
                                          .copyWith(
                                            color: BirrTheme.primary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    Text(
                                      'p.a.',
                                      style: BirrTheme.getLabelMd(context),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const Spacer(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Pool Progress',
                                  style: BirrTheme.getLabelMd(context),
                                ),
                                Text(
                                  '${(pool.progress * 100).toStringAsFixed(0)}%',
                                  style: BirrTheme.getLabelBold(context),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: pool.progress,
                                backgroundColor: BirrTheme.primary.withAlpha(
                                  (0.1 * 255).round(),
                                ),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  BirrTheme.primary,
                                ),
                                minHeight: 6,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Min Investment',
                                      style: BirrTheme.getLabelMd(context),
                                    ),
                                    Text(
                                      'ETB ${pool.minInvestment.toStringAsFixed(0)}',
                                      style: BirrTheme.getLabelBold(context),
                                    ),
                                  ],
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            InvestDetailScreen(pool: pool),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: BirrTheme.primary,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: Text(
                                    'Invest',
                                    style: BirrTheme.getLabelBold(
                                      context,
                                    ).copyWith(color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),

                // Compliance info section
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(
                      0xFFFFDAD4,
                    ).withAlpha((0.6 * 255).round()),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: BirrTheme.secondary,
                        size: 28,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Secure and Guaranteed',
                              style: BirrTheme.getLabelBold(
                                context,
                              ).copyWith(color: BirrTheme.secondary),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'All treasury bills are backed by the National Bank of Ethiopia.',
                              style: BirrTheme.getLabelMd(
                                context,
                              ).copyWith(color: BirrTheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showWithdrawDialog(BuildContext context, AppState appState) {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: BirrTheme.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 20,
            left: 20,
            right: 20,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 48,
                    height: 5,
                    decoration: BoxDecoration(
                      color: BirrTheme.outlineVariant,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Withdraw to Telebirr',
                  style: BirrTheme.getHeadlineLgMobile(
                    context,
                  ).copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  'Enter the amount you wish to withdraw to your linked Telebirr wallet (${appState.telebirrNumber ?? "Not Connected"}).',
                  style: BirrTheme.getBodyMd(
                    context,
                  ).copyWith(color: BirrTheme.onSurfaceVariant),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter withdrawal amount';
                    }
                    final amt = double.tryParse(value);
                    if (amt == null || amt <= 0) {
                      return 'Please enter a valid amount';
                    }
                    if (amt > appState.totalInvested) {
                      return 'Insufficient balance';
                    }
                    return null;
                  },
                  decoration: const InputDecoration(
                    prefixText: 'ETB ',
                    hintText: '0.00',
                  ),
                  style: BirrTheme.getDisplayCurrency(context),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: BirrTheme.onSurfaceVariant,
                          side: const BorderSide(
                            color: BirrTheme.outlineVariant,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (formKey.currentState!.validate()) {
                            final amt = double.parse(controller.text);
                            final success = appState.withdraw(amt);
                            Navigator.pop(context);
                            if (success) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Successfully withdrew ETB ${amt.toStringAsFixed(0)} to Telebirr!',
                                  ),
                                  backgroundColor: BirrTheme.primaryContainer,
                                ),
                              );
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: BirrTheme.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: const Text('Confirm'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }
}

class InvestMarketScreen extends StatelessWidget {
  const InvestMarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      backgroundColor: BirrTheme.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: BirrTheme.surface,
        elevation: 0,
        title: Text(
          'Investment Markets',
          style: BirrTheme.getHeadlineLg(
            context,
          ).copyWith(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Available Treasury Bills',
                style: BirrTheme.getHeadlineMdMobile(
                  context,
                ).copyWith(color: BirrTheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: appState.pools.length,
                  itemBuilder: (context, index) {
                    final pool = appState.pools[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: BirrTheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: BirrTheme.outlineVariant.withAlpha(
                            (0.4 * 255).round(),
                          ),
                        ),
                        boxShadow: BirrTheme.softShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: pool.type == 'Fixed Term'
                                      ? const Color(
                                          0xFFFDD8B1,
                                        ).withAlpha((0.4 * 255).round())
                                      : BirrTheme.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  pool.type.toUpperCase(),
                                  style: BirrTheme.getLabelBold(context)
                                      .copyWith(
                                        fontSize: 9,
                                        color: pool.type == 'Fixed Term'
                                            ? BirrTheme.secondary
                                            : BirrTheme.onSurfaceVariant,
                                      ),
                                ),
                              ),
                              Text(
                                '${pool.yieldRate}% Yield p.a.',
                                style: BirrTheme.getLabelBold(
                                  context,
                                ).copyWith(color: BirrTheme.primary),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            pool.title,
                            style: BirrTheme.getHeadlineMd(
                              context,
                            ).copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Backed by the Federal Government of Ethiopia. Term: ${pool.termInDays} Days.',
                            style: BirrTheme.getBodyMd(
                              context,
                            ).copyWith(color: BirrTheme.onSurfaceVariant),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Min Investment',
                                    style: BirrTheme.getLabelMd(context),
                                  ),
                                  Text(
                                    'ETB ${pool.minInvestment.toStringAsFixed(0)}',
                                    style: BirrTheme.getLabelBold(context),
                                  ),
                                ],
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          InvestDetailScreen(pool: pool),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: BirrTheme.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 10,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  elevation: 0,
                                ),
                                child: Text(
                                  'Details & Buy',
                                  style: BirrTheme.getLabelBold(
                                    context,
                                  ).copyWith(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      backgroundColor: BirrTheme.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: BirrTheme.surface,
        elevation: 0,
        title: Text(
          'Profile Settings',
          style: BirrTheme.getHeadlineLg(
            context,
          ).copyWith(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              const SizedBox(height: 16),
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: BirrTheme.primary, width: 2),
                        image: const DecorationImage(
                          image: NetworkImage(
                            'https://lh3.googleusercontent.com/aida-public/AB6AXuCrRmXq_qtBefFzGuF1HQ2qejzQTXURcb58rPpoF-a1RK_e79lwyykK7X4LMtCO41V5EOGwB8-QeXj-vI-wihwX6eHrHOlbolNzOLE_Po4EFnAodFahtvelQAtwmSjncFHP6lHOyznz0wqC6xoCUrb7BuO6_PXy4ZTDTTt-cW7QUJaVT5T9ifT1yT7DX-TAHYJvlh9ZqqJFZi6GMTTPVQo8blcqgBQ2pPAE-lItYzJ5wnYgDLQ1ALbn-xYyMExyZuz_RRGaiCNajQ',
                          ),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      appState.userName,
                      style: BirrTheme.getHeadlineLg(
                        context,
                      ).copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Individual Investor',
                      style: BirrTheme.getLabelMd(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              const SizedBox(height: 32),

              // Action Buttons Row
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const EditProfileScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Edit Profile'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: BirrTheme.primary,
                        side: const BorderSide(color: BirrTheme.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminDashboardScreen(),
                        ),
                      ),
                      icon: const Icon(
                        Icons.admin_panel_settings_outlined,
                        size: 16,
                      ),
                      label: const Text('Admin Panel'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: BirrTheme.primaryContainer,
                        side: const BorderSide(
                          color: BirrTheme.primaryContainer,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Profile Details
              Container(
                decoration: BoxDecoration(
                  color: BirrTheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: BirrTheme.outlineVariant.withAlpha(
                      (0.4 * 255).round(),
                    ),
                  ),
                ),
                child: Column(
                  children: [
                    _buildProfileItem(
                      context,
                      icon: Icons.phone_android,
                      title: 'Connected Telebirr',
                      value: appState.telebirrNumber ?? 'Not Linked',
                    ),
                    const Divider(height: 1, indent: 56),
                    _buildProfileItem(
                      context,
                      icon: Icons.verified_user_outlined,
                      title: 'Verification Status',
                      value: 'KYC Verified (Tier 2)',
                      valueColor: BirrTheme.primary,
                    ),
                    const Divider(height: 1, indent: 56),
                    _buildProfileItem(
                      context,
                      icon: Icons.account_balance_outlined,
                      title: 'TIN Number',
                      value: '1023485790',
                    ),
                  ],
                ),
              ),
              const Spacer(),

              // Logout/Reset Option
              SizedBox(
                width: double.infinity,
                height: 54,
                child: OutlinedButton(
                  onPressed: () {
                    // Navigate back to Splash Screen
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/',
                      (route) => false,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: BirrTheme.error,
                    side: const BorderSide(color: BirrTheme.error),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Logout / Reset App',
                    style: BirrTheme.getLabelBold(
                      context,
                    ).copyWith(color: BirrTheme.error),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      child: Row(
        children: [
          Icon(icon, color: BirrTheme.primaryContainer, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: BirrTheme.getLabelMd(context)),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: BirrTheme.getBodyMd(context).copyWith(
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? BirrTheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
