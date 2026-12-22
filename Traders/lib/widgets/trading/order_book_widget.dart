import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../models/stock_model.dart';

class OrderBookWidget extends StatelessWidget {
  final List<OrderBookEntry> bids;
  final List<OrderBookEntry> asks;
  final double currentPrice;
  final bool compact;

  const OrderBookWidget({
    super.key,
    required this.bids,
    required this.asks,
    required this.currentPrice,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final maxBidQty = bids.isEmpty ? 1 : bids.map((b) => b.quantity).reduce(math.max);
    final maxAskQty = asks.isEmpty ? 1 : asks.map((a) => a.quantity).reduce(math.max);
    final maxQty = math.max(maxBidQty, maxAskQty);

    final totalBidQty = bids.fold(0, (sum, b) => sum + b.quantity);
    final totalAskQty = asks.fold(0, (sum, a) => sum + a.quantity);
    final totalQty = totalBidQty + totalAskQty;
    final double bidRatio = totalQty > 0 ? (totalBidQty / totalQty) * 100 : 50;

    final double spread = (asks.isNotEmpty && bids.isNotEmpty)
        ? (asks.first.price - bids.first.price)
        : 0.10;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Order Book Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.stockGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Order Book (Market Depth)',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navyText,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.grayLightBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Spread: ₹${spread.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Column Headers
          Row(
            children: const [
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Bid Qty',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      'Bid Price (₹)',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.stockGreen,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Ask Price (₹)',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.stockRed,
                      ),
                    ),
                    Text(
                      'Ask Qty',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 8),

          // Order Book Depth Rows (up to 5 items)
          ...List.generate(
            math.max(bids.length, asks.length).clamp(0, compact ? 3 : 5),
            (index) {
              final bid = index < bids.length ? bids[index] : null;
              final ask = index < asks.length ? asks[index] : null;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3.5),
                child: Row(
                  children: [
                    // Bid side
                    Expanded(
                      child: bid != null
                          ? _buildBidRow(bid, maxQty)
                          : const SizedBox.shrink(),
                    ),
                    const SizedBox(width: 16),
                    // Ask side
                    Expanded(
                      child: ask != null
                          ? _buildAskRow(ask, maxQty)
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 14),

          // Buy vs Sell Depth Ratio Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Buyers: ${bidRatio.toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.stockGreen,
                ),
              ),
              Text(
                'Sellers: ${(100 - bidRatio).toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.stockRed,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 6,
              child: Row(
                children: [
                  Expanded(
                    flex: bidRatio.round(),
                    child: Container(color: AppColors.stockGreen),
                  ),
                  Expanded(
                    flex: (100 - bidRatio).round(),
                    child: Container(color: AppColors.stockRed),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBidRow(OrderBookEntry entry, int maxQty) {
    final double depthFraction = (entry.quantity / maxQty).clamp(0.05, 1.0);

    return Stack(
      children: [
        Positioned.fill(
          child: Align(
            alignment: Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: depthFraction,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.stockGreenLight,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${entry.quantity}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '₹${entry.price.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.stockGreen,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAskRow(OrderBookEntry entry, int maxQty) {
    final double depthFraction = (entry.quantity / maxQty).clamp(0.05, 1.0);

    return Stack(
      children: [
        Positioned.fill(
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: depthFraction,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.stockRedBg,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '₹${entry.price.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.stockRed,
                ),
              ),
              Text(
                '${entry.quantity}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
