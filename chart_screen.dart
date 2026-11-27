import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class ChartScreen extends StatefulWidget {
  const ChartScreen({super.key});

  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {
  late final WebViewController controller;
  String symbol = 'OANDA:XAUUSD';
  String interval = '1';

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF0B1118))
      ..loadHtmlString(_html(symbol, interval));
  }

  String _html(String ticker, String timeframe) => '''
<!DOCTYPE html><html><head><meta name="viewport" content="width=device-width, initial-scale=1">
<style>html,body,#tv{margin:0;width:100%;height:100%;background:#0b1118;overflow:hidden}</style>
</head><body><div id="tv"></div>
<script src="https://s3.tradingview.com/tv.js"></script>
<script>
new TradingView.widget({
  "autosize": true,
  "symbol": "$ticker",
  "interval": "$timeframe",
  "timezone": "Asia/Kolkata",
  "theme": "dark",
  "style": "1",
  "locale": "en",
  "toolbar_bg": "#0b1118",
  "enable_publishing": false,
  "allow_symbol_change": true,
  "container_id": "tv"
});
</script></body></html>''';

  Future<void> _reload() async {
    await controller.loadHtmlString(_html(symbol, interval));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Market Chart')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                DropdownButton<String>(
                  value: symbol,
                  items: const [
                    DropdownMenuItem(value: 'OANDA:XAUUSD', child: Text('XAUUSD')),
                    DropdownMenuItem(value: 'BITSTAMP:BTCUSD', child: Text('BTCUSD')),
                    DropdownMenuItem(value: 'OANDA:EURUSD', child: Text('EURUSD')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => symbol = v);
                    _reload();
                  },
                ),
                DropdownButton<String>(
                  value: interval,
                  items: const [
                    DropdownMenuItem(value: '1', child: Text('1m')),
                    DropdownMenuItem(value: '5', child: Text('5m')),
                    DropdownMenuItem(value: '15', child: Text('15m')),
                    DropdownMenuItem(value: '60', child: Text('1h')),
                    DropdownMenuItem(value: '240', child: Text('4h')),
                    DropdownMenuItem(value: 'D', child: Text('1D')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => interval = v);
                    _reload();
                  },
                ),
              ],
            ),
          ),
          Expanded(child: WebViewWidget(controller: controller)),
          const Padding(
            padding: EdgeInsets.all(10),
            child: Text(
              'Chart is provided by TradingView. Symbol availability and data may vary by provider.',
              style: TextStyle(fontSize: 11, color: Colors.white60),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
