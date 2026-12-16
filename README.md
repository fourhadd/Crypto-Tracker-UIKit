# Crypto Tracker (UIKit)

An iOS app that shows live prices for the top 100 cryptocurrencies. Built with Swift and UIKit, with no third-party dependencies. Market data comes from the [CoinGecko API](https://www.coingecko.com/en/api).

<img src="Screenshots/coin-list.png" width="280" alt="Coin list with prices and 24-hour changes">

## Features

- Top 100 coins by market cap, with price and 24-hour change
- Search by name or symbol
- Favorites, saved on the device
- Detail screen with rank, market cap, volume, and 24-hour high and low
- Pull to refresh, plus loading, empty and error states

## Tech

- **UI:** UIKit in code, Auto Layout, `UITableView`, `UINavigationController`
- **Architecture:** MVVM with dependencies passed through initializers
- **Networking:** `URLSession` and `Codable`
- **Storage:** `UserDefaults`
- **Tests:** XCTest

## Structure

```
CryptoTracker/
├── App/          App and scene delegates, dependency setup
├── Core/         Networking, storage, formatting, image loading
├── Models/       Coin
└── Features/
    ├── CoinList/     Views, ViewModels
    └── CoinDetail/   Views, ViewModels
CryptoTrackerTests/   Unit tests and mocks
```

View controllers only display data and forward user actions. View models hold the state and logic, and depend on the `CoinService` and `FavoritesStore` protocols, so tests can replace the network and storage with mocks.

## Run

Requires iOS 17 or later. Developed with Xcode 27.3.

1. Clone the repository and open `CryptoTracker.xcodeproj`.
2. Choose an iPhone simulator and press **Cmd+R**.
3. Press **Cmd+U** to run the tests.

No API key is needed. The public CoinGecko API limits how often it can be called, so the app may ask you to wait a minute after many refreshes.
