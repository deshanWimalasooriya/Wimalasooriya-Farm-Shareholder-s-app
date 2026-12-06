<div align="center">

<!-- Animated SVG Wave Header -->
<img src="https://capsule-render.vercel.app/api?type=waving&color=0:0B3D2E,50:198754,100:D4AF37&height=210&section=header&text=Wimalasooriya%20Investors&fontSize=42&fontColor=FFFFFF&fontAlignY=38&desc=Private%20Equity%20%26%20Shareholder%20Investor%20Portal&descSize=18&descAlignY=60&descColor=F8FAFC&animation=fadeIn" width="100%" alt="Wimalasooriya Investors Header Banner" />

<br />

<img src="assets/logo/Corporate_logo_design_for_farm_9c195630.jpg" width="112" alt="Wimalasooriya Farms Corporate Crest" />

<br /><br />

<!-- Animated Typing SVG Subtitle -->
<a href="https://github.com/Wimalasooriya-Farm-Shareholder-s-app">
  <img src="https://readme-typing-svg.demolab.com?font=Inter&weight=600&size=20&duration=3200&pause=1000&color=D4AF37&center=true&vCenter=true&width=720&lines=Real-Time+Shareholding+%26+Equity+Portal+for+Investors;Transparent+Monthly+Farm+Profit+%26+Dividend+Logs;Self-Service+Investor+Sign-Up+with+Live+Admin+Verification;Pvt+Ltd+Share+Requests%2C+Audit+Ledger+%26+Bank+Payout+Tracking" alt="Animated Feature Taglines" />
</a>

<br /><br />

