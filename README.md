# Trade App Task

Flutter trading app (`trade_app_task`).

A simulated stock-trading app with live prices, watchlists, market orders and a live holdings view.
All market data comes from an in-app mock feed, so the app runs without any backend.

---

## Getting started

**Requirements:** Flutter 3.35+ (Dart SDK `^3.9.2`)

```bash
flutter pub get
flutter run
```

**Packages used**

| Package | Version | Why |
|---|---|---|
| `flutter_riverpod` | ^3.3.2 | State management and dependency injection |
| `shared_preferences` | ^2.5.5 | Local persistence (watchlists, wallet, holdings, orders) |

No other setup is needed. On first launch the app starts with:
- a watchlist called **My Watchlist** containing RELIANCE, TCS and INFY
- a wallet balance of **₹1,00,000**
- no holdings and no orders

---

## App walkthrough

The app has three tabs in the bottom navigation bar.

### 1. Watchlist

| Action | How |
|---|---|
| Switch watchlist | Tap a chip at the top |
| Create a watchlist | Tap **+ New** chip, or ⋮ menu → *New watchlist* |
| Rename / delete | ⋮ menu → *Rename* / *Delete* (delete asks for confirmation) |
| Add stocks | Tap **Add stocks** → tick stocks in the picker (all 10 stocks are listed) |
| Reorder | Drag the ☰ handle on the left of a row |
| Remove a stock | Swipe the row to the left → **Undo** is available in the snackbar |
| Trade | Tap a row → Buy/Sell ticket opens for that stock |

Each row shows symbol, name, last price, change and change %. Prices update live.

### 2. Markets

Live overview of all 10 stocks. The price area of a row flashes **green** when the price goes up and **red** when it goes down.

The **⚡ speed menu** (top right) changes the feed's tick rate: 1, 2, 5, 10 or 20 ticks per second **per stock**
(5 per stock = 50 ticks/sec overall, the stress level). Tap any row to open the Buy/Sell ticket.

### 3. Holdings

- **Summary card** at the top: total invested, current value, total P&L (₹ and %), available balance
- **Rows**: symbol, quantity, average cost, LTP, current value, P&L (₹ and %), all updating live
- **Sort** (⇅ icon): by P&L, symbol or current value. Default is P&L, highest first. Selecting the active option again reverses the direction
- **Tap a row** → ticket opens on **Sell** for that stock
- **Order history** (🧾 icon): every executed order, newest first
- Empty state is shown when nothing is held

### Buy/Sell ticket

1. Opens pre-filled with the tapped stock (from Watchlist, Markets or Holdings)
2. Choose **Buy** or **Sell**, enter a quantity
3. LTP and order value update live while the ticket is open
4. Errors are shown under the quantity field and the submit button stays disabled while the order is invalid:
   - quantity must be a whole number greater than 0 (max 1,00,000)
   - Buy: order value must not exceed the available balance
   - Sell: quantity must not exceed the shares held
5. On submit the order executes at the **LTP at that moment**, and a confirmation screen shows the executed price, value, time, order ID and the new balance

---

## Architecture

Clean architecture with a feature-first layout. Every module has `domain`, `data` and `presentation` layers.

```
lib/
├── main.dart                     # Loads SharedPreferences, starts ProviderScope
├── app/
│   ├── app.dart                  # MaterialApp + theme
│   └── home_shell.dart           # Bottom tabs; wires screens to the order ticket
├── core/
│   ├── market_data/              # Shared module: the single source of prices
│   │   ├── domain/               # Stock, PriceTick, TickRate, repository contract, use cases
│   │   ├── data/                 # MockMarketFeed, stock catalogue, repository impl
│   │   ├── presentation/         # Live price providers, StockTile, PriceFlash
│   │   └── market_data_injection.dart
│   ├── storage/                  # SharedPreferences provider
│   ├── theme/                    # Colours, numeric text style
│   └── utils/                    # Price formatting (₹ with Indian grouping)
└── features/
    ├── watchlist/                # Feature 1
    ├── markets/                  # Feature 2 (screen + tick-rate menu)
    └── trading/                  # Features 3 and 4: wallet, orders, ticket, holdings
```

