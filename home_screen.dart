import 'package:flutter/material.dart';
import '../models/trade_models.dart';
import '../services/risk_manager.dart';
import '../services/trading_guard.dart';
import 'chart_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final capitalController = TextEditingController(text: '50000');
  final lossController = TextEditingController(text: '0');
  final entryController = TextEditingController(text: '4000');
  final slController = TextEditingController(text: '3990');
  final tpController = TextEditingController(text: '4030');
  double riskPercent = 1;
  int tradesToday = 0;
  Emotion emotion = Emotion.calm;
  String broker = 'Exness';
  TradingMode mode = TradingMode.assisted;
  final checks = StrategyChecks();
  final List<String> journal = [];

  double get capital => double.tryParse(capitalController.text) ?? 0;
  double get loss => double.tryParse(lossController.text) ?? 0;
  double get riskMoney => RiskManager.riskAmount(
        capital: capital,
        riskPercent: riskPercent,
      );
  double get dailyLimit => riskMoney * 2;
  double get entry => double.tryParse(entryController.text) ?? 0;
  double get sl => double.tryParse(slController.text) ?? 0;
  double get tp => double.tryParse(tpController.text) ?? 0;
  double get rr => RiskManager.rewardRisk(entry: entry, stopLoss: sl, takeProfit: tp);

  GuardResult get guard => TradingGuard.canRecordTrade(
        checks: checks,
        emotion: emotion,
        tradesToday: tradesToday,
        realizedLoss: loss,
        dailyLossLimit: dailyLimit,
        actualRewardRisk: rr,
      );

  @override
  void dispose() {
    capitalController.dispose();
    lossController.dispose();
    entryController.dispose();
    slController.dispose();
    tpController.dispose();
    super.dispose();
  }

  void _recordTrade() {
    setState(() {
      tradesToday++;
      journal.insert(
        0,
        'Trade #$tradesToday • $broker • RR 1:${rr.toStringAsFixed(2)} • ${DateTime.now()}',
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Demo trade recorded in this session.')),
    );
  }

  Widget _metric(String label, String value, {Color? color}) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.white60, fontSize: 12)),
              const SizedBox(height: 7),
              Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
        ),
      );

  Widget _section(String title, Widget child) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 14),
              child,
            ],
          ),
        ),
      );

  Widget _numberField(String label, TextEditingController controller) => SizedBox(
        width: 145,
        child: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: label),
          onChanged: (_) => setState(() {}),
        ),
      );

  Widget _check(String title, bool value, ValueChanged<bool?> onChanged) =>
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        title: Text(title, style: const TextStyle(fontSize: 13)),
        value: value,
        onChanged: onChanged,
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('SHAAN TRADING TERMINAL', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text('Personal trading control centre', style: TextStyle(fontSize: 11, color: Colors.white60)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Open chart',
            icon: const Icon(Icons.candlestick_chart),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChartScreen())),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Row(
            children: [
              Expanded(child: _metric('Capital', '₹${capital.toStringAsFixed(0)}')),
              Expanded(child: _metric('Risk / trade', '₹${riskMoney.toStringAsFixed(0)}')),
            ],
          ),
          Row(
            children: [
              Expanded(child: _metric('Daily loss limit', '₹${dailyLimit.toStringAsFixed(0)}', color: Colors.orangeAccent)),
              Expanded(child: _metric('Trades today', '$tradesToday / 2')),
            ],
          ),
          _section('Trading setup', Column(
            children: [
              TextField(
                controller: capitalController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Trading capital (₹)'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Risk per trade'),
                  const Spacer(),
                  DropdownButton<double>(
                    value: riskPercent,
                    items: const [
                      DropdownMenuItem(value: 0.5, child: Text('0.5%')),
                      DropdownMenuItem(value: 1, child: Text('1%')),
                      DropdownMenuItem(value: 2, child: Text('2%')),
                    ],
                    onChanged: (v) => setState(() => riskPercent = v ?? 1),
                  ),
                ],
              ),
              DropdownButtonFormField<TradingMode>(
                value: mode,
                decoration: const InputDecoration(labelText: 'Trading mode'),
                items: const [
                  DropdownMenuItem(value: TradingMode.assisted, child: Text('Assisted – manual execution')),
                  DropdownMenuItem(value: TradingMode.controlled, child: Text('Controlled – broker execution (disabled in MVP)')),
                ],
                onChanged: (v) => setState(() => mode = v ?? TradingMode.assisted),
              ),
            ],
          )),
          _section('Broker connection', Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                value: broker,
                decoration: const InputDecoration(labelText: 'Select broker'),
                items: const [
                  DropdownMenuItem(value: 'Exness', child: Text('Exness')),
                  DropdownMenuItem(value: 'XM', child: Text('XM')),
                  DropdownMenuItem(value: 'Other broker', child: Text('Other broker')),
                ],
                onChanged: (v) => setState(() => broker = v ?? 'Exness'),
              ),
              const SizedBox(height: 10),
              const Row(
                children: [
                  Icon(Icons.link_off, color: Colors.orangeAccent),
                  SizedBox(width: 8),
                  Expanded(child: Text('Not connected • Provider adapter setup required', style: TextStyle(fontSize: 12))),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'This build does not request broker passwords or place live orders. Broker connection is an integration placeholder.',
                style: TextStyle(fontSize: 11, color: Colors.white60),
              ),
            ],
          )),
          _section('Strategy checklist', Column(
            children: [
              _check('1D + 4H + 1H bias confirmed', checks.biasConfirmed, (v) => setState(() => checks.biasConfirmed = v ?? false)),
              _check('1H + 15M zone confirmed', checks.zoneConfirmed, (v) => setState(() => checks.zoneConfirmed = v ?? false)),
              _check('1M liquidity sweep confirmed', checks.liquiditySweep, (v) => setState(() => checks.liquiditySweep = v ?? false)),
              _check('Opposite candle confirmation', checks.oppositeCandle, (v) => setState(() => checks.oppositeCandle = v ?? false)),
            ],
          )),
          _section('Trade risk calculator', Column(
            children: [
              Wrap(spacing: 10, runSpacing: 10, children: [
                _numberField('Entry', entryController),
                _numberField('Stop loss', slController),
                _numberField('Take profit', tpController),
              ]),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Actual reward / risk'),
                  Text('1 : ${rr.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: lossController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Realized loss today (₹)'),
                onChanged: (_) => setState(() {}),
              ),
            ],
          )),
          _section('Emotional safety', Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('How are you feeling before this trade?'),
              const SizedBox(height: 8),
              DropdownButtonFormField<Emotion>(
                value: emotion,
                items: const [
                  DropdownMenuItem(value: Emotion.calm, child: Text('Calm')),
                  DropdownMenuItem(value: Emotion.fear, child: Text('Fear')),
                  DropdownMenuItem(value: Emotion.greed, child: Text('Greed')),
                  DropdownMenuItem(value: Emotion.revenge, child: Text('Revenge')),
                  DropdownMenuItem(value: Emotion.fomo, child: Text('FOMO')),
                ],
                onChanged: (v) => setState(() => emotion = v ?? Emotion.calm),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: guard.allowed ? Colors.green.withValues(alpha: .12) : Colors.red.withValues(alpha: .10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  guard.allowed ? 'READY FOR MANUAL REVIEW: ${guard.reason}' : 'TRADE BLOCKED: ${guard.reason}',
                  style: TextStyle(color: guard.allowed ? Colors.greenAccent : Colors.orangeAccent, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: guard.allowed && mode == TradingMode.assisted ? _recordTrade : null,
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Record approved demo trade'),
                ),
              ),
              if (mode == TradingMode.controlled)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('Controlled execution is intentionally disabled until broker API, authorization and server-side risk controls are implemented.', style: TextStyle(fontSize: 11, color: Colors.white60)),
                ),
            ],
          )),
          _section('Session journal', journal.isEmpty
              ? const Text('No demo trades recorded in this session.', style: TextStyle(color: Colors.white60))
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: journal.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text('• $e', style: const TextStyle(fontSize: 12)),
                  )).toList(),
                )),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'MVP notice: trade count and journal are session-only in this starter build. This is not connected to a broker and does not enforce broker-side limits. Verify all prices and risk calculations before any real trade.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, color: Colors.white54),
            ),
          ),
        ],
      ),
    );
  }
}
