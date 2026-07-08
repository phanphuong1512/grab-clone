# PRD: Grab Customer App Frontend Overhaul

## Metadata
- **Name:** grab-frontend-overhaul
- **Status:** approved
- **Date:** 2026-07-08
- **Type:** Frontend Overhaul
- **Tech Stack:** Flutter, Riverpod, GoRouter, flutter_map (OpenStreetMap)

---

## 1. Overview
The goal is to redesign and implement the core screens of the **Grab Customer App** to match the high-fidelity native Grab experience shown in the provided screenshots. The implementation will use **`flutter_map`** with free OpenStreetMap tile layers to display actual interactive maps on the ride search, pickup selection, and tracking screens, eliminating any external billing/API key requirements.

---

## 2. Requirements & Screen Specifications

### 2.1 Screen 1: Grab Super App Home Screen (`home_screen.dart`)
- **Top Header:** 
  - Dark green background (matching Grab branding).
  - Search bar with placeholder "Search food", featuring a scan/QR icon on the left.
  - Quick action icons on the right: GrabPoints (G icon) and Profile icon.
- **Service Services Grid (12 items):**
  - Row 1: Food, Bike, Mart, Ride later, Subscription, Grab (All/More)
  - Row 2: Car, Express, Dine Out, Gifts, Map, Hotel
  - Custom category icons matching the Grab style.
  - Page indicator dots (`...`) styled neatly below the grid.
- **Payment Card Widget:**
  - Displays "Payment / Add a card" with a green wallet/card icon.
  - Interactive tap handler to navigate to wallet or add card flow.
- **"Buy now" & Promotional Section:**
  - Section title "Buy now" with a trailing arrow icon.
  - Horizontal list of highly detailed promotional banners:
    - Heineken ad: "Nâng Heineken Từ fan thành bạn" and "Connect for top football fun" with Ad tag.
    - Chicken/Food promotions: "Grab Ngon Rẻ!" and food photos.
- **Bottom Navigation Bar:**
  - 4 items: Home (active, green), Payment, Activity, Messages (with red badge count `2`).
  - Sleek custom icons and labels.

### 2.2 Screen 2: GrabFood Screen (`restaurant_list_screen.dart`)
- **Custom Header:**
  - Green header with a back button, "Deliver now" selector pointing to `36 Hoang Ngoc Phach St.` with dropdown arrow.
  - Trailing buttons: Like (Heart) icon and Activity history icon.
- **Search Bar:**
  - Large white rounded search bar: "What shall we deliver?".
- **7.7 Double Day Promo Banner:**
  - A bright green promo banner: "7.7 Giảm 50% / Loạt thương hiệu lớn KHAO ĐẬM NGÀY ĐÔI!".
  - Bottom edge of the banner must feature a custom curved wave shape (wavy transition to the content below).
- **Service Pills / Tabs:**
  - Horizontal pills: "Delivery" (dark green active, white text) vs "Dine Out Deals" (light blue, orange icon, dark text).
- **Dietary Preference Card:**
  - "Are you vegetarian? / Set dietary preferences" with a checklist icon.
- **Category Circular List:**
  - Horizontal scroll of food categories with circular icon backgrounds: Fried Chicken, Snack, Rice, Tea, Milk Tea.
- **Promo Sections:**
  - Grid/Cards: "Near Me" (with a map marker icon), "GrabFood for One", "Top brands".
  - Section "Mua Ngay >" (Buy Now) with a BBQ Chicken combo.
- **Countdown Flash Deal Bar:**
  - Bottom sticky orange bar: "25% off flash deals" with active countdown timer `14 : 50` (hours:minutes or minutes:seconds).

### 2.3 Screen 3: GrabCar/Bike Ride Search Screen (`ride_screen.dart`)
- **Top Header:**
  - Clean green header background with back button and "Map" button on top right.
- **Destination Input Box:**
  - Search box displaying destination text or "Where to?" with a red pin icon on the left and a "Later" button with calendar icon on the right.
- **EV Car Promo Banner:**
  - Green promo banner: "Book EV Car / Affordable price, book now! ->" featuring "RẺ QUÁÁÁ!" graphic.
- **Recent Destinations List:**
  - List of 3 mock recent addresses:
    1. *Ngo Thi Nham Apartment - Block CT2* (Ngo Thi Nham St., Ha Dong Ward, Ha Noi)
    2. *Ham Tru An Coffee - 78 Trung Tien Alley*
    3. *114-H2/37 Kim Ma Thuong St.*
