<div align="center">

<!-- Animated SVG Wave Header -->
<img src="https://capsule-render.vercel.app/api?type=waving&color=0:0F5132,50:198754,100:D4AF37&height=210&section=header&text=Wimalasooriya%20Investors&fontSize=42&fontColor=FFFFFF&fontAlignY=38&desc=Private%20Equity%20%26%20Shareholder%20Investor%20Portal&descSize=18&descAlignY=60&descColor=F8FAFC&animation=fadeIn" width="100%" alt="Wimalasooriya Investors Header Banner" />

<br />

<img src="assets/logo/Corporate_logo_design_for_farm_9c195630.jpg" width="112" alt="Wimalasooriya Farms Corporate Crest" style="border-radius: 50%;" />

<br /><br />

<!-- Animated Typing SVG Subtitle -->
<a href="https://github.com/Wimalasooriya-Farm-Shareholder-s-app">
  <img src="https://readme-typing-svg.demolab.com?font=Inter&weight=600&size=20&duration=3200&pause=1000&color=D4AF37&center=true&vCenter=true&width=680&lines=Real-Time+Shareholding+%26+Equity+Portal;Transparent+Monthly+Farm+Profit+%26+Dividend+Logs;Pvt+Ltd+Governance%2C+Audit+Ledger+%26+Share+Requests" alt="Animated Feature Banner" />
</a>

<br /><br />

