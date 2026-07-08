# Design: Grab Customer App Frontend Overhaul

## Technical Architecture

### 1. External Packages & Map Integration
- Add `flutter_map: ^6.1.0` (or compatible version) and `latlong2: ^0.9.0` to `pubspec.yaml`.
- Set up a reusable `GrabMapView` widget using `flutter_map` styled with CartoDB Positron tiles for a clean, light-grey map theme similar to GrabMaps.
- Location markers (Blue pin for pickup, Red pin for destination, Custom Car/Bike icons for drivers) will be added using the `MarkerLayer` in `flutter_map`.

### 2. State & Data Flow
- **Cart State:** Maintain cart data (list of items, quantities, subtotal, delivery address) using a Riverpod `StateNotifierProvider` or `NotifierProvider`.
- **Ride State:** Maintain pickup and dropoff coordinates and names, selected ride type, and driver simulation state.
- **Simulation Stream:** Use standard Riverpod stream or timer providers to simulate the driver moving on the map towards the pickup/drop-off point during the tracking screen states.

### 3. UI Redesign Details

#### A. Shell Navigation & Theme
- Update `_MainShellState` bottom navigation tabs to:
  1. Home (Green active home icon)
  2. Payment (Wallet icon) -> maps to `/wallet`
  3. Activity (History/clock icon) -> maps to a combined Ride/Food history list page
  4. Messages (Chat icon with a badge of 2) -> maps to `/chat`

#### B. M1: Home Screen
- Custom `SliverAppBar` with search bar (`Search food` + scan icon) and `Profile` + `G` points icons.
- Grid of 12 service icons with pagination page dots indicators.
- Payment widget card layout with card icon.
- Heineken horizontal carousel promo ad banner.
- Feed of ads (e.g. food combo ads) below.

#### C. M2: Food Screen & Child Pages
- Header with deliver-to address dropdown selector and back, heart, history actions.
- Rounded search bar.
- Wavy bottom curve for 7.7 promo banner (uses `ClipPath` with a custom `Clipper`).
- Category circular buttons.
- Tabs (Delivery / Dine Out) and vegetarian preference checklist.
- Flash deals countdown timer bar sticky at the bottom.
- Restaurant details list updates, cart screen layout, checkout options, and active order tracking view.

#### D. M3 & M4: Ride & Map Screen
- "Where to?" search field with recent locations and EVs booking promo.
- Pickup selection sheet using `flutter_map` containing options list (e.g., 36 Hoang Ngoc Phach St., etc.) and choose pickup action.
- Tracking screen showing simulated route path (`PolylineLayer`) and car moving icon.