- **Sync Calendar Banner:**
  - A card stating "Worried about missing a flight? We got you. / Sync calendar" with a calendar sync illustration.
- **"Rides with offers" Section:**
  - Horizontal cards: The Garden Mễ Trì, Hanoi Centerpoint, LOTTE De... with percentage discounts (e.g., "25% Off", "20% Off").

### 2.4 Screen 4: Map Pickup Location Screen (`ride_pickup_screen.dart` or subscreen)
- **Map View:**
  - Integrated **`flutter_map`** displaying interactive OpenStreetMap tiles centered around Hanoi coordinates (`21.0123`, `105.8115` near Hoang Ngoc Phach St.).
  - Displays a custom blue marker pin representing `36 Hoang Ngoc Phach St.`.
  - Floating GPS/current-location button on the bottom right of the map.
- **Header Overlay:**
  - Back button and white search container: "Pick up at? / 36 Hoang Ngoc Phach St." with camera icon.
- **Bottom Address Sheet:**
  - Displays primary pickup location: "36 Hoang Ngoc Phach St. / 0.1km - 36 Hoang Ngoc Phach, Lang Ward, Ha Noi City...".
  - Displays alternative location: "18/47 Nguyen Hong St.".
  - Text button: "+ Add pickup details (e.g. near the gate)".
  - Solid green action button: "Choose this pickup" (tapping this saves the pickup location and proceeds to ride details selection).

### 2.5 Screen 5: Other Child / Sub-Screens (Food & Ride Details)
- **Restaurant Details Screen (`restaurant_detail_screen.dart`):**
  - Redesign header with a banner image, back button, share icon, search button.
  - Restaurant metadata section (rating, estimated prep time, distance, delivery fee).
  - Categorized menu item list with item images, descriptions, pricing, and interactive "+ Add" button which updates the cart.
  - Persistent bottom button showing "View Cart (N items) - Price" in Grab brand style.
- **Cart Screen (`cart_screen.dart`):**
  - Displays list of added menu items with quantity adjustment controls (+/-).
  - Delivery details summary (address, ETA).
  - Detailed pricing breakdown (subtotal, delivery fee, platform fee, promo discounts).
  - "Place Order" button.
- **Checkout Screen (`checkout_screen.dart`):**
  - Detailed payment options selector (GrabPay, Credit/Debit cards, Cash on Delivery).
  - Slide-to-pay/confirm action in high fidelity.
- **Order Tracking Screen (`order_tracking_screen.dart`):**
  - Map displaying the restaurant and customer coordinates with a delivery rider icon.
  - Real-time animated updates of the delivery partner's progress (restaurant -> picked up -> customer location).
  - Timeline of status states: Order placed, Preparing food, Driver heading to restaurant, Driver heading to customer, Delivered.
- **Ride Tracking Screen (`ride_tracking_screen.dart`):**
  - Map displaying the route polyline from pickup to drop-off.
  - Driver icon moving along the path.
  - Emergency SOS and call/chat driver quick actions.

---

## 3. Technical Design Choices
- **Map Library:** **`flutter_map`** with **`latlong2`** for coordinate handling. OpenStreetMap tile layer configuration using CartoDB Positron style (cleaner, lighter background styling similar to GrabMaps) or standard OSM style.
- **UI & Layout:** Use modern Flutter widgets like `SliverAppBar`, `CustomScrollView`, `ClipPath` (for curved banner bottom), `Stack`, and `AnimatedPositioned` for bottom sheets.
- **Assets:** Build inline vector art (using `CustomPainter` or nested Containers with gradients and border radiuses) for custom Grab service icons, cards, and banners. This guarantees zero external dependency issues.
- **State Management & Navigation:** Reuse GoRouter and Riverpod to handle navigation between the screens smoothly. Keep the UI interactive (e.g., clicking "Car" goes to Ride Screen, clicking "Food" goes to Food Screen, clicking "Where to?" goes to Map Selection, countdown timers actually count down).

---

## 4. Verification Plan
- Verify compilation passes with zero errors on the Customer App.
- Verify layout responsiveness on both iOS/Android aspect ratios.
- Validate that all interactive items (navigation, buttons, tab switching) operate correctly.
