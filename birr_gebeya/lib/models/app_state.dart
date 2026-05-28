import 'package:flutter/material.dart';
import 'investment_pool.dart';

class AppState extends ChangeNotifier {
  String userName = "Abebe";
  String? telebirrNumber; // E.g., "+251 912 345 678"
  String? email;
  String? tinNumber;

  // Available T-Bill pools in the market
  List<TBillPool> pools = [
    TBillPool(
      id: "28_day_tbill",
      title: "28-Day T-Bill",
      yieldRate: 8.5,
      progress: 0.73,
      minInvestment: 500.0,
      type: "Fixed Term",
      termInDays: 28,
    ),
    TBillPool(
      id: "91_day_tbill",
      title: "91-Day T-Bill",
      yieldRate: 9.2,
      progress: 0.45,
      minInvestment: 1000.0,
      type: "Daily Liquidity",
      termInDays: 91,
    ),
    TBillPool(
      id: "182_day_tbill",
      title: "182-Day T-Bill",
      yieldRate: 10.5,
      progress: 0.28,
      minInvestment: 5000.0,
      type: "Fixed Term",
      termInDays: 182,
    ),
  ];

  // User's active holdings
  List<Holding> holdings = [
    Holding(
      id: "holding_initial_1",
      poolId: "28_day_tbill",
      title: "28-Day T-Bill",
      investedAmount: 5000.0,
      expectedReturn: 5312.0,
      yieldRate: 8.5,
      purchaseDate: DateTime.now().subtract(
        const Duration(days: 0),
      ), // Purchased today
      termInDays: 28,
    ),
  ];

  // User's notification feed
  List<AppNotification> notifications = [
    AppNotification(
      id: "notif_1",
      title: "Welcome to ብር Gebeya",
      description:
          "Start investing in secure, high-yield Ethiopian Treasury Bills backed by the National Bank.",
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    AppNotification(
      id: "notif_2",
      title: "Telebirr Account Connected",
      description:
          "Your Telebirr wallet has been linked successfully. You can now deposit and withdraw funds.",
      timestamp: DateTime.now().subtract(const Duration(minutes: 45)),
    ),
  ];

  // Getters
  double get totalInvested {
    double total = 0.0;
    for (var holding in holdings) {
      total += holding.investedAmount;
    }
    return total;
  }

  double get expectedReturn {
    double total = 0.0;
    for (var holding in holdings) {
      total += holding.expectedReturn;
    }
    return total;
  }

  int get nextMaturityDays {
    if (holdings.isEmpty) return 0;
    int minDays = 9999;
    for (var holding in holdings) {
      final days = holding.daysRemaining;
      if (days < minDays) {
        minDays = days;
      }
    }
    return minDays == 9999 ? 0 : minDays;
  }

  // Actions
  void connectTelebirr(String number) {
    telebirrNumber = number;
    notifications.insert(
      0,
      AppNotification(
        id: "notif_tb_${DateTime.now().millisecondsSinceEpoch}",
        title: "Telebirr Linked Successfully",
        description:
            "Your Telebirr number $telebirrNumber is now connected for fast transactions.",
        timestamp: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void updateProfile({
    String? userName,
    String? email,
    String? telebirrNumber,
  }) {
    if (userName != null) {
      this.userName = userName;
    }
    if (email != null) {
      this.email = email;
    }
    if (telebirrNumber != null) {
      this.telebirrNumber = telebirrNumber;
    }
    notifyListeners();
  }

  bool addInvestment(TBillPool pool, double amount) {
    if (amount < pool.minInvestment) return false;

    // Calculate expected return based on yield rate
    // Expected = Amount * (1 + (YieldRate / 100) * (Term / 365))
    final expected =
        amount + (amount * (pool.yieldRate / 100) * (pool.termInDays / 365));

    final newHolding = Holding(
      id: "holding_${DateTime.now().millisecondsSinceEpoch}",
      poolId: pool.id,
      title: pool.title,
      investedAmount: amount,
      expectedReturn: double.parse(expected.toStringAsFixed(2)),
      yieldRate: pool.yieldRate,
      purchaseDate: DateTime.now(),
      termInDays: pool.termInDays,
    );

    holdings.add(newHolding);

    notifications.insert(
      0,
      AppNotification(
        id: "notif_inv_${DateTime.now().millisecondsSinceEpoch}",
        title: "Investment Confirmed",
        description:
            "Successfully invested ETB ${amount.toStringAsFixed(0)} in ${pool.title}.",
        timestamp: DateTime.now(),
      ),
    );

    notifyListeners();
    return true;
  }

  bool withdraw(double amount) {
    // Basic withdrawal logic from portfolio (for simulation)
    if (amount <= 0 || holdings.isEmpty) return false;

    // Simulating withdrawal by reducing from holdings or clearing holdings
    double totalHold = totalInvested;
    if (amount > totalHold) return false;

    double remainingToWithdraw = amount;
    List<Holding> toRemove = [];

    // Mutate holdings list
    for (int i = 0; i < holdings.length; i++) {
      final h = holdings[i];
      if (h.investedAmount <= remainingToWithdraw) {
        remainingToWithdraw -= h.investedAmount;
        toRemove.add(h);
      } else {
        // Partially withdraw from this holding (creates a new holding with reduced amount)
        final updatedHolding = Holding(
          id: h.id,
          poolId: h.poolId,
          title: h.title,
          investedAmount: h.investedAmount - remainingToWithdraw,
          expectedReturn:
              h.expectedReturn -
              (remainingToWithdraw *
                  (1 + (h.yieldRate / 100) * (h.termInDays / 365))),
          yieldRate: h.yieldRate,
          purchaseDate: h.purchaseDate,
          termInDays: h.termInDays,
        );
        holdings[i] = updatedHolding;
        remainingToWithdraw = 0;
        break;
      }
    }

    for (var h in toRemove) {
      holdings.remove(h);
    }

    notifications.insert(
      0,
      AppNotification(
        id: "notif_wd_${DateTime.now().millisecondsSinceEpoch}",
        title: "Withdrawal Successful",
        description:
            "Withdrew ETB ${amount.toStringAsFixed(0)} to your Telebirr wallet.",
        timestamp: DateTime.now(),
      ),
    );

    notifyListeners();
    return true;
  }

  void markNotificationAsRead(String id) {
    final idx = notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      notifications[idx].isRead = true;
      notifyListeners();
    }
  }

  void clearAllNotifications() {
    notifications.clear();
    notifyListeners();
  }
}
