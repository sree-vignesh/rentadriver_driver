# AI Handoff Protocol

## Project Mental Model
- **Platform**: Flutter (Frontend) for the Driver Companion App.
- **Core Invariant**: Security is managed via JWT. The driver's `verificationStatus` is the source of truth for UI access. A user must be `VERIFIED` to accept rides.
- **Data Integrity**: Numeric fields (fare, distance) often come as Strings or null from the backend; always use the `toDouble` utility from `core/utils/parsers.dart`.

## Current Project State (As of Dec 28, 2025)
- **Implemented**:
    - **Authentication**: Phone + OTP flow complete. Uses Twilio on the backend.
    - **Profile Setup**: Basic driver information collection.
    - **DL Verification**: Comprehensive flow with CAPTCHA and Playwright-based scraping on the backend.
    - **Dashboard**: Modern home screen with stats and status indicators.
    - **Ride History**: List of past rides via `/rides/my-rides`.
- **Partially Implemented**:
    - **Ride Marketplace**: Feed exists, "Accept Ride" logic is implemented but needs real-world testing.
- **Planned but Not Started**:
    - **Payments/Earnings**: Currently a UI placeholder (`subtitle: 'See your earnings'`).
    - **Support/Help**: UI placeholders.

## Work History & Decisions
- **Ride History Integration**: Recently implemented `RideHistoryScreen` and `rides_service.dart`. The endpoint was corrected from `/rides/my-ride` to `/rides/my-rides` to match the backend.
- **Type Safety**: Encountered `TypeError` issues with backend numbers. Solution: Centralized `toDouble` parser in `core/utils/parsers.dart` and used in `@JsonKey(fromJson: toDouble)` in all models.
- **UI Refactoring**: `_buildInfoSquare` in `HomeScreen` was refactored from a simple display widget to an interactive `InkWell` component to support navigation.

## Crucial Technical Details for Continuation

### State Management (Riverpod)
- Use `FutureProvider.autoDispose` for data fetching.
- Manage global instances (Services, API Client) via `Provider`.
- **Command to watch**: `flutter pub run build_runner watch --delete-conflicting-outputs` (keep this running during development).

### Networking (Dio)
- Centralized in `lib/core/api/api_client.dart`.
- Base URL is currently `http://localhost:3000`.
- Interceptors handle JWT injection. If token is invalid (401), it is deleted from secure storage, and the router handles redirection back to the phone input screen.

### Routing (GoRouter)
- All routes are in `lib/core/router/router.dart`.
- **Protected Routes**: Redirection logic checks for token presence. If no token, redirects to `/phone`.

### Design System
- **Colors**: Vibrant, modern HSL-based colors.
- **Fonts**: Google Fonts (Inter/Outfit).
- **Widgets**: Consistent use of `Container` with `BorderRadius.circular(24)` and subtle `boxShadow` for cards.
- **Shimmer**: Always use `shimmer` package for loading states to maintain premium feel.

## Active Constraints & Rules
1. **Never mock APIs**: Always test against a real backend or expect real JSON structures.
2. **Feature-First Structure**: New features should have their own folder in `lib/features/` with separate UI and Service files.
3. **Model Generation**: Always use `json_serializable`. Never write `fromJson` manually.
4. **Error Handling**: Follow the `_handleError(DioException error)` pattern in services to return string messages that can be displayed to users.

## How to Start as a New AI
1. Read `overview.md` to understand the full file structure.
2. Start the backend (Fastify) and the Flutter app.
3. Observe `lib/core/router/router.dart` to understand the app's entry points.
4. If working on a new feature (e.g., Payments):
    - Create `lib/features/payments/`.
    - Create `payments_service.dart` and `earnings_screen.dart`.
    - Register the new route in `router.dart`.
    - Link to it from the "Payments" card in `home_screen.dart`.

## Continuity Instruction
"If you are a new AI, start by verifying the connection to `http://localhost:3000`. Then, address any pending UI placeholders like the 'Payments' screen or 'Help & Support'. Ensure you maintain the consistent design language found in `ride_history_screen.dart`."
