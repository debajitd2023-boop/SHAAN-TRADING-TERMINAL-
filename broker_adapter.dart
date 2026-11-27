/// Broker integration contract.
///
/// IMPORTANT:
/// - No broker credentials are collected or stored in this MVP.
/// - Implementations must use official broker-supported APIs/bridges only.
/// - Start with read-only account/market data access.
/// - Live order placement must be separately authorized and guarded.
abstract interface class BrokerAdapter {
  String get brokerName;
  Future<BrokerConnectionStatus> connectReadOnly();
  Future<void> disconnect();
  Future<BrokerAccountSnapshot?> getAccountSnapshot();
  Future<List<BrokerPosition>> getOpenPositions();
}

enum BrokerConnectionStatus { connected, unsupported, needsSetup, failed }

class BrokerAccountSnapshot {
  const BrokerAccountSnapshot({
    required this.accountCurrency,
    required this.balance,
    required this.equity,
  });

  final String accountCurrency;
  final double balance;
  final double equity;
}

class BrokerPosition {
  const BrokerPosition({
    required this.symbol,
    required this.side,
    required this.volume,
    required this.unrealizedPnl,
  });

  final String symbol;
  final String side;
  final double volume;
  final double unrealizedPnl;
}

/// These are intentionally unimplemented provider placeholders.
/// Exness API eligibility and XM connection options must be verified per account.
class ExnessAdapterPlaceholder implements BrokerAdapter {
  @override
  String get brokerName => 'Exness';

  @override
  Future<BrokerConnectionStatus> connectReadOnly() async =>
      BrokerConnectionStatus.needsSetup;

  @override
  Future<void> disconnect() async {}

  @override
  Future<BrokerAccountSnapshot?> getAccountSnapshot() async => null;

  @override
  Future<List<BrokerPosition>> getOpenPositions() async => [];
}

class XmAdapterPlaceholder implements BrokerAdapter {
  @override
  String get brokerName => 'XM';

  @override
  Future<BrokerConnectionStatus> connectReadOnly() async =>
      BrokerConnectionStatus.needsSetup;

  @override
  Future<void> disconnect() async {}

  @override
  Future<BrokerAccountSnapshot?> getAccountSnapshot() async => null;

  @override
  Future<List<BrokerPosition>> getOpenPositions() async => [];
}
