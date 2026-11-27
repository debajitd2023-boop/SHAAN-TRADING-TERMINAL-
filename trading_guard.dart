import '../models/trade_models.dart';

class GuardResult {
  const GuardResult(this.allowed, this.reason);
  final bool allowed;
  final String reason;
}

class TradingGuard {
  static GuardResult canRecordTrade({
    required StrategyChecks checks,
    required Emotion emotion,
    required int tradesToday,
    required double realizedLoss,
    required double dailyLossLimit,
    required double actualRewardRisk,
    double minimumRewardRisk = 3,
  }) {
    if (tradesToday >= 2) {
      return const GuardResult(false, 'Daily maximum of 2 trades reached.');
    }
    if (realizedLoss >= dailyLossLimit) {
      return const GuardResult(false, 'Daily loss limit reached.');
    }
    if (emotion != Emotion.calm) {
      return const GuardResult(false, 'Pause: emotional state is not calm.');
    }
    if (!checks.allPassed) {
      return const GuardResult(false, 'Complete all strategy confirmations.');
    }
    if (actualRewardRisk < minimumRewardRisk) {
      return GuardResult(false, 'Minimum RR 1:${minimumRewardRisk.toStringAsFixed(1)} required.');
    }
    return const GuardResult(true, 'Checks passed. Review order details before execution.');
  }
}