### Dependency rules

```mermaid
flowchart LR
  P[presentation] --> D[domain]
  DA[data] --> D
  I["*_injection.dart"] --> DA
  I --> D
  P --> I
```

- **domain** is pure Dart: no Flutter, no data or presentation imports
- **presentation** never imports **data**; it gets use cases through the module's `*_injection.dart`
- **features never import each other.** Shared code lives in `core/`. Screens that need to open the
  order ticket receive an `onStockTap` callback from `HomeShell`

### Why these module boundaries

- **`core/market_data` is shared, not a feature.** Watchlist, Markets, the ticket and Holdings all read prices
  from it. Putting it in a feature would force other features to import that feature.
- **Holdings lives inside `trading`.** Holdings, wallet and orders are all parts of one `TradingAccount`:
  a single order changes all three at once, so they share one domain model and one repository.

---

## Key design decisions

### Mock market feed (single source of prices)
- `MockMarketFeed` implements the `MarketFeedDataSource` interface, so it can be replaced by a WebSocket
  feed without touching the rest of the app.
- Each stock ticks independently at random moments (not all at once), moving ±0.10% per tick in
  **5-paise steps** (NSE tick size).
- Overall rate = ticks per stock × 10. The timer runs only while someone is listening.
- Changing the tick rate does not reset prices.

### Smooth UI under high tick rates
- Ticks are buffered and applied **once per frame**. A burst of ticks for the same stock within one frame
  results in a single update with the latest price.
- Each row watches only its own symbol (Riverpod `select`), so a tick rebuilds only the affected row.
  List screens themselves do not rebuild on ticks.
- The flash animation repaints only the price area (`RepaintBoundary`) and pauses in hidden tabs.
- Holdings: rows, summary and sort order are read as separate slices of one per-frame snapshot. The list
  rebuilds only when the **order** of rows actually changes (for example a row crossing from loss to gain).

### Money math (no floating point)
- All amounts are stored as **integer paise** (`₹1,295.50` → `129550`).
- A holding stores **total invested paise**, not an average price. The average is computed and rounded
  to the nearest paisa only for display, so repeated buys never drift.
- Order value = quantity × LTP, both integers.
- Percentages are the only `double` values, and they are used for display only.
- The holdings summary is computed from the same rows that are displayed, so
  **total = sum of rows** at every frame.

### Orders
- Market orders only. The price is read from the feed **at the moment of submit**
  (`MarketDataRepository.getLastTradedPrice`), not from what the screen last showed.
- Validation runs live while typing and again inside the `PlaceOrder` use case at submit time.
  If the price moves and the order becomes invalid, the error is shown inline.
- Buy deducts the order value from the wallet and creates the holding or updates its average cost.
- Sell credits the order value to the wallet and reduces the quantity; a holding at zero quantity is removed.

### Persistence
| Data | Storage key |
|---|---|
| Watchlists (and their order) | `watchlists.v1` |
| Selected watchlist | `watchlists.selectedId` |
| Wallet balance, holdings and order history | `trading.account.v1` |

The trading account is saved as a single JSON value, so balance, holdings and orders are always saved
together. Corrupt or missing data falls back to the initial state instead of crashing.

---

## Configuration

| Setting | Location | Default |
|---|---|---|
| Tick rate per stock | ⚡ menu on Markets, or `TickRate.defaultPerStock` | 2 / sec |
| Tick rate options | `TickRate.options` | 1, 2, 5, 10, 20 |
| Starting balance | `TradingAccount.initialBalancePaise` | ₹1,00,000 |
| Max quantity per order | `OrderRules.maxQuantity` | 1,00,000 |
| Flash duration | `PriceFlash.duration` | 600 ms |

---

## Assumptions and limitations

- Prices are simulated; there are no market hours, circuits or order book.
- Previous close is fixed for the session, so change / change % is measured against it.
- Market orders only (no limit orders), no brokerage, taxes or charges.
- Sell proceeds are credited back to the wallet.
- Short selling is not allowed.
- Data is stored locally on the device; there is no login or sync.

