# Crypto Explorer

Crypto Explorer is a Flutter app for browsing the 20 cryptocurrencies with the
largest market capitalizations. It fetches current market data from CoinGecko
and presents it in a searchable, sortable list.

## Features

- View the top 20 coins ranked by market capitalization.
- Search the top 20 by coin name or ticker symbol.
- Sort by market capitalization or price, highest first (market cap by default).
- See a compact 7-day price trend on each Markets card.
- See each coin's rank, current price, and 24-hour price change.
- Open a detail page for current price, 24-hour change, market-cap rank, and
  market capitalization.
- View an interactive 24-hour price chart on the coin detail page.
- Switch between light and dark themes.
- See shimmering skeleton cards while the initial market data loads.
- Refresh from the app bar or pull down on the list.
- Keep previously loaded coins visible if a refresh fails, with a retry action.

## Requirements

- Flutter `3.38.0` or later.
- Dart `3.14.0` or later.
- An Android emulator or device (Android project files are included).

Check your installed versions with:

```sh
flutter --version
```

## Run the app

From the project root:

```sh
flutter pub get
flutter run
```

If more than one device is connected, list available targets with
`flutter devices`, then select one with `flutter run -d <device-id>`.

## Data source

The app uses CoinGecko's public `/api/v3/coins/markets` endpoint. It requests
USD prices, ordered by market capitalization, with a page size of 20. No API key
is configured. CoinGecko may rate-limit public requests; if a request fails,
use the refresh or retry action.

## Project structure

The app separates UI, domain logic, and data access:

```text
lib/
  main.dart
  features/coins/
    data/          CoinGecko HTTP source, JSON model, repository implementation
    domain/        Coin entity, repository contract, use case
    presentation/  Cubit states, list/detail pages, coin list tile
test/
  data/            CoinGecko request and response tests
  presentation/    Cubit and widget tests
```

The main data flow is:

```text
CoinListPage -> CoinsCubit -> GetTopCoins -> CoinRepository
             -> CoinGeckoRemoteDataSource -> CoinGecko API
```

## Tests and analysis

Run the test suite and static analyzer from the project root:

```sh
flutter test
flutter analyze
```

Tests cover API request/response handling, Cubit loading and error states,
search and sorting, and detail-page content.
