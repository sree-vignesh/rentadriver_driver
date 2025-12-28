# RentADriver Project Overview

## Project Identity
- **Project Name**: RentADriver
- **Purpose**: A platform connecting customers with drivers for hire. This repository (`rentadriver_companion`) hosts the Flutter-based driver-facing mobile application.
- **Real-world Problem**: Simplifies the process of finding reliable drivers while providing drivers with a platform to manage their profile, verify their credentials, and accept rides.
- **Target Users**: Professional drivers looking for flexible work.

## High-Level Architecture
The system consists of a Flutter frontend and a Fastify-based Node.js backend (external to this repo but integrated via REST).

### System Workflow
1. **Authentication**: Driver enters phone number $\to$ Backend sends OTP via Twilio $\to$ Driver enters OTP $\to$ Backend verifies and returns JWT.
2. **Onboarding**: New drivers set up their profile (Name, City, Language).
3. **Verification**: Drivers must verify their Driving License. The system uses Playwright to scrape the Parivahan website for official verification.
4. **Operations**: Verified drivers view a "Ride Feed" and accept rides. They can also view their ride history and outstanding dues.

### Communication Flow
`Flutter App` $\longleftrightarrow$ `Fastify API` $\longleftrightarrow$ `PostgreSQL (via Prisma)`
`Fastify API` $\longleftrightarrow$ `Twilio Verify` (OTP)
`Fastify API` $\longleftrightarrow$ `Parivahan Portal` (via Playwright for DL Verification)

## Technology Stack
- **Frontend**: Flutter (v3.8+), Dart.
- **State Management**: Flutter Riverpod.
- **Networking**: Dio with generic `ApiClient`.
- **Routing**: GoRouter.
- **Storage**: Flutter Secure Storage (for JWT).
- **Imaging/UI**: Google Fonts, Shimmer, Intl (for formatting).
- **Backend (Inferred)**: Fastify (Node.js), Prisma ORM, PostgreSQL.
- **External APIs**: Twilio Verify (OTP), Parivahan (for DL verification scraping).

## Complete Directory & File Structure (lib/)

### `lib/`
- **`main.dart`**: The entry point of the application. Sets up the `ProviderScope`, initializes app-wide themes, and configures the `MaterialApp.router`.

### `lib/core/` — Foundation and shared infrastructure.
- **`api/`**
    - **`api_client.dart`**: Core networking class using `Dio`. Handles base URL, timeouts, and headers. Includes an interceptor for JWT injection and 401 response handling (clearing token).
- **`auth/`**
    - **`auth_provider.dart`**: Riverpod provider for managing global authentication state and the `AuthService` instance.
- **`router/`**
    - **`router.dart`**: Centralized `GoRouter` configuration. Defines all app routes and implements redirection logic based on authentication status.
- **`storage/`**
    - **`secure_storage.dart`**: Wrapper around `flutter_secure_storage` for persistence of the JWT token.
- **`utils/`**
    - **`parsers.dart`**: Utility functions for data transformation, notably `toDouble` and `toDateTime` used during JSON deserialization to handle inconsistent backend data types.

### `lib/models/` — Data entities and JSON serialization.
- **`auth_models.dart`/`.g.dart`**: Models for authentication requests and responses (OTP sending/verification).
- **`driver.dart`/`.g.dart`**: The primary `Driver` model, containing profile information (name, city, etc.) and lists of associated rides.
- **`driver_status.dart`/`.g.dart`**: Tracks the driver's current `verificationStatus` and `dueAmount`.
- **`ride.dart`/`.g.dart`**: Represents a ride entity with start/end locations, fares, distances, and status (OPEN, ACCEPTED, etc.).

### `lib/features/` — Domain-specific logic and UI.
- **`auth/`**
    - **`auth_service.dart`**: Handles API calls related to OTP dispatch and verification.
    - **`phone_input_screen.dart`**: UI for entering the phone number to initiate login.
    - **`otp_input_screen.dart`**: UI for entering and verifying the RECEIVED OTP.
- **`dl_verification/`**
    - **`dl_verification_service.dart`**: Manages the multi-step DL verification process interacting with backend scrapers.
- **`home/`**
    - **`home_screen.dart`**: The main dashboard showing driver stats, verification status, and quick actions.
    - **`home_service.dart`**: Fetches general dashboard data like status and driver info.
    - **`rides_service.dart`**: Specifically handles fetching available rides and ride history.
    - **`ride_history_screen.dart`**: A dedicated screen for listing past completed and accepted rides.
- **`profile/`**
    - **`profile_input_screen.dart`**: Form for new users to set up their profile (Name, City, etc.).

### `lib/pages/` — Standalone or complex page widgets.
- **`dl_verification_page.dart`**: A comprehensive page managing the DL verification flow, including CAPTCHA display and polling for status updates.

## Authentication & Security
- **Method**: Phone-based OTP.
- **Security**:
  - JWT tokens are used for all protected endpoints.
  - Tokens are stored securely using `flutter_secure_storage`.
  - `ApiClient` uses an interceptor to attach the `Authorization: Bearer <token>` header.
  - Local session is cleared (token deleted) on receiving a 401 response.

## Data Models
- **Driver**: Profile info + verification status.
- **Ride**: Route, financial details, and lifecycle status.
- **DriverStatus**: Real-time business state (`verificationStatus`, `dueAmount`).

## API Design
- **Base URL**: `http://localhost:3000` (Configurable in `ApiClient`).
- **Core Endpoints**:
  - `POST /auth/send-otp`: Sends OTP.
  - `POST /auth/verify-otp`: Returns JWT.
  - `GET /driver/status`: Verification + Financial status.
  - `POST /driver/dl/start`: Returns session and CAPTCHA.
  - `POST /driver/dl/submit`: Submits verification details.
  - `GET /rides/my-rides`: Personal ride history.

## Business Logic
- **Verification Lifecycle**: `NOT_VERIFIED` $\to$ `DL_SUBMITTED` $\to$ `VERIFIED`.
- **Account Blocking**: Drivers with `dueAmount > 0` are restricted.
- **Ride Acceptance**: Requires `VERIFIED` status and `0` due amount.

## Environment & Deployment
- **Development**: Flutter SDK 3.8+, Dart SDK ^3.8.1.
- **Build runner**: Uses `json_serializable` and `riverpod_generator`. Run `flutter pub run build_runner build` after model changes.
