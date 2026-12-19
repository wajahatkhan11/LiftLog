<p align="center">
  <img src="docs/liftlog_cover.png" alt="LiftLog — Train Smarter. Track Everything." width="100%" />
</p>

# LiftLog — Train Smarter. Track Everything.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.11+-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Node.js](https://img.shields.io/badge/Node.js-24+-339933?logo=node.js&logoColor=white)](https://nodejs.org)
[![Express.js](https://img.shields.io/badge/Express.js-4.21-000000?logo=express&logoColor=white)](https://expressjs.com)
[![MongoDB](https://img.shields.io/badge/MongoDB-Native%20Driver%206.x-47A248?logo=mongodb&logoColor=white)](https://www.mongodb.com)
[![Auth](https://img.shields.io/badge/Auth-JWT%20%2B%20bcrypt-A3E635?style=flat&labelColor=171C25)](https://jwt.io)

> **LiftLog — Train Smarter. Track Everything.**
> A full-stack fitness, workout & nutrition tracker featuring secure authentication, real food search, live barcode/QR scanning, calorie & macro tracking, workout analytics, and a reusable SDK-friendly architecture.

---

## Table of Contents

1. [Project Introduction](#1-project-introduction)
2. [Project Objectives](#2-project-objectives)
3. [Technology Stack](#3-technology-stack)
4. [Key Features](#4-key-features)
5. [Authentication & Security](#5-authentication--security)
6. [Nutrition Tracking](#6-nutrition-tracking)
7. [Food Product Search](#7-food-product-search)
8. [Barcode & QR Code Scanning](#8-barcode--qr-code-scanning)
9. [Workout Management](#9-workout-management)
10. [Exercise Library](#10-exercise-library)
11. [Personal Records](#11-personal-records)
12. [Body Progress Tracking](#12-body-progress-tracking)
13. [Dashboard & Analytics](#13-dashboard--analytics)
14. [Budget Meal Planner & GymStore](#14-budget-meal-planner--gymstore)
15. [SDK-Friendly Architecture](#15-sdk-friendly-architecture)
16. [MongoDB Database Design](#16-mongodb-database-design)
17. [Project Folder Structure](#17-project-folder-structure)
18. [API Documentation](#18-api-documentation)
19. [Installation Instructions](#19-installation-instructions)
20. [Environment Variable Configuration](#20-environment-variable-configuration)
21. [Running Frontend & Backend](#21-running-frontend--backend)
22. [Screenshots](#22-screenshots)
23. [Future Improvements](#23-future-improvements)
24. [Developer Information](#24-developer-information)

---

## 1. Project Introduction

**LiftLog** is a full-stack cross-platform fitness, workout, and nutrition tracking application engineered with **Flutter** (Android, Web, Desktop), **Node.js / Express**, and **MongoDB**. It brings together strength training logs, automatic Personal Record tracking, body progress charts, daily calorie/macro logging, packaged food search, and camera-based barcode/QR scanning in a clean, commercial-grade interface with full **Light & Dark Mode** support.

---

## 2. Project Objectives

- Build a real-world, production-structured fitness tracker backed by **MongoDB** using advanced schema design, indexing, and aggregation pipelines.
- Enforce real-world backend security using **bcrypt** password hashing, **JWT** authentication, token revocation on logout, rate limiting, and per-user data isolation.
- Provide practical daily nutrition tracking with real packaged/restaurant/staple food search and live barcode/QR scanning with **Open Food Facts** integration.
- Structure both backend (`/api/v1/*`) and frontend (`liftlog_sdk.dart`) cleanly so core logic, services, and UI widgets can be reused as an SDK in future applications.

---

## 3. Technology Stack

| Layer | Technologies Used |
|---|---|
| **Frontend** | Flutter, Dart 3.11+, Material 3, `http`, `fl_chart`, `intl`, `shared_preferences`, `mobile_scanner` |
| **Backend** | Node.js, Express.js (`4.21`), Official MongoDB Node.js Driver (`mongodb` `6.13`), `bcryptjs`, `jsonwebtoken`, `express-rate-limit`, `cors`, `dotenv` |
| **Database** | MongoDB (`liftlog_db`), MongoDB Shell (`mongosh`), MongoDB Compass compatible |
| **External API** | Open Food Facts API v2 (barcode lookup fallback) |

---

## 4. Key Features

- Branded **Splash Screen**, interactive **4-step App Tutorial / Demo**, and guided **Profile Setup** for new users (age, height, weight, gender, activity level, fitness goal start empty rather than pre-filled).
- Full **Light Mode & Dark Mode** toggle (persisted across restarts) with LiftLog branding (**Lime Green `#A3E635`** & **Dark Charcoal `#171C25`**).
- Responsive 5-tab navigation (**Home, Workouts, Nutrition, Progress, Profile**) using `NavigationBar` on mobile and `NavigationRail` on tablet/desktop, plus a **Side Navigation Drawer** for **Exercise Library**, **GymStore**, and **App Tutorial**.
- Configurable **Server URL** switcher on Login, Sign Up, and Profile screens for testing across local web, Android emulators, and physical phones over Wi-Fi/USB.

---

## 5. Authentication & Security

- **Sign Up & Sign In:** Live client-side and server-side validation (name format, email format, no spaces, password strength checklist: minimum 8 characters, letter, number, confirm match) with show/hide password toggles.
- **Password Hashing:** Passwords are hashed using `bcryptjs` (10 salt rounds) before saving to MongoDB (`passwordHash`). Plain-text passwords are never stored, logged, or returned in API responses.
- **JWT Sessions & Logout:** Signed JWTs (`JWT_SECRET` from `.env`) authenticate protected `/api/v1/*` routes via `Authorization: Bearer <token>`. Logging out adds the token to MongoDB's TTL-indexed `revoked_tokens` collection.
- **User Isolation & Rate Limiting:** Protected endpoints strictly resolve `req.user.userId` from the verified JWT and enforce document ownership on `:id` routes. Auth routes are protected with `express-rate-limit` (25 requests / 15 min per IP).

---

## 6. Nutrition Tracking

- Daily calorie and macronutrient tracking (**Protein, Carbohydrates, Fat**) against personalized targets.
- Organize daily intake into **Breakfast, Lunch, Dinner, and Snack** sections.
- Add foods from catalog search, barcode/QR scan, or **Custom Food Entry**.
- Switch seamlessly between **Servings** and **Grams (g)** using consistent per-100g scaling:
  ```text
  Selected value = (Per 100g value × Selected quantity in grams) / 100
  ```
- Edit entry quantities, delete entries, switch dates, and view **7-day nutrition history** aggregated in MongoDB.
- Automated **Mifflin-St Jeor** BMR/TDEE calorie & macro target calculator.

---

## 7. Food Product Search

- Normalized, relevance-ranked search across MongoDB's `food_products` collection with category filtering (`Snacks`, `Fast Food`, `Beverages`, `Dairy`, `Protein & Eggs`, `Pakistani Cuisine`, `Grains & Bread`, `Chocolate & Confectionery`).
- Seeded with 28 real products (including **Lays Classic Salted**, **Lays Masala**, **Pringles Original**, **Oreo**, **Snickers**, **KitKat**, **Coca-Cola**, **Pepsi**, **Nestle Milkpak**, **KFC Zinger Burger**, **KFC Kentucky Burger**, **McDonald's Big Mac**, **Subway Subs**, **Boiled Eggs**, **Grilled Chicken Breast**, **Basmati Rice**, **Whole Wheat Roti**, **Chicken Biryani**, **Masoor Dal**, and **Chicken Karahi**).
- Unverified product prices are kept `null` and honestly displayed as **"Price unavailable"** (no fabricated prices).

---

## 8. Barcode & QR Code Scanning

- Powered by `mobile_scanner` with **back-camera preference (`CameraFacing.back`)**, flashlight toggle, framing overlay (`ScannerOverlay`), and automatic camera stop upon detection.
- Supports **EAN-13, EAN-8, UPC-A, UPC-E, and QR Codes**.
- **Safe QR Parsing:** `ScannerService` validates numeric barcodes and recognized product payloads (`liftlog:product:<id>`, `liftlog:barcode:<code>`, Open Food Facts product URLs) without ever auto-opening arbitrary URLs.
- **Lookup Pipeline:** Searches MongoDB `food_products` first → falls back to **Open Food Facts API v2** (caching verified results locally) → displays `"Product not found. Would you like to search manually?"` with a direct manual search fallback when unrecognized.
- Includes a **Manual Code / Demo** tab for testing barcodes without a webcam on desktop.

---

## 9. Workout Management

- Create, view, edit, and delete workout sessions with duration, notes, embedded exercises, and nested sets (`weight`, `reps`).
- Real-time total session volume calculation (`sum(weight × reps)`).
- Search workout history by exercise name using MongoDB `$elemMatch` and date filtering.

---

## 10. Exercise Library

- Accessible from the **Side Navigation Drawer** and **Workouts** tab.
- Browse and filter 59+ gym exercises by muscle group (`Chest`, `Back`, `Shoulders`, `Biceps`, `Triceps`, `Legs`, `Abs`), search by keyword, add custom exercises, and edit exercises (`PUT /api/v1/exercises/:id`).

---

## 11. Personal Records

- Automatically detects and updates Personal Records whenever a heavier weight is logged in a workout.
- Tracks current PR, previous PR, progress percentage, date achieved, and milestone history.
- Includes a one-tap **Sync PRs** action powered by a MongoDB `$unwind` + `$group` (`$max`) aggregation pipeline.

---

## 12. Body Progress Tracking

- Log weight, height, body fat percentage, and body measurements (`chest`, `waist`, `arms`, `thighs`) with dates and notes.
- Visualizes body weight trends over time using interactive `fl_chart` line charts and supports entry deletion.

---

## 13. Dashboard & Analytics

- Personalized welcome banner with today's workout summary and quick **Start Workout** / **Scan Food** actions.
- Live **Daily Nutrition** card with calorie progress bar and Protein/Carbs/Fat meters.
- KPI stat grid (Workouts This Week, Total Sessions, Body Weight, Personal Bests).
- **Weekly Activity** `fl_chart` bar chart powered by MongoDB `$isoWeek` aggregation.
- Recent food entries, recent workout sessions, and Personal Records carousel.

---

## 14. Budget Meal Planner & GymStore

- **PKR Budget Meal Planner** (in Nutrition → Targets & Planner): Recommends cost-efficient high-protein daily meals within a user-specified PKR budget.
- **GymStore** (accessible via the **Side Navigation Drawer**): Browse supplements, apparel, accessories, and gym equipment stored in MongoDB, view `$group` category statistics, run a PKR budget supplement stack planner, and place orders saved to MongoDB `orders`.

---

## 15. SDK-Friendly Architecture

LiftLog separates UI, business logic, API networking, and math into reusable modules:

- **Flutter SDK Entry Point:** [`frontend/lib/sdk/liftlog_sdk.dart`](frontend/lib/sdk/liftlog_sdk.dart) exports `LiftLogSDK.initialize(baseUrl: ...)`, `ApiService`, `NutritionCalculator`, `ScannerService`, `AppTheme`, `ThemeController`, and reusable design system widgets (`LiftLogLogo`, `PrimaryButton`, `SecondaryButton`, `InputField`, `ProductCard`, `NutritionCard`, `WorkoutCard`, `StatCard`, `EmptyState`, `ScannerOverlay`, `ThemeToggleButton`).
- **Backend Services:** [`backend/services/nutritionMath.js`](backend/services/nutritionMath.js) isolates pure Mifflin-St Jeor and macro scaling math; all routes follow versioned `/api/v1/*` REST conventions.

---

## 16. MongoDB Database Design

Database: **`liftlog_db`**

| Collection | Purpose | Key Indexes |
|---|---|---|
| `users` | Athlete accounts (`passwordHash`, stats, targets) | `email` (unique), `userId` (unique) |
| `food_products` | Packaged, restaurant & staple food catalog | `productId` (unique), `barcode` (partial unique), `productName` |
| `food_logs` | Daily user food consumption entries | `{ userId: 1, dateString: -1 }` |
| `nutrition` | User BMR/TDEE & daily macro targets | `userId` (unique) |
| `workouts` | Sessions with embedded `exercises[]` & nested `sets[]` | `{ userId: 1, date: -1 }`, `exercises.name`, `exercises.muscleGroup` |
| `exercises` | Exercise library | `name` (unique), `muscleGroup` |
| `personal_records` | Best lift per exercise & progression history | `{ userId: 1, exerciseName: 1 }` (unique) |
| `body_progress` | Time-series weigh-ins & measurements | `{ userId: 1, date: -1 }` |
| `revoked_tokens` | Logged-out JWTs (auto-expired via TTL) | `expiresAt` (`expireAfterSeconds: 0`) |
| `store` / `orders` | GymStore catalog & user orders | `category + price`, `tags` (multikey), `{ userId: 1, date: -1 }` |

---

## 17. Project Folder Structure

```text
LiftLog/
├── backend/
│   ├── config/db.js                  # MongoDB native driver connection
│   ├── middleware/authMiddleware.js  # JWT verification, revocation check, rate limiter
│   ├── services/nutritionMath.js     # Pure nutrition & Mifflin-St Jeor calculation engine
│   ├── controllers/                  # Modular Express controllers
│   ├── routes/                       # Versioned /api/v1/* route definitions
│   ├── scripts/
│   │   ├── migrateAndSeed.js         # Bcrypt migration, index setup & food_products seeder
│   │   └── verifyAll.js              # Automated 19-point API & DB verification suite
│   ├── server.js                     # Express application entry point
│   ├── .env.example                  # Environment template (no real secrets)
│   └── package.json
├── frontend/
│   ├── lib/
│   │   ├── main.dart                 # App entry point (loads saved theme -> SplashScreen)
│   │   ├── sdk/liftlog_sdk.dart      # Reusable LiftLog Flutter SDK export
│   │   ├── theme/app_theme.dart      # Light & Dark Material 3 theme + ThemeController
│   │   ├── services/                 # ApiService, NutritionCalculator, ScannerService
│   │   ├── widgets/                  # Reusable design system, StatCard, EmptyState, LiftLogDrawer
│   │   └── screens/                  # Splash, Tutorial, Auth, ProfileSetup, Dashboard, Workouts, Nutrition, FoodSearch, FoodScanner, Progress, Store, Profile
│   ├── test/widget_test.dart         # Unit, 360dp phone overflow & Light/Dark mode tests
│   └── pubspec.yaml
├── database/                         # mongosh setup, indexes, sample data & 19 demonstration queries
└── README.md
```

---

## 18. API Documentation

Base URL: `http://localhost:5000/api/v1`

| Module | Endpoints | Auth |
|---|---|---|
| **Health** | `GET /health` | Public |
| **Auth** | `POST /auth/register`, `POST /auth/login`, `POST /auth/logout`, `GET /auth/me`, `PUT /auth/change-password` | Public (`register`/`login`), Bearer JWT (others) |
| **Users** | `GET /users/profile`, `PUT /users/profile` | Bearer JWT |
| **Foods** | `GET /foods/search?q=&category=`, `GET /foods/categories`, `GET /foods/barcode/:code`, `GET /foods/:productId`, `POST /foods` | Public (`GET`), Bearer JWT (`POST`) |
| **Nutrition** | `GET /nutrition`, `POST /nutrition/calculate`, `POST /nutrition/budget-plan`, `GET /nutrition/daily?date=`, `GET /nutrition/history?days=7`, `POST /nutrition/entries`, `PUT /nutrition/entries/:id`, `DELETE /nutrition/entries/:id` | Bearer JWT |
| **Workouts** | `GET /workouts`, `GET /workouts/:id`, `POST /workouts`, `PUT /workouts/:id`, `DELETE /workouts/:id` | Bearer JWT |
| **Exercises** | `GET /exercises`, `POST /exercises`, `PUT /exercises/:id` | Public (`GET`), Bearer JWT (`POST`/`PUT`) |
| **PRs & Stats** | `GET /prs`, `POST /prs/sync`, `GET /stats/summary`, `GET /stats/weekly`, `GET /stats/monthly`, `GET /stats/muscle-groups`, `GET /stats/top-exercises` | Bearer JWT |
| **Progress** | `GET /progress`, `POST /progress`, `DELETE /progress/:id` | Bearer JWT |
| **Store & Orders** | `GET /store`, `GET /store/categories/summary`, `GET /store/budget-plan/:budget`, `GET /orders`, `POST /orders` | Public (`GET /store*`), Bearer JWT (`/orders`) |

---

## 19. Installation Instructions

### Prerequisites
- **Node.js** v18+ (tested on v24)
- **MongoDB Community Server** running locally on `127.0.0.1:27017`
- **Flutter SDK** 3.24+ (Dart 3.11+)

### Clone & Install
```bash
git clone https://github.com/wajahatkhan11/LiftLog.git
cd LiftLog

# Install backend dependencies
cd backend
npm install

# Install frontend dependencies
cd ../frontend
flutter pub get
```

---

## 20. Environment Variable Configuration

Copy `backend/.env.example` to `backend/.env` and update values for your environment:

```env
PORT=5000
MONGODB_URI=mongodb://127.0.0.1:27017
DB_NAME=liftlog_db
DEFAULT_USER_ID=demo_user
JWT_SECRET=replace_with_a_strong_random_secret_key
JWT_EXPIRES_IN=7d
OPEN_FOOD_FACTS_API_URL=https://world.openfoodfacts.org/api/v2/product
```

> **Security Note:** Never commit `backend/.env` to version control. It is excluded via `.gitignore`.

---

## 21. Running Frontend & Backend

### 1. Seed Database & Start Backend API
```bash
cd backend
node scripts/migrateAndSeed.js
npm start
```
Verify the backend & database with the automated test suite:
```bash
node scripts/verifyAll.js
```

### 2. Run Flutter Frontend
```bash
cd frontend

# Web (Chrome)
flutter run -d chrome --web-port=8080

# Android (pointing to your laptop's LAN IP over Wi-Fi)
flutter run -d android --dart-define=API_BASE_URL=http://<YOUR_LAPTOP_IP>:5000

# Build Release APK
flutter build apk --release --dart-define=API_BASE_URL=http://<YOUR_LAPTOP_IP>:5000

# Run unit & widget tests
flutter test
```

---

## 22. Screenshots

> Add screenshots of your running app in `docs/screenshots/` and link them below:

| Splash & Tutorial | Sign In / Sign Up | Dashboard (Light & Dark) |
|---|---|---|
| *(Add screenshot)* | *(Add screenshot)* | *(Add screenshot)* |

| Food Search & Daily Log | Barcode / QR Scanner | Workouts & Progress |
|---|---|---|
| *(Add screenshot)* | *(Add screenshot)* | *(Add screenshot)* |

---

## 23. Future Improvements

- Refresh-token rotation and email verification for production deployments.
- Offline-first local caching with background sync when connectivity returns.
- Exportable workout & nutrition CSV/PDF reports.
- Standalone pub.dev package release of `LiftLogSDK`.

---

## 24. Developer Information

- **Developer:** Wajahat Khan
- **Project:** LiftLog — Fitness, Workout & Nutrition Tracker
- **Stack:** Flutter, Node.js, Express.js, MongoDB
