# Nova Wallet 💳

A modern **digital wallet & payments app** UI built with **Flutter**. Nova Wallet lets you manage multiple cards, send money to contacts, pay by scanning a QR code, receive money with your own QR, browse your transaction history and understand your spending with interactive charts.

It runs on mock data behind a repository interface, so a real backend can be plugged in without touching the UI.

![Nova Wallet screens](docs/screenshots/banner.png)

## ✨ Features

- **Swipeable card stack**: a deck of gradient cards. Swipe or tap the front card to send it to the back with a smooth tilt and fly-out animation.
- **Animated balance**: total balance counts up on load, with a show/hide toggle for privacy.
- **Send money flow**: pick a contact (search + recents) → enter an amount on a custom keypad → choose the card → confirm in a bottom sheet → animated success screen. Balances and history update instantly.
- **QR scan to pay**: live camera scanner (`mobile_scanner`) with a custom overlay, animated scan line and torch toggle. Scanning a Nova Wallet QR opens the payment with the amount pre-filled. A *Demo scan* button lets you try it on an emulator.
- **Receive with My QR**: generates your personal payment QR (`qr_flutter`), optionally with a requested amount.
- **Transaction history**: grouped by day with daily totals, live search and Income / Expenses filters. Tap any item for a details sheet.
- **Spending insights**: interactive donut chart by category, animated progress bars, a weekly bar chart (`fl_chart`) and a smart saving tip.
- **Polished dark theme** with Material 3, Hero transitions and haptic feedback.

## 📱 Screenshots

| Home | Activity | Insights | Weekly chart |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/01_home.png" width="200"> | <img src="docs/screenshots/03_activity.png" width="200"> | <img src="docs/screenshots/04_insights.png" width="200"> | <img src="docs/screenshots/04b_insights_week.png" width="200"> |

| Send money | Enter amount | Confirm | Success |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/05_send.png" width="200"> | <img src="docs/screenshots/06_amount.png" width="200"> | <img src="docs/screenshots/07_confirm.png" width="200"> | <img src="docs/screenshots/07b_success.png" width="200"> |

| Scan to pay | My QR |
|:---:|:---:|
| <img src="docs/screenshots/08_scan.png" width="200"> | <img src="docs/screenshots/09_my_qr.png" width="200"> |

## 🏗️ Architecture

The app uses a layered, feature-first structure with `provider` for state management:

```
lib/
├── core/
│   ├── theme/            # Colours and Material 3 theme
│   └── utils/            # Currency & date formatters
├── data/
│   ├── models/           # WalletCard, Transaction, Contact
│   ├── repositories/     # WalletRepository interface + MockWalletRepository
│   └── mock/             # Seed data
└── presentation/
    ├── state/            # WalletProvider (ChangeNotifier)
    ├── widgets/          # Shared widgets (transaction tile, avatar, ...)
    └── screens/
        ├── shell/        # Bottom navigation with docked scan button
        ├── home/         # Balance, card stack, quick actions
        ├── send/         # Contact picker → amount → success
        ├── qr/           # Scanner, My QR, QR payload format
        ├── transactions/ # History with search & filters
        └── insights/     # Charts and tips
```

- **Repository pattern**: the UI only depends on `WalletRepository`. Swap `MockWalletRepository` for an API-backed one in `main.dart`.
- **Single source of truth**: `WalletProvider` holds cards, transactions and contacts, and derives totals, category breakdowns and weekly spending.
- **QR format**: `novawallet://pay?to=@handle&amount=12.50`, encoded and parsed by `QrPayload`.

## 🧰 Tech stack

| Package | Used for |
|---|---|
| [provider](https://pub.dev/packages/provider) | State management |
| [fl_chart](https://pub.dev/packages/fl_chart) | Donut and bar charts |
| [mobile_scanner](https://pub.dev/packages/mobile_scanner) | Camera QR scanning |
| [qr_flutter](https://pub.dev/packages/qr_flutter) | QR code generation |
| [intl](https://pub.dev/packages/intl) | Currency and date formatting |

## 🚀 Getting started

```bash
git clone https://github.com/Zunairshaikh19/nova-wallet-flutter.git
cd nova-wallet-flutter
flutter pub get
flutter run
```

Requires Flutter 3.27+ (Dart 3.6+). Camera scanning needs a real device; on an emulator or the web use the **Demo scan** button.

Run the tests:

```bash
flutter test
```

## 🗺️ Roadmap

- Profile & settings screen
- Light theme toggle
- Biometric authentication before sending
- Real backend integration (Firebase / REST)

## 👤 Author

**Zunair Shaikh**: [GitHub @Zunairshaikh19](https://github.com/Zunairshaikh19)

## 📄 License

MIT. See [LICENSE](LICENSE).
