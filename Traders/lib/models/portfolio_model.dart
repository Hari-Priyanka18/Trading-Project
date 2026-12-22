import 'package:flutter/material.dart';
import 'stock_model.dart';

class PortfolioHoldingItem {
  final String symbol;
  final String name;
  final int qty;
  final double avgPrice;
  final double ltp;
  final double currentValue;
  final double pnl;
  final double pnlPercent;
  final double allocationPercent;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;

  const PortfolioHoldingItem({
    required this.symbol,
    required this.name,
    required this.qty,
    required this.avgPrice,
    required this.ltp,
    required this.currentValue,
    required this.pnl,
    required this.pnlPercent,
    required this.allocationPercent,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
  });

  bool get isProfitable => pnl >= 0;

  // Compatibility getters for widgets
  int get shares => qty;
  double get averageBuyPrice => avgPrice;
  double get totalPnL => pnl;
  double get totalPnLPercent => pnlPercent;
  Stock get stock => Stock.fromDto({
        'symbol': symbol,
        'shortCode': symbol,
        'name': name,
        'price': ltp,
        'change': pnl,
        'changePercent': pnlPercent,
        'isGainer': isProfitable,
      });
}

typedef PortfolioHolding = PortfolioHoldingItem;

class PortfolioOrderItem {
  final String symbol;
  final String name;
  final String orderAction; // 'Buy' or 'Sell'
  final String orderType; // 'Market' or 'Limit'
  final int qty;
  final String priceDisplay;
  final String status; // 'Pending', 'Open', 'Executed', 'Cancelled'
  final String timestamp;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;

  const PortfolioOrderItem({
    required this.symbol,
    required this.name,
    required this.orderAction,
    required this.orderType,
    required this.qty,
    required this.priceDisplay,
    required this.status,
    required this.timestamp,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
  });
}

class PortfolioPositionItem {
  final String symbol;
  final String name;
  final int qty;
  final double avgPrice;
  final double ltp;
  final double pnl;
  final double pnlPercent;
  final String positionType; // 'Delivery' or 'Intraday'
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;

  const PortfolioPositionItem({
    required this.symbol,
    required this.name,
    required this.qty,
    required this.avgPrice,
    required this.ltp,
    required this.pnl,
    required this.pnlPercent,
    required this.positionType,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
  });

  bool get isProfitable => pnl >= 0;
}
