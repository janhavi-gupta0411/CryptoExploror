# Crypto Explorer

A beginner-friendly Flutter app that displays the 20 highest-ranked
cryptocurrencies from CoinGecko. Open a coin for more market information, or
pull down on the list to refresh it.

## Run the app

Use Flutter 3.50.4 or newer (Dart 3.14 or newer). On a fresh clone, create the
platform launch targets once:

```sh
flutter create --platforms=android,ios,web .
flutter pub get
flutter run
```

Do not overwrite the existing `lib` or `test` directories when prompted.

The app uses CoinGecko's public markets endpoint. The free public API can rate
limit requests, so an error state includes a retry action.

## Architecture, step by step

The data flows inward: the presentation layer calls a use case, the use case
uses the domain repository contract, and the data repository fulfills that
contract with CoinGecko.

| File | Responsibility and layer | How it connects / how to test |
| --- | --- | --- |
| `lib/main.dart` | App entry point and dependency wiring (presentation). | Creates the HTTP client and provides the use case to the Cubit; launch with `flutter run`. |
| `lib/features/coins/domain/entities/coin.dart` | Framework-independent coin and market values (domain). | Shared by all layers; inspect null market values in the detail screen. |
| `lib/features/coins/domain/repositories/coin_repository.dart` | Contract for loading coins (domain). | Implemented by the data repository; substitute a fake repository in Cubit tests. |
| `lib/features/coins/domain/usecases/get_top_coins.dart` | One operation the UI needs (domain). | Calls the repository contract; exercised by Cubit tests. |
| `lib/features/coins/data/models/coin_model.dart` | Converts CoinGecko JSON into a domain entity (data). | Used by the remote source and repository; verified in the API source test. |
| `lib/features/coins/data/datasources/coingecko_remote_data_source.dart` | Builds the top-20 request and checks/decodes its response (data). | Uses an injected HTTP client; test it with the fake HTTP client in `test/data`. |
| `lib/features/coins/data/repositories/coin_repository_impl.dart` | Adapts remote models to the domain contract (data). | Called by the use case; can be tested with a fake data source. |
| `lib/features/coins/presentation/cubit/coins_state.dart` | Describes initial, loading, success, empty and error UI states (presentation). | Emitted by `CoinsCubit`; observe states in `test/presentation`. |
| `lib/features/coins/presentation/cubit/coins_cubit.dart` | Loads and refreshes coins, keeping prior results visible during refresh (presentation). | Calls `GetTopCoins`; tested with fake repositories. |
| `lib/features/coins/presentation/pages/coin_list_page.dart` | Displays list/loading/empty/error states and handles pull-to-refresh (presentation). | Reads the Cubit and opens the detail page; run the app and pull the list down. |
| `lib/features/coins/presentation/widgets/coin_list_tile.dart` | Shows a coin's name, symbol, logo, price and 24-hour change (presentation). | Receives a domain `Coin`; verify it from the list screen. |
| `lib/features/coins/presentation/pages/coin_detail_page.dart` | Shows the selected coin and available market statistics (presentation). | Receives the selected domain `Coin`; tap a list row to open it. |

## Test and analyze

```sh
flutter test
flutter analyze
```

The data-source tests check the CoinGecko request and response/error handling.
The Cubit tests check loading, success, empty and error state transitions.
