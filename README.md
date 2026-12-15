# Banking App 


## 📱 App Screenshots
### 1. Splash
![Splash](Screenshots/Splash.png)

### 2. Login
![Budget](Screenshots/Login.png)

### 3. Home
![Home](Screenshots/Home.png)

### 4. Payments
![Payments](Screenshots/Payments.png)

### 5. Cards
![Cards](Screenshots/Cards.png)

### 6. Profile
![Profile](Screenshots/Profile.png)


A small iOS banking demo built with **SwiftUI**, **MVVM** and **async/await**.
Mock login, a home dashboard with pull-to-refresh, account details and a profile tab.

> Demo only: mock authentication + sample accounts. Not a real banking service.

## Tech used
| What | Used for |
|---|---|
| SwiftUI | All screens (NavigationStack, TabView, ScrollView, List) |
| MVVM | `LoginViewModel`, `HomeViewModel` keep logic out of views |
| async/await + URLSession | Fetching customer data from the API |
| `.refreshable` | Pull-to-refresh on Home |
| `@AppStorage` | Remembers login state (`isAuthenticated`) |
| Protocols (`UserServicing`, `AuthServicing`) | Easy to mock in tests |
| XCTest / XCUITest | Unit tests + UI tests |

## Screens and functionality
| Screen | File | What it does |
|---|---|---|
| Splash | `SplashView` | Shows the app logo for 2 seconds on launch |
| Login | `LoginView` + `LoginViewModel` | Validates username/password and shows an error message |
| Home | `HomeView` + `HomeViewModel` | Shows customer name/username/email, account cards, pull-to-refresh and a "Try Again" button on failure |
| Account Details | `AccountDetailView` | Shows account type, masked number and balance |
| Payments / Cards | `PlaceholderView` | "Coming soon" placeholder tabs |
| Profile | `ProfileView` | Shows customer details and Log Out |

**Demo login:** `testuser` / `Password123`

## Services and models
- `AuthService.swift` - `MockAuthService`: local credential check (no server).
- `UserService.swift` - GET `https://jsonplaceholder.typicode.com/users`, returns the first user as the customer. Handles HTTP status errors and empty data.
- `Customer` - id, name, username, email (decoded from the API).
- `BankAccount` - sample accounts (Current, Savings, Credit Card).
- `AppSession.swift` - session helper (currently not used; the app uses `@AppStorage`).

## App flow
`Splash (2s)` -> `Login` -> `Tab bar: Home | Payments | Cards | Profile`

## Home state handling (`HomeViewModel`)
`idle` -> `loading` -> `loaded(Customer)` or `failed(message)`
- Pull-to-refresh keeps the current data visible (no spinner swap).
- The request runs in its own Task, so SwiftUI cannot cancel it.
- Cancelled requests (-999) do not show the error message.

## Tests
- **Unit:** `AuthServiceTests` (login rules), `HomeViewModelTests` (load, refresh, failure, retry, cancel).
- **UI:** `Banking_AppUITests` (login screen controls, invalid login error, valid login opens Home).
- Run in Xcode: `Cmd + U`. More details in `README_TESTING.md`.