<!-- Tech & Release Badges -->
![Flutter](https://img.shields.io/badge/Flutter-Material%203-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%5E3.11.3-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%26%20Firestore-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![Android](https://img.shields.io/badge/Android-com.wimalasooriya.shareholder__app-3DDC84?style=for-the-badge&logo=android&logoColor=black)
![Release](https://img.shields.io/badge/Release-v1.0.1%2B2-D4AF37?style=for-the-badge)

</div>

---

## Executive Overview

**Wimalasooriya Investors** (`wimalasooriya_shareholder`) is the dedicated mobile investor portal for **Wimalasooriya Farms (Pvt) Ltd** shareholders. Built with Flutter and backed by Cloud Firestore & Firebase Authentication, it gives registered equity holders real-time visibility into share ownership, company valuation splits, unaudited live farm operations, confirmed monthly profit logs, year-end dividend payout eligibility, share subscription/exit requests, and dividend settlement bank details—while strictly enforcing Pvt Ltd governance boundaries via Firestore Security Rules.

### 3-App Ecosystem Architecture

Wimalasooriya Farms runs three purpose-built Flutter applications connected to a single unified Firebase project and governed by centralized `firestore.rules`:

| Application | Repository | Target Audience | Primary Responsibilities |
| --- | --- | --- | --- |
| **Shareholder App** *(this repo)* | `Wimalasooriya-Farm-Shareholder-s-app` | Private Equity Investors & Directors | Self-registration (`users/{uid}`), pending verification gate, live equity portfolio, confirmed monthly dividends, year-end payout tracking, share buy/exit requests, and bank details management |
| **Admin & Operations App** | `Wimalasooriya-Farm-Mobile-app` | Farm Directors, Admins & Staff | Poultry inventory, sales & expense ledger, confirming monthly profits, issuing/buying back shares (`shareholders/{uid}`), settling year-end dividends, and publishing app updates |
| **Commercial Customer App** | `Wimalasooriya-Farm-Customerx-app` | Wholesale & Retail Buyers | Commercial egg ordering, GPS shop pinning, order tracking, loyalty tiers & egg bag claims, and farm support |

---

## Investor Onboarding & Verification Architecture

New investors can self-register directly from the Login Screen. To preserve strict Pvt Ltd equity compliance, the client app **only** writes the applicant's identity record to `users/{uid}` (`role: 'shareholder'`, `status: 'pending'`) and **never** writes to `shareholders/{uid}`. Once an Administrator issues shares and creates `shareholders/{uid}` in the Admin App, the real-time `StreamBuilder` in `AuthWrapper` automatically unlocks the full portal without requiring sign-out or app restart.

```mermaid
flowchart TD
    A["ShareholderLoginScreen: Tap Create Account"] --> B["ShareholderRegistrationScreen: Form Validation"]
    B --> C["FirebaseAuth createUserWithEmailAndPassword + updateDisplayName"]
    C --> D["Firestore write ONLY to users/uid: role=shareholder, status=pending"]
    D --> E["AuthWrapper streams authStateChanges + users/uid + shareholders/uid"]
    E --> F{"shareholders/uid exists or Admin?"}
    F -- "No (Non-Admin Pending)" --> G["PendingVerificationScreen: Welcome, Investor + Sign Out"]
    G -. "Admin creates shareholders/uid in Admin App" .-> F
    F -- "Yes (Active Shareholder or Admin Preview)" --> H["ShareholderShell: 4-Tab Live Investor Portal"]
    H --> I["PortfolioTab: Equity, LKR 5,000 Payout Rule, Farm Snapshot"]
    H --> J["DividendsTab: Monthly Profit Logs & Bank Settlements"]
    H --> K["RequestsTab: Buy More / Buy-Back & Share Audit Ledger"]
    H --> L["ProfileTab: Bank Transfer Details & Password Security"]
```

---

## Core Features Breakdown (Verified Against `lib/screens/`)

Every feature below corresponds directly to the implemented screens and services in this repository:

- **Sign-In, Password Reset & Investor Registration** ([`login_screen.dart`](lib/screens/login_screen.dart), [`register_screen.dart`](lib/screens/register_screen.dart))
  - `ShareholderLoginScreen` validates email/password credentials, checks `users/{uid}` role (`shareholder`, `investor`, or `admin`), and provides a **Forgot Password?** modal using `FirebaseAuth.sendPasswordResetEmail`.
  - `ShareholderRegistrationScreen` provides validated **Full Name**, **Email Address**, **Phone Number** (Sri Lanka / international numeric validation), **Password**, and **Confirm Password** fields with visibility toggles, `SafeArea` + `SingleChildScrollView` responsiveness, and `FirebaseAuthException` feedback.
- **Real-Time Auth & Pending Verification Gate** ([`auth_wrapper.dart`](lib/screens/auth_wrapper.dart), [`pending_verification_screen.dart`](lib/screens/pending_verification_screen.dart))
  - `AuthWrapper` monitors `authStateChanges()`, `users/{uid}`, and `shareholders/{uid}` in real time, blocks `revoked` or `deleted` accounts, supports **Director Preview Mode** (`isAdminPreview`) for admins, and protects active registrations with `AuthWrapper.registrationInProgress`.
  - Newly registered investors without a `shareholders/{uid}` record yet are routed cleanly to `PendingVerificationScreen`, displaying their registered Name, Email, Phone, and **Sign Out** option while listening for automatic activation.
- **Live Equity & Operations Portfolio** ([`portfolio_tab.dart`](lib/screens/portfolio_tab.dart), [`shareholder_shell.dart`](lib/screens/shareholder_shell.dart))
  - **Hero Equity Card:** Displays Shareholder Name, Share Certificate Number, Shares Owned, Company Equity %, Capital Invested (LKR), Unpaid Dividend Balance, Total Paid Dividends, and Lifetime Earned Dividends.
  - **Year-End Payout Eligibility Card:** Visual progress bar tracking the configurable minimum payout threshold (default `LKR 5,000` from `farm_settings/equity`) with automatic rollover notice below threshold.
  - **Company Valuation & Equity Split:** Live visual split between Founder equity and the Investor Pool allocation (`allocatedInvestorShares / investorPoolLimit`).
  - **Live Farm Operations Snapshot:** Real-time unaudited operational counters (`activeHens`, `totalEggs` from `farm_metrics/inventory` & `farm_metrics/shareholder_summary`, plus current month estimated revenue and expenses).
- **Monthly Profit Logs & Bank Settlements** ([`dividends_tab.dart`](lib/screens/dividends_tab.dart))
  - Displays the 3-figure dividend summary (`Accumulated Unpaid`, `Total Paid Dividends`, `Lifetime Dividends Earned`), year-end payout eligibility status, confirmed monthly profit share logs (`shareholder_monthly_dividends`), and completed bank transfer settlement history (`dividend_settlements`).
- **Share Subscriptions, Exits & Personal Audit Ledger** ([`requests_tab.dart`](lib/screens/requests_tab.dart))
  - Bottom-sheet modal to submit **Request Additional Shares** (`buy_more`) or **Request Buy-Back / Exit** (`buyback_exit`) directly to `share_requests` with pool/holding bounds validation and estimated LKR valuation.
  - Displays submitted request statuses (`pending`, `approved`, `rejected`, Board response notes) and immutable personal share issuance/redemption history (`share_transactions`).
- **Identity, Dividend Bank Details, Password & Remote Updates** ([`profile_tab.dart`](lib/screens/profile_tab.dart), [`shareholder_update_checker_service.dart`](lib/services/shareholder_update_checker_service.dart))
  - `ProfileTab` displays read-only identity & certificate metadata, allows editing **Dividend Bank Account Details** (`bankName`, `bankBranch`, `accountNumber`, `accountHolderName`) on `shareholders/{uid}`, supports in-app **Change Password** (`User.updatePassword`), **Sign Out**, and app version display.
  - `ShareholderUpdateCheckerService` checks `farm_settings/main_settings` on startup (non-web) for optional or mandatory APK updates via HTTPS links.

> **Scope Note:** Direct in-app Support Chat (`support_chats`) is **not** implemented in this repository's `lib/screens/` or `lib/services/` yet; investors currently coordinate onboarding and support directly with Farm Management outside the app.

---

## Animated UI Walkthrough & Mobile Screenshots Gallery

> Place recorded GIFs and screenshots in [`docs/media/`](docs/media/README.md) using the filenames below to populate the mobile showcase grid.

<div align="center">

<table>
  <tr>
    <td align="center" width="250">
      <strong>App Walkthrough</strong><br /><br />
      <img src="docs/media/shareholder_walkthrough.gif" width="240" alt="Wimalasooriya Investors Walkthrough GIF" /><br />
      <sub><code>docs/media/shareholder_walkthrough.gif</code></sub>
    </td>
    <td align="center" width="250">
      <strong>Login &amp; Create Account</strong><br /><br />
      <img src="docs/media/login_register.png" width="240" alt="Login and Shareholder Registration Screen" /><br />
      <sub><code>docs/media/login_register.png</code></sub>
    </td>
    <td align="center" width="250">
      <strong>Pending Verification</strong><br /><br />
      <img src="docs/media/pending_verification.png" width="240" alt="Pending Admin Verification Screen" /><br />
      <sub><code>docs/media/pending_verification.png</code></sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="250">
      <strong>Portfolio &amp; Dividends</strong><br /><br />
      <img src="docs/media/equity_dashboard.png" width="240" alt="Live Equity and Dividends Dashboard" /><br />
      <sub><code>docs/media/equity_dashboard.png</code></sub>
    </td>
    <td align="center" width="250">
      <strong>Share Requests &amp; Profile</strong><br /><br />
      <img src="docs/media/share_requests.png" width="240" alt="Share Requests and Profile Bank Settings" /><br />
      <sub><code>docs/media/share_requests.png</code></sub>
    </td>
    <td align="center" width="250">
      <strong>Corporate Brand Crest</strong><br /><br />
      <img src="assets/logo/Corporate_logo_design_for_farm_9c195630.jpg" width="240" alt="Wimalasooriya Farms Logo" /><br />
      <sub><code>assets/logo/Corporate_logo_design_for_farm_9c195630.jpg</code></sub>
    </td>
  </tr>
</table>

</div>

---

## Tech Stack & Dependencies (from `pubspec.yaml`)

| Package | Version Constraint | Purpose in App |
| --- | --- | --- |
| `flutter` | SDK (`Dart ^3.11.3`) | Cross-platform Material 3 UI framework (`ThemeMode.dark`) |
| `firebase_core` | `^5.1.0` | Firebase initialization via `DefaultFirebaseOptions` |
| `firebase_auth` | `^7.0.1` | Investor sign-in, sign-up, display name updates, password reset & change |
| `cloud_firestore` | `^7.1.0` | Real-time Firestore `StreamBuilder` feeds and atomic client mutations |
| `google_fonts` | `^8.2.1` | `Inter` typography across dark & light theme definitions |
| `intl` | `^0.20.3` | `LKR` currency, integer, and date formatting |
| `package_info_plus` | `^8.1.2` | Runtime app version & build number checks for updates & profile footer |
| `url_launcher` | `^6.3.1` | Launching external HTTPS APK release URLs during remote updates |
| `shared_preferences` | `^2.5.6` | Local preference storage dependency |
| `cupertino_icons` | `^1.0.8` | Standard iOS/Cupertino icon support |
| `flutter_lints` *(dev)* | `^6.0.0` | Static analysis rules enforced via `analysis_options.yaml` |

---

## Firestore Data Model & Security Boundaries

Security rules in [`firestore.rules.recommended`](firestore.rules.recommended) enforce strict isolation between shareholder data and operational farm ledgers (`orders`, `customers`, `financial_ledger`).

| Collection / Document | Client Read | Client Write Boundary | Admin Responsibility |
| --- | --- | --- | --- |
| `users/{uid}` | Own doc (`request.auth.uid == uid`) | **Create own profile on Sign-Up** (`uid`, `name`, `fullName`, `email`, `phone`, `role: 'shareholder'`, `status: 'pending'`, `createdAt`) | Role promotion, account suspension (`revoked` / `deleted`), user management |
| `shareholders/{uid}` | Own doc (`isShareholder() && uid`) | **Update bank fields ONLY** (`bankName`, `bankBranch`, `accountNumber`, `accountHolderName`, `updatedAt`) — **never created on client** | Create/delete profile, issue/exit shares, maintain dividend balances |
| `share_requests/{id}` | Own requests (`shareholderUid == uid`) | **Create pending request** (`status == 'pending'`, `requestedShares > 0`, `shareholderUid == uid`) | Approve/reject requests & add `adminResponseNote` |
| `farm_settings/equity` | Shareholders & Admins | **None (Admin-only)** | Configure valuation, share price, investor pool %, min payout (`LKR 5,000`) |
| `farm_settings/main_settings` | Signed-in users | **None (Admin-only)** | Publish `latestShareholderVersion`, `shareholderUpdateUrl`, `forceShareholderUpdate` |
| `farm_metrics/shareholder_summary` & `inventory` | Shareholders & Admins / Signed-in | **None (Admin-only)** | Sync live hen count, egg inventory, estimated monthly revenue/expenses |
| `monthly_profit_logs/{monthKey}` | Confirmed logs (`status == 'confirmed'`) | **None (Admin-only)** | Confirm monthly profit figures and audit snapshots |
| `shareholder_monthly_dividends/{id}` | Own records (`shareholderUid == uid`) | **None (Admin-only)** | Credit monthly per-shareholder dividend calculations |
| `dividend_settlements/{id}` | Own settlements (`shareholderUid == uid`) | **None (Admin-only)** | Record year-end bank transfer settlements and payment references |
| `share_transactions/{id}` | Own ledger (`shareholderUid == uid`) | **None (Admin-only)** | Append immutable `issue` / `buyback` share audit records |
| `dividend_cycles` & `dividend_payouts` | Own payouts / cycle metadata | **None (Admin-only)** | Legacy cycle & payout streams supported in `ShareholderService` |

---

## Project Structure

```text
Wimalasooriya-Farm-Shareholder-s-app/
├── android/
│   ├── app/
│   │   ├── build.gradle.kts              # applicationId: com.wimalasooriya.shareholder_app (Java 17)
│   │   ├── google-services.json          # Firebase Android config
│   │   └── src/main/
│   │       ├── AndroidManifest.xml       # App label: "Wimalasooriya Investors"
│   │       └── kotlin/.../MainActivity.kt
│   ├── build.gradle.kts
│   └── settings.gradle.kts
├── assets/
│   └── logo/
│       └── Corporate_logo_design_for_farm_9c195630.jpg
├── docs/
│   └── media/
│       └── README.md                     # Screenshot & GIF naming guide
├── lib/
│   ├── core/
│   │   ├── constants/app_assets.dart     # Corporate logo asset constant
│   │   └── theme/
│   │       ├── app_colors.dart           # Navy (#071229 / #0B1B3D) & Gold (#E5B842 / #D4AF37) palette
│   │       └── app_theme.dart            # Dark & light Material 3 ThemeData
│   ├── models/
│   │   └── shareholder_models.dart       # EquityConfig, ShareholderProfile, FarmOperationalSummary,
│   │                                     # ShareTransaction, MonthlyProfitLog, ShareholderMonthlyDividend,
│   │                                     # DividendSettlement, DividendCycle, DividendPayout, ShareRequest
│   ├── screens/
│   │   ├── auth_wrapper.dart             # Real-time auth + role + pending shareholder gate
│   │   ├── login_screen.dart             # Sign-in, password reset & Create Account link
│   │   ├── register_screen.dart          # Self-service investor sign-up (writes users/{uid} only)
│   │   ├── pending_verification_screen.dart # Account Pending Verification screen + Sign Out
│   │   ├── shareholder_shell.dart        # 4-tab NavigationBar shell + update checker trigger
│   │   ├── portfolio_tab.dart            # Equity card, LKR 5,000 eligibility, farm snapshot
│   │   ├── dividends_tab.dart            # Monthly profit share logs & bank settlement history
│   │   ├── requests_tab.dart             # Buy More / Buy-Back requests & share audit history
│   │   └── profile_tab.dart              # Identity, editable bank details, password change, sign out
│   ├── services/
│   │   ├── shareholder_service.dart      # Firestore streams, share requests & bank update service
│   │   └── shareholder_update_checker_service.dart # Remote APK version check via farm_settings
│   ├── utils/
│   │   └── app_snackbar.dart             # Styled floating success, error & info snackbars
│   ├── firebase_options.dart             # Generated FlutterFire options
│   └── main.dart                         # App entry point (WimalasooriyaInvestorsApp)
├── test/
│   └── shareholder_update_checker_test.dart
├── firestore.rules.recommended           # Reference Firestore security rules
└── pubspec.yaml                          # Dependencies & version (1.0.1+2)
```

---

## Local Setup & Release Build (Windows PowerShell)

### Prerequisites
- **Flutter SDK** (with Dart `^3.11.3`)
- **Java 17** & Android SDK (configured in `android/app/build.gradle.kts`)
- Valid `android/app/google-services.json` and `lib/firebase_options.dart`
- *(For signed releases)* `android/key.properties` referencing your release keystore (otherwise Gradle falls back to `debug` signing as configured in `android/app/build.gradle.kts`)

### Run & Build Commands

```powershell
# 1. Clone the repository
git clone https://github.com/<your-org>/Wimalasooriya-Farm-Shareholder-s-app.git
cd Wimalasooriya-Farm-Shareholder-s-app

# 2. Install Flutter packages
flutter pub get

# 3. Verify static analysis & unit tests
flutter analyze --no-pub
flutter test --no-pub

# 4. Run on a connected Android device or emulator
flutter run

# 5. Build a universal release APK
flutter build apk --release
```

The compiled release APK will be output to:
`build\app\outputs\flutter-apk\app-release.apk`

---

<div align="center">

<!-- Animated SVG Wave Footer -->
<img src="https://capsule-render.vercel.app/api?type=waving&color=0:D4AF37,50:198754,100:0F5132&height=120&section=footer&text=Wimalasooriya%20Farms%20(Pvt)%20Ltd&fontSize=20&fontColor=FFFFFF&fontAlignY=70" width="100%" alt="Wimalasooriya Farms Footer Banner" />

</div>
