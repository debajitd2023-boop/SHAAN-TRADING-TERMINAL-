# Architecture

```text
Flutter Android UI
  ├── Dashboard / Chart / Journal
  ├── Strategy checklist
  ├── Emotion gate
  └── Risk calculator
        |
        v
Domain services
  ├── RiskManager
  ├── TradingGuard
  └── Trade journal repository (next milestone)
        |
        v
Broker adapter interface
  ├── Exness adapter (placeholder)
  ├── XM adapter (placeholder)
  └── Other broker adapter (future)
        |
        v
Authenticated backend / official broker API or supported MT bridge
```

## Security boundary
Do not embed broker API secrets in the mobile app. Production broker credentials/tokens should be handled by a secure backend or broker-authorized OAuth flow. Start read-only. Controlled execution requires explicit opt-in, server-side validation, order idempotency, audit logs, and an emergency kill switch.
