# 🌱 Smart Fertilizer Distribution System (SFDS)

A mobile-first application that digitizes and automates the annual fertilizer estimation, payment, allocation, and distribution process for government agricultural offices.

## 📋 Overview

The SFDS replaces the traditional paper-based agricultural fertilizer workflow with a secure, transparent, and efficient digital solution. Built for government agricultural offices, the system serves farmers, agricultural officers, cashiers, warehouse officers, and administrators.

## 🏗️ Architecture

```
fertilizer-system/
├── backend/          # Node.js + Express.js REST API
│   ├── src/
│   │   ├── config/       # DB, env, constants
│   │   ├── controllers/  # Route handlers
│   │   ├── middleware/   # Auth, validation, error handling
│   │   ├── models/       # PostgreSQL table definitions (Knex)
│   │   ├── routes/       # Express routers
│   │   ├── services/     # Business logic
│   │   ├── utils/        # Helpers, logger
│   │   └── validators/   # Joi/express-validator schemas
│   ├── migrations/       # Knex database migrations
│   ├── seeds/            # Database seed data
│   └── server.js
│
└── mobile/           # Flutter application (offline-first)
    ├── lib/
    │   ├── core/         # Theme, constants, network, local DB
    │   ├── features/     # Feature modules (auth, estimation, etc.)
    │   ├── models/       # Dart data models
    │   ├── providers/    # Riverpod global providers
    │   ├── routes/       # App routing
    │   └── services/     # API & local services
    └── assets/
```

## 👥 User Roles

| Role | Responsibilities |
|------|-----------------|
| **Farmer** | Submit estimation requests, make payments, collect fertilizer |
| **Agricultural Officer** | Verify IDs, review land certs, approve estimations |
| **Cashier** | Record payments, issue receipts |
| **Warehouse Officer** | Manage stock, verify payments, distribute fertilizer |
| **Administrator** | Manage seasons, users, warehouses, formulas, reports |

## 🔄 Annual Workflow

```
Admin Opens Season → Farmer Logs In → ID Verified → Land Certificate Submitted
→ Estimation Requested → Fee Paid → Officer Reviews → Formula Applied
→ Estimation Approved → Government Supplies Fertilizer → Farmer Pays
→ Warehouse Distributes → Farmer Collects (Full/Partial) → Season Closed
```

## 🛠️ Tech Stack

### Backend
- **Runtime**: Node.js (v18+)
- **Framework**: Express.js
- **Database**: PostgreSQL
- **Query Builder**: Knex.js
- **Auth**: JWT (JSON Web Tokens)
- **Validation**: Joi
- **File Storage**: Cloudinary
- **Logging**: Winston

### Mobile
- **Framework**: Flutter (Dart)
- **State Management**: Riverpod
- **Local Database**: SQLite (Drift)
- **API Client**: Dio
- **Auth Storage**: Flutter Secure Storage

## 🚀 Getting Started

### Prerequisites
- Node.js >= 18
- PostgreSQL >= 14
- Flutter >= 3.19
- Git

### Backend Setup

```bash
cd backend
npm install
cp .env.example .env
# Edit .env with your PostgreSQL credentials
npm run migrate
npm run seed
npm run dev
```

### Mobile Setup

```bash
cd mobile
flutter pub get
flutter run
```

## 📦 Modules

1. **Authentication** — JWT login, role-based access
2. **Farmer Management** — Registration, National ID, profile
3. **Land Certificate Management** — Multi-plot submission and verification
4. **Season Management** — Admin-controlled yearly cycles
5. **Fertilizer Estimation** — Formula-based DAP/Urea calculation
6. **Estimation Fee Management** — Fee collection and receipts
7. **Fertilizer Payment** — Payment recording and verification
8. **Fertilizer Allocation** — Government supply distribution
9. **Warehouse Management** — Stock tracking and distribution
10. **Fertilizer Collection** — Full/partial pickup recording
11. **Notifications** — Real-time alerts for all roles
12. **Reports & Analytics** — Admin dashboards and exports
13. **Offline Sync** — Work offline, sync when connected

## 📄 License

MIT © 2025 SFDS Project
