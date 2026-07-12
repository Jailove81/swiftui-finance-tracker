# FinanceTracker

<p align="center">
  <img src="docs/preview.svg" alt="swiftui-finance-tracker preview" width="820">
</p>

A simple money app for iPhone. Add your income and spending, sort it into categories, set monthly budgets, and see where your money goes on a clean dashboard. Built with Apple's newest tools (SwiftUI + SwiftData).

![Swift](https://img.shields.io/badge/Swift-5.10-orange.svg)
![Platform](https://img.shields.io/badge/iPhone-iOS%2017%2B-blue.svg)
![License](https://img.shields.io/badge/license-MIT-black.svg)

## What you can do

- See this month's **income, spending, and what's left** at a glance.
- View spending by category as a colourful chart.
- Set a **monthly budget** per category and get a warning when you go over.
- Add, edit, and swipe-to-delete transactions, grouped by day.
- Move between months to review past spending.

Your data stays on your phone — no account or sign-up needed.

## Screenshots

| Dashboard | Transactions | Budgets |
| :---: | :---: | :---: |
| _add screenshot_ | _add screenshot_ | _add screenshot_ |

## How to run it

This repo holds the app's **source code** (the Swift files). To run it on the iPhone Simulator, you wrap it in a small Xcode project once — about two minutes.

You need a Mac with **Xcode 15.4 or newer** (free on the Mac App Store).

1. **Download** this folder: green **Code** button → **Download ZIP**, then unzip. (Or `git clone` it.)
2. Open Xcode → **File → New → Project → iOS → App**. Name it **FinanceTracker**, interface **SwiftUI**. Save it anywhere.
3. In the new project, delete the two sample files Xcode created (`ContentView.swift` and `FinanceTrackerApp.swift`).
4. From the download, **drag the `FinanceTracker` folder** into your Xcode project (tick **Copy items if needed**).
5. Press **▶︎ Run** — the app opens in the Simulator. Some example categories are added automatically; tap **+** to add your own data.

Want to run the tests too? Add a test target and drag in the `FinanceTrackerTests` folder, then press **⌘U**.

Just want to read the code? It all lives in the `FinanceTracker` folder — start with `Features/Dashboard`.

## How it's built (for developers)

MVVM with a repository layer. Views stay thin; `@Observable` view models hold the screen state; repository protocols hide SwiftData so the logic can be tested without a database. The money and budget maths are pure functions with their own unit tests, plus one real in-memory SwiftData test.

```
FinanceTracker/
├── App/            # App entry + the three tabs
├── Core/
│   ├── Models/     # Transaction, Category, Budget
│   ├── Persistence/# Repositories (protocol + SwiftData)
│   ├── Budgeting/  # Budget maths (pure, tested)
│   └── Utilities/  # Money formatting
├── Features/       # Dashboard, Transactions, Budgets
└── DesignSystem/   # Colours + reusable views
FinanceTrackerTests/# Unit + SwiftData tests
```

## License

MIT — free to use. See [LICENSE](LICENSE).
