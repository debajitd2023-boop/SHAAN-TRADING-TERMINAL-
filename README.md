# SHAAN TRADING TERMINAL — Android MVP 0.1

Flutter starter project for a personal trading terminal.

## Included
- Dark Android dashboard
- TradingView widget in a WebView (internet required)
- Symbol/timeframe selectors for XAUUSD, BTCUSD and EURUSD
- Capital and risk calculator
- Entry / stop-loss / take-profit RR calculator
- SMC pre-trade checklist
- Emotion gate (calm/fear/greed/revenge/FOMO)
- Daily maximum of two recorded trades and daily loss guard
- Broker adapter interfaces and Exness/XM placeholders
- Assisted and controlled mode selector; controlled execution is deliberately disabled

## Important limitations
This is a source-code MVP, not a production-ready broker terminal.
- TradingView widget is a hosted chart widget; it is not the licensed TradingView Charting Library and may not expose every drawing/indicator feature.
- Broker integrations are placeholders. No broker credentials are requested, no live account is connected, and no orders are sent.
- Exness API eligibility depends on account type and supported API access. XM integration must be verified with XM and/or the account's supported MT4/MT5 route.
- Trade journal and daily counters are currently held in memory and reset when the app process restarts.
- The current generic risk calculation is not a broker-accurate lot-size calculation. Production sizing needs instrument contract size, tick value, account currency and conversion.
- This app cannot technically stop trades placed separately in a broker app. Real enforcement requires broker-side controls or an authorized execution gateway.

## Build on a computer with Flutter installed
1. Install Flutter SDK and Android Studio.
2. Extract this ZIP.
3. In the project folder run:
   ```bash
   flutter pub get
   flutter run
   ```
4. To create an APK:
   ```bash
   flutter build apk --release
   ```
   APK output: `build/app/outputs/flutter-apk/app-release.apk`

## Android internet permission
Flutter's default Android template generally includes INTERNET permission for debug builds. Confirm this line exists in `android/app/src/main/AndroidManifest.xml` for release:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

## Next production milestones
1. Persist settings and journal locally (SQLite/Drift or Isar).
2. Add authenticated backend and encrypted secret storage.
3. Implement official broker read-only adapters after account/API eligibility verification.
4. Add live market-data feed and instrument-specific risk/lot sizing.
5. Add server-side risk guard and explicit order confirmation for controlled execution.
6. Add audit log, kill switch, duplicate-order protection, stale-price checks and connection-loss handling.
