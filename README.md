# LaperBang (iOS)

LaperBang is an Indonesian street-food ("jajan") ordering app built with **Swift + SwiftUI** (iOS 17+).
Customers discover nearby street vendors on a map, call a vendor to start selling ("Panggil Vendor"),
browse menus, and order items. Orders are fulfilled by a **Jastipper** — a proxy runner who picks up
food from the vendor and delivers it to the customer.

## Build

1. Open `LaperBang.xcodeproj` in Xcode 16+ (iOS 17+ SDK).
2. Select the **LaperBang** scheme and run on any iOS 17+ simulator.
3. CLI: `xcodebuild -project LaperBang.xcodeproj -scheme LaperBang -destination 'generic/platform=iOS Simulator' build`

## Architecture

- **MVVM** — one `@Observable` view model / store per screen; `enum Route` + `NavigationStack` for navigation.
- **MapKit** — custom pins (Makanan 🍜 / Minuman 🥤 / Lokasimu 📍), radius overlay, route polyline (`LaperBang/Map/VendorMapView.swift`).
- **Protocols** — `VendorService`, `OrderService`, `ChatService`, `PaymentService` with in-memory mock implementations so a real API / Midtrans Snap SDK can be swapped in behind the same seams.
- **Session** — persisted with `UserDefaults` behind `SessionStore`.
- **Payments** — Midtrans-style sheet; `PaymentService` protocol isolates the Midtrans Snap integration point (simulated in the mock build).

## Layout

```
LaperBang/
├── App/            # Entry point, root flow, router, shared environment
├── DesignSystem/   # Theme tokens, reusable components, formatters
├── Models/         # Domain models
├── MockData/       # In-memory seed catalog matching the mockups
├── Services/       # Protocols + mock implementations, session, location
├── Map/            # MapKit wrapper (pins, radius, route)
└── Features/       # Screens grouped by flow (Auth, Main, Vendor, Ordering, Orders, Chat, Notifications)
```

All UI copy is in Bahasa Indonesia, exactly as in the mockups in `ui-report/ui`.
