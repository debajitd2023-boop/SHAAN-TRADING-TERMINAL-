class RiskManager {
  static double riskAmount({
    required double capital,
    required double riskPercent,
  }) =>
      capital * riskPercent / 100;

  static double dailyLossLimit({
    required double capital,
    required double riskPercent,
    int maxTrades = 2,
  }) =>
      riskAmount(capital: capital, riskPercent: riskPercent) * maxTrades;

  static double rewardRisk({
    required double entry,
    required double stopLoss,
    required double takeProfit,
  }) {
    final risk = (entry - stopLoss).abs();
    if (risk == 0) return 0;
    return (takeProfit - entry).abs() / risk;
  }

  /// Generic position size helper. Real broker sizing must use contract size,
  /// tick value, account currency and conversion rates for each instrument.
  static double unitsFromPriceRisk({
    required double riskMoney,
    required double entry,
    required double stopLoss,
    required double valuePerPriceUnitPerUnit,
  }) {
    final distance = (entry - stopLoss).abs();
    final denominator = distance * valuePerPriceUnitPerUnit;
    if (denominator <= 0) return 0;
    return riskMoney / denominator;
  }
}
