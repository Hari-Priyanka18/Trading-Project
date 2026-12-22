import 'package:flutter/material.dart';
import '../../models/stock_model.dart';
import 'interactive_stock_chart.dart';

/// Trade Terminal Chart widget displaying interactive stock performance
/// with timeframe toggles (1D, 1W, 1M, 1Y) and chart modes (Candlestick, Line, Bar),
/// styled to match Market Performance.
class TradeTerminalChart extends StatefulWidget {
  final Stock stock;
  final Listenable? chartResetListenable;

  const TradeTerminalChart({
    super.key,
    required this.stock,
    this.chartResetListenable,
  });

  @override
  State<TradeTerminalChart> createState() => _TradeTerminalChartState();
}

class _TradeTerminalChartState extends State<TradeTerminalChart> {
  String _selectedTimeframe = '1D';

  List<double> _resolvePoints(List<double> raw, double fallbackPrice) {
    final valid = raw.where((v) => v.isFinite && v > 0).toList();
    if (valid.isNotEmpty) return valid;
    if (fallbackPrice.isFinite && fallbackPrice > 0) return [fallbackPrice];
    return const [];
  }

  List<double> _getCurrentDataPoints() {
    switch (_selectedTimeframe) {
      case '1W':
        return _resolvePoints(widget.stock.pricePoints1W, widget.stock.price);
      case '1M':
        return _resolvePoints(widget.stock.pricePoints1M, widget.stock.price);
      case '1Y':
        return _resolvePoints(widget.stock.pricePoints1Y, widget.stock.price);
      case '1D':
      default:
        return _resolvePoints(widget.stock.pricePoints1D, widget.stock.price);
    }
  }

  @override
  Widget build(BuildContext context) {
    return InteractiveStockChart(
      dataPoints: _getCurrentDataPoints(),
      isPositive: widget.stock.isGainer,
      currentPrice: widget.stock.price,
      change: widget.stock.change,
      changePercent: widget.stock.changePercent,
      initialMode: ChartMode.candlestick,
      chartResetListenable: widget.chartResetListenable,
      onTimeframeChanged: (timeframe) {
        setState(() {
          _selectedTimeframe = timeframe;
        });
      },
    );
  }
}
