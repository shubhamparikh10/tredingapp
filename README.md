# Trading App (Flutter + GetX)

Mock trading client with live prices, watchlists, buy/sell ticket, and holdings.  
No real backend — a single in-process market feed powers every screen.

## Run

```bash
flutter pub get
flutter run
```

Requires Flutter **stable** channel. No env files, API keys, or extra setup.

## Features

### 1. Watchlists
- Create / rename / delete multiple watchlists (at least one kept)
- Add stocks from the fixed universe of 10 via picker
- Drag to reorder; swipe to remove
- Live LTP, change, change % per row
- Persisted with SharedPreferences
- Tap row → Buy/Sell ticket pre-filled

### 2. Live Prices
- Market overview for all 10 stocks
- Green/red flash on tick
- Configurable tick rate (**Live → speed icon**): default 500ms, stress 200ms (50 ticks/sec overall)
- Smooth under load: each row observes only its own `Rx<PriceTick>`

### 3. Buy/Sell Ticket
- Side + quantity; live LTP and order value
- Buy checks wallet balance; Sell checks held qty
- Integer / zero / negative qty blocked
- Executes at LTP at submit time; updates holdings + wallet
- Confirmation screen; wallet & orders persist

### 4. Holdings
- Qty, avg cost, LTP, value, P&L (₹ + %)
- Aggregate summary (invested, current, total P&L)
- Sort by P&L / symbol / value (default P&L desc; reorders as prices move)
- Empty state; tap row → ticket; persists across restarts

## Stocks

| Symbol | Starting LTP |
|--------|--------------|
| RELIANCE | ₹2,850.00 |
| TCS | ₹3,850.00 |
| INFY | ₹1,520.00 |
| HDFCBANK | ₹1,680.00 |
| ICICIBANK | ₹1,120.00 |
| SBIN | ₹780.00 |
| ITC | ₹450.00 |
| LT | ₹3,450.00 |
| BHARTIARTL | ₹1,550.00 |
| AXISBANK | ₹1,100.00 |

Starting wallet: **₹1,00,000.00**

## Architecture (GetX)

```
lib/
  main.dart
  app/          theme, routes, bindings
  core/         stock universe, Money (paise) helpers
  data/
    models/     PriceTick, Watchlist, Holding, Order
    services/   MarketFeed, Portfolio, Watchlist, Persistence
  features/
    shell/      bottom nav
    watchlist/
    live_prices/
    ticket/
    holdings/
```

- **MarketFeedService** — single source of price ticks (`Map<String, Rx<PriceTick>>`)
- **PortfolioService** — wallet, holdings, orders
- **WatchlistService** — multi-watchlist CRUD + order
- **PersistenceService** — SharedPreferences JSON

Money is stored as **integer paise** (1 INR = 100 paise) to avoid float drift.

## Walkthrough video

Attach a Loom / screen recording to your submission covering:

1. Create watchlist → add/reorder/remove stocks → kill & relaunch (persistence)
2. Live prices flash + raise tick rate to stress preset
3. Buy order (balance drop) + Sell validation (over-qty blocked)
4. Holdings P&L updates + sort + empty/filled states