<!-- Shields.io Badges -->
![Flutter](https://img.shields.io/badge/Flutter-Material%203-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%5E3.11.3-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%26%20Firestore-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![Android](https://img.shields.io/badge/Android-com.wimalasooriya.shareholder__app-3DDC84?style=for-the-badge&logo=android&logoColor=black)
![Release](https://img.shields.io/badge/Release-v1.0.1%2B2-D4AF37?style=for-the-badge)

</div>

---

## 1. Project Overview & 3-App Ecosystem

**Wimalasooriya Investors** (`wimalasooriya_shareholder`) gives **Wimalasooriya Farms (Pvt) Ltd** equity holders real-time visibility into their shareholding, company valuation splits, live unaudited farm operations, confirmed monthly profit logs, year-end dividend payout eligibility, and share subscription/exit requests—all synchronized on a single shared Firebase project governed by centralized `firestore.rules`.

| Application | Repository | Target Users | Core Responsibilities |
| --- | --- | --- | --- |
| **Shareholder App** *(This Repo)* | `Wimalasooriya-Farm-Shareholder-s-app` | Private Equity Investors & Directors | Self-service investor sign-up (`users/{uid}`), live pending verification gate, equity portfolio, monthly profit/dividend logs, share buy/exit requests, and dividend bank details |
| **Admin & Operations App** | `Wimalasooriya-Farm-Mobile-app` | Farm Directors, Admins & Staff | Farm operations, investor approval & equity assignment (`shareholders/{uid}`), monthly profit confirmation, dividend settlements, and master `firestore.rules` |
| **Customer App** | `Wimalasooriya-Farm-Customerx-app` | Wholesale & Retail Shop Buyers | Commercial shop egg ordering, GPS delivery pinning, loyalty tiers & My Egg Bag rewards |

---

## 2. Investor Onboarding & Live Unlock Workflow

New investors register directly from the Login Screen without triggering Firestore `PERMISSION_DENIED` errors. Registration writes **only** to `users/{uid}` (`role: "shareholder"`, `status: "pending"`) while `shareholders/{uid}` creation remains strictly Admin-only. Because `AuthWrapper` streams `shareholders/{uid}` in real time, the full 4-tab investor portal unlocks automatically the moment an Admin creates the shareholder record in `Wimalasooriya-Farm-Mobile-app`.

```mermaid
flowchart TD
    A["ShareholderLoginScreen: Tap Create Account"] --> B["ShareholderRegistrationScreen: Validate Form"]
    B --> C["FirebaseAuth.createUserWithEmailAndPassword + updateDisplayName"]
    C --> D["Firestore Write ONLY to users/uid: role=shareholder, status=pending"]
    D --> E["AuthWrapper Streams authStateChanges + users/uid + shareholders/uid"]
    E --> F{"shareholders/uid Exists or Admin?"}
    F -- "No (Non-Admin Pending)" --> G["PendingVerificationScreen: Welcome, Investor + Account Summary + Sign Out"]
    G -. "Admin Approves & Creates shareholders/uid in Admin App" .-> F
    F -- "Yes (Active Shareholder or Admin Preview)" --> H["ShareholderShell: Live 4-Tab Investor Portal"]
    H --> I["PortfolioTab: Shares, Equity %, LKR 5,000 Payout Rule, Farm Snapshot"]
    H --> J["DividendsTab: Monthly Profit Share Logs & Bank Settlements"]
    H --> K["RequestsTab: Buy More / Buy-Back & Share Audit Ledger"]
    H --> L["ProfileTab: Dividend Bank Account Details & Password Security"]
```

---

## 3. Core Features Breakdown (Verified Against `lib/screens/`)

- **Login, Password Reset & Investor Registration** ([`login_screen.dart`](lib/screens/login_screen.dart), [`register_screen.dart`](lib/screens/register_screen.dart))
  - `ShareholderLoginScreen` authenticates via Firebase Auth, validates investor/admin roles on `users/{uid}`, includes a **Forgot Password?** reset dialog (`sendPasswordResetEmail`), and links to `ShareholderRegistrationScreen`.
  - `ShareholderRegistrationScreen` validates **Full Name**, **Email Address**, **Phone Number**, **Password**, and **Confirm Password** with visibility toggles, `SafeArea` + `SingleChildScrollView` layout, loading state protection, and friendly `FirebaseAuthException` feedback—writing only to `users/{uid}`.
- **Real-Time Pending Verification Screen** ([`auth_wrapper.dart`](lib/screens/auth_wrapper.dart), [`pending_verification_screen.dart`](lib/screens/pending_verification_screen.dart))
  - `AuthWrapper` guards active sign-ups with `AuthWrapper.registrationInProgress`, blocks `revoked` / `deleted` users, enables **Director Preview Mode** (`isAdminPreview`) for admins, and routes unlinked shareholders cleanly to `PendingVerificationScreen` with their registered Name, Email, Phone, and **Sign Out** button.
- **Live Shareholding & Equity Overview** ([`portfolio_tab.dart`](lib/screens/portfolio_tab.dart), [`shareholder_shell.dart`](lib/screens/shareholder_shell.dart))
  - **Hero Equity Card:** Shows Shares Owned, Company Equity %, Capital Invested (`LKR`), Unpaid Dividend Balance, Total Paid Dividends, Lifetime Earned, and Share Certificate Number.
  - **Year-End Payout Eligibility (`LKR 5,000` Rule):** Tracks progress toward `minDividendPayoutLkr` from `farm_settings/equity`, highlighting rollover vs. payout readiness.
  - **Company Valuation & Operations Snapshot:** Displays Founder vs. Investor Pool split plus live unaudited counters (`activeHens`, `totalEggs`, `currentMonthRevenue`, `currentMonthExpenses`).
- **Monthly Profit Logs & Dividend Tracking** ([`dividends_tab.dart`](lib/screens/dividends_tab.dart))
  - Combines a 3-figure dividend summary (`Accumulated Unpaid`, `Total Paid Dividends`, `Lifetime Dividends Earned`), payout eligibility progress, confirmed monthly profit share logs (`shareholder_monthly_dividends`), and completed year-end bank settlement history (`dividend_settlements`).
- **Share Acquisition, Exit Requests & Audit History** ([`requests_tab.dart`](lib/screens/requests_tab.dart))
  - Modal bottom sheet lets shareholders submit **Request Additional Shares** (`buy_more`) or **Request Buy-Back / Exit** (`buyback_exit`) to `share_requests` with pool/holding checks and estimated LKR valuation, alongside request statuses and `share_transactions` audit records.
- **Profile, Dividend Bank Details & Remote Update Checks** ([`profile_tab.dart`](lib/screens/profile_tab.dart), [`shareholder_update_checker_service.dart`](lib/services/shareholder_update_checker_service.dart))
  - Displays shareholder identity & certificate info, lets shareholders update **Dividend Bank Account Details** (`bankName`, `bankBranch`, `accountNumber`, `accountHolderName`) in `shareholders/{uid}`, change password (`User.updatePassword`), sign out, and checks `farm_settings/main_settings` for optional/mandatory APK updates.

> **Codebase Note:** Direct in-app Support Chat (`support_chats`) is not yet implemented in `lib/screens/` or `lib/services/` of this repository; `PendingVerificationScreen` currently displays the investor's account summary, live activation notice, and **Sign Out** action.

---

## 4. Animated UI Walkthrough & Mobile Screens Gallery

> Add your screen recording and portrait screenshots into [`docs/media/`](docs/media/README.md) using the filenames below to populate this showcase.

<div align="center">

<p>
  <strong>End-to-End Investor Walkthrough</strong><br /><br />
  <img src="docs/media/shareholder_walkthrough.gif" width="280" alt="Wimalasooriya Investors Animated Walkthrough" /><br />
  <sub><code>docs/media/shareholder_walkthrough.gif</code></sub>
</p>

<br />

<table>
  <tr>
    <td align="center" width="225">
      <strong>Login &amp; Create Account</strong><br /><br />
      <img src="docs/media/login_register.png" width="210" alt="Login and Create Account Screen" /><br />
      <sub><code>docs/media/login_register.png</code></sub>
    </td>
    <td align="center" width="225">
      <strong>Pending Admin Verification</strong><br /><br />
      <img src="docs/media/pending_verification.png" width="210" alt="Pending Verification Screen" /><br />
      <sub><code>docs/media/pending_verification.png</code></sub>
    </td>
    <td align="center" width="225">
      <strong>Live Equity &amp; Dividends</strong><br /><br />
      <img src="docs/media/equity_dashboard.png" width="210" alt="Live Equity and Dividends Dashboard" /><br />
      <sub><code>docs/media/equity_dashboard.png</code></sub>
    </td>
    <td align="center" width="225">
      <strong>Share Requests &amp; Profile</strong><br /><br />
      <img src="docs/media/share_requests.png" width="210" alt="Share Requests and Profile Screen" /><br />
      <sub><code>docs/media/share_requests.png</code></sub>
    </td>
  </tr>
</table>

</div>

---

## 5. Firestore Collections & Security Boundaries

Reference rules in [`firestore.rules.recommended`](firestore.rules.recommended) isolate shareholder data from raw operational collections (`orders`, `customers`, `financial_ledger`) and keep equity mutations strictly Admin-only:

| Collection / Document | Read Access (Client) | Write Boundary (Client vs. Admin) | Purpose in Shareholder App |
| --- | --- | --- | --- |
| `users/{uid}` | Signed-in owner (`uid`) & Admin | **Client creates own doc on Sign-Up** (`role: 'shareholder'`, `status: 'pending'`); Admin manages updates/deletes | Role verification, `revoked`/`deleted` gating, and applicant contact info |
| `shareholders/{uid}` | Verified Shareholder (`uid`) & Admin | **Client may update ONLY bank transfer fields** (`bankName`, `bankBranch`, `accountNumber`, `accountHolderName`, `updatedAt`); create/delete & share counts are **Admin-only** | Live share count, certificate no., dividend balances & bank details |
| `share_requests/{id}` | Own requests (`shareholderUid == uid`) | **Client creates pending requests** (`status: 'pending'`, `requestedShares > 0`); approve/reject is **Admin-only** | Additional share subscription & buy-back/exit requests |
| `share_transactions/{id}` | Own transactions (`shareholderUid == uid`) | **Admin-only** | Immutable personal `issue` / `buyback` share audit ledger |
| `monthly_profit_logs/{monthKey}` | Confirmed logs (`status == 'confirmed'`) | **Admin-only** | Confirmed monthly farm revenue, expenses & profit snapshots |
| `shareholder_monthly_dividends/{id}` | Own dividends (`shareholderUid == uid`) | **Admin-only** | Per-month proportional dividend credits & paid status |
| `dividend_settlements/{id}` | Own settlements (`shareholderUid == uid`) | **Admin-only** | Year-end bank transfer settlement records & references |
| `dividend_cycles` & `dividend_payouts` | Cycle metadata / own payouts | **Admin-only** | Legacy dividend cycle & payout streams in `ShareholderService` |
| `farm_settings/equity` & `main_settings` | Shareholders / Signed-in users | **Admin-only** | Equity pool config (`minDividendPayoutLkr`) & remote APK updates |
| `farm_metrics/shareholder_summary` & `inventory` | Shareholders / Signed-in users | **Admin-only** | Live unaudited hens, available eggs, monthly est. revenue & expenses |

---

## 6. Tech Stack, Directory Tree & Release Build Guide

### Verified Packages (`pubspec.yaml`)

| Package | Version | Role |
| --- | --- | --- |
| `flutter` | SDK (`Dart ^3.11.3`) | Cross-platform UI framework (`ThemeMode.dark`) |
| `firebase_core` | `^5.1.0` | Firebase initialization (`DefaultFirebaseOptions`) |
| `firebase_auth` | `^7.0.1` | Authentication, account creation, display name & password flows |
| `cloud_firestore` | `^7.1.0` | Real-time Firestore streams and bank/request mutations |
| `google_fonts` | `^8.2.1` | `Inter` typography in `AppTheme` |
| `intl` | `^0.20.3` | `LKR` currency, integer, and date formatting |
| `package_info_plus` | `^8.1.2` | Installed version/build inspection for updates & footer |
| `url_launcher` | `^6.3.1` | Launching external HTTPS APK update URLs |
| `shared_preferences` | `^2.5.6` | Local preferences storage dependency |
| `cupertino_icons` | `^1.0.8` | Cupertino icon set |
| `flutter_lints` *(dev)* | `^6.0.0` | Static lint rules (`analysis_options.yaml`) |

### Directory Structure

```text
Wimalasooriya-Farm-Shareholder-s-app/
├── android/
│   ├── app/
│   │   ├── build.gradle.kts                    # applicationId: com.wimalasooriya.shareholder_app (Java 17)
│   │   ├── google-services.json                # Firebase Android configuration
│   │   └── src/main/AndroidManifest.xml        # App label: "Wimalasooriya Investors"
│   └── build.gradle.kts
├── assets/
│   └── logo/
│       └── Corporate_logo_design_for_farm_9c195630.jpg
├── docs/
│   └── media/
│       └── README.md                           # Media guide for screenshots & walkthrough GIF
├── lib/
│   ├── core/
│   │   ├── constants/app_assets.dart           # Logo asset path constant
│   │   └── theme/
│   │       ├── app_colors.dart                 # Dark navy & gold corporate color tokens
│   │       └── app_theme.dart                  # Material 3 dark & light themes
│   ├── models/
│   │   └── shareholder_models.dart             # EquityConfig, ShareholderProfile, ShareRequest, etc.
│   ├── screens/
│   │   ├── auth_wrapper.dart                   # Auth + users/{uid} + shareholders/{uid} real-time gate
│   │   ├── login_screen.dart                   # Login, forgot password & Create Account link
│   │   ├── register_screen.dart                # ShareholderRegistrationScreen (writes users/{uid} only)
│   │   ├── pending_verification_screen.dart    # PendingVerificationScreen + Sign Out
│   │   ├── shareholder_shell.dart              # 4-tab NavigationBar shell + update check
│   │   ├── portfolio_tab.dart                  # Equity card, LKR 5,000 eligibility & farm snapshot
│   │   ├── dividends_tab.dart                  # Monthly profit logs & bank settlement history
│   │   ├── requests_tab.dart                   # Share subscription/exit modal & audit history
│   │   └── profile_tab.dart                    # Identity, bank details, password & sign out
│   ├── services/
│   │   ├── shareholder_service.dart            # Firestore streams, share requests & bank details API
│   │   └── shareholder_update_checker_service.dart # Remote APK update prompt via farm_settings
│   ├── utils/
│   │   └── app_snackbar.dart                   # Floating success/error/info snackbar helper
│   ├── firebase_options.dart                   # FlutterFire options
│   └── main.dart                               # Entry point (WimalasooriyaInvestorsApp)
├── test/
│   └── shareholder_update_checker_test.dart
├── firestore.rules.recommended
└── pubspec.yaml
```

*(Note: `lib/widgets/` is not present in this project; reusable UI sections live within the screen and core modules above.)*

### Setup, Analysis & Release APK Build (PowerShell)

Ensure `android/app/google-services.json`, `lib/firebase_options.dart`, and *(for release signing)* `android/key.properties` are configured before building:

```powershell
# 1. Clone the repository
git clone https://github.com/<your-org>/Wimalasooriya-Farm-Shareholder-s-app.git
cd Wimalasooriya-Farm-Shareholder-s-app

# 2. Install packages
flutter pub get

# 3. Run static analysis & unit tests
flutter analyze --no-pub
flutter test --no-pub

# 4. Run on a connected device or emulator
flutter run

# 5. Build a universal release APK
flutter build apk --release
```

Output APK path: `build\app\outputs\flutter-apk\app-release.apk`

---

<div align="center">

<!-- Animated SVG Wave Footer -->
<img src="https://capsule-render.vercel.app/api?type=waving&color=0:D4AF37,50:198754,100:0B3D2E&height=120&section=footer&text=Wimalasooriya%20Farms%20(Pvt)%20Ltd&fontSize=20&fontColor=FFFFFF&fontAlignY=70" width="100%" alt="Wimalasooriya Farms Footer Banner" />

</div>
