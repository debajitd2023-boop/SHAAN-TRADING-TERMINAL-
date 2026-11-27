enum TradingMode { assisted, controlled }
enum Emotion { calm, fear, greed, revenge, fomo }

class StrategyChecks {
  bool biasConfirmed = false;
  bool zoneConfirmed = false;
  bool liquiditySweep = false;
  bool oppositeCandle = false;

  bool get allPassed =>
      biasConfirmed && zoneConfirmed && liquiditySweep && oppositeCandle;
}

class TradeRecord {
  TradeRecord({
    required this.symbol,
    required this.side,
    required this.entry,
    required this.stopLoss,
    required this.takeProfit,
    required this.riskAmount,
    required this.timestamp,
    required this.emotion,
    required this.notes,
  });

  final String symbol;
  final String side;
  final double entry;
  final double stopLoss;
  final double takeProfit;
  final double riskAmount;
  final DateTime timestamp;
  final Emotion emotion;
  final String notes;
}
