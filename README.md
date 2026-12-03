# trade_app

A new Flutter project.

# 021 Trading App – Flutter Assignment

A simulated stock trading application built using Flutter and Dart, featuring real-time mock market prices, multiple watchlists, Buy/Sell orders, wallet management and portfolio holdings.

## Features

### 1. Watchlist
- Create, rename and delete multiple watchlists.
- Add and remove stocks.
- Drag-and-drop stock reordering.
- Persist watchlists using Hive.
- Display live stock prices, changes and percentage changes.
- Open Buy/Sell tickets directly from stocks.

### 2. Live Market Prices
- Live mock market feed for 10 stocks.
- Continuously updating LTP.
- Green/red price movement indicators.
- Configurable tick interval.
- Shared market data service across application features.
- Stream-based price updates.

### 3. Buy/Sell Trading
- Buy and sell simulated stock orders.
- Live stock prices on the order ticket.
- Quantity validation.
- Wallet balance validation.
- Holdings quantity validation for Sell.
- Execute orders at the latest available LTP.
- Persist wallet balance and order history.

### 4. Portfolio Holdings
- Display currently held stocks.
- Quantity and average purchase price.
- Live LTP and current market value.
- Profit/loss in ₹ and percentage.
- Total invested amount and portfolio value.
- Sort holdings by P&L, symbol and current value.
- Automatic holding updates after Buy/Sell orders.

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application |
| Dart | Programming language |
| Flutter BLoC | State management |
| Hive | Local persistence |
| GoRouter | Navigation dependency |
| fl_chart | Charts dependency |
| intl | Date and time formatting |
| Equatable | State comparison |

## Supported Stocks

1. RELIANCE
2. TCS
3. INFY
4. HDFCBANK
5. ICICIBANK
6. SBIN
7. ITC
8. LT
9. BHARTIARTL
10. AXISBANK

## Architecture

```text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   ├── routes/
│   └── theme/
├── core/
│   ├── constants/
│   ├── models/
│   ├── services/
│   └── utils/
├── features/
│   ├── market/
│   │   ├── bloc/
│   │   ├── repository/
│   │   └── screens/
│   ├── watchlist/
│   │   ├── bloc/
│   │   ├── models/
│   │   ├── repository/
│   │   └── screens/
│   ├── trading/
│   │   ├── bloc/
│   │   ├── models/
│   │   ├── repository/
│   │   └── screens/
│   └── holdings/
│       ├── bloc/
│       ├── models/
│       └── screens/
└── shared/
    └── widgets/
```

## Prerequisites

- Flutter stable channel
- Dart SDK compatible with your Flutter installation
- Android Studio or VS Code
- Android emulator or physical Android device

## Installation and Run

Clone the repository:

```bash
git clone <https://github.com/AhamedAbisheik/trade_app.git>
```

Navigate to the project:

```bash
cd trading_app
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

No real backend or API credentials are required.

## Market Data Simulation

The application uses a locally generated mock market feed.

- Initial prices are configured for all 10 stocks.
- Price changes are generated continuously.
- Each stock receives approximately 5 ticks per second at the default stress configuration.
- The market feed acts as the shared source of stock prices.
- Prices are maintained in memory during the application session.

## Financial Calculations

All stock prices and monetary transaction values are represented using integer paise to minimize floating-point precision issues.

Order value:

```text
Order Value = Quantity × Execution Price
```

Portfolio P&L:

```text
P&L = Current Market Value - Invested Value
```

Percentage return:

```text
P&L % = (P&L / Invested Value) × 100
```

## Persistence

Hive is used for local application storage.

Persisted information includes:

- Watchlists and their stock symbols.
- Wallet balance.
- Executed order history.
- Portfolio holdings.

## Testing

Run static analysis:

```bash
flutter analyze
```

Run automated tests:

```bash
flutter test
```

Test the following scenarios:

- Watchlist creation and persistence.
- Stock reordering and removal.
- Duplicate stock prevention.
- Live price updates.
- Buy/Sell balance validation.
- Sell quantity validation.
- Weighted average cost calculations.
- Holdings P&L calculations.
- Order history persistence.
- Application restart recovery.

## Limitations

This is a simulated trading application created for the 021 Trading Flutter assignment.

- No real exchange connection.
- No actual financial transactions.
- No live brokerage account integration.
- Mock market prices are generated locally.

## Author

Flutter Developer

## Assignment

021 Trading App Flutter Assignment – December 2026.

## Walkthrough Video

[Watch 021 Trading App Demo](https://drive.google.com/file/d/1B8Q9PxNuwe6jnZILGs1deMOvylsa8hkx/view?usp=drive_link)
