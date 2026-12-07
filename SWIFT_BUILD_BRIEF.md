# LaperBang — iOS Build Brief (for an autonomous coding agent)

You are building **LaperBang**, an iOS app in **Swift + SwiftUI**, from the UI mockups in the `ui/` folder of this repository. Each mockup is a 414×896 JPG named after the screen it represents (e.g. `C0.4 · Beranda _ Q2 ....jpg`). **Open and study every image before writing code** — this document is the authoritative spec, but the mockups are the visual source of truth.

---

## 1. Product Overview

LaperBang is an Indonesian street-food ("jajan") ordering app. Customers discover nearby street vendors on a map, call a vendor to start selling ("Panggil Vendor"), browse menus, and order items. Orders are fulfilled by a **Jastipper** — a proxy runner who picks up food from the vendor and delivers it to the customer. The app has a **customer side** (screens prefixed `C`) and a **seller side** (screens prefixed `S`, e.g. the seller chat inbox).

Language of the UI copy is **Bahasa Indonesia** — keep all strings exactly as written in the mockups (localize later if asked).

### Core concepts
| Concept | Meaning |
|---|---|
| **Vendor** | A street-food seller with a location, menu, open/closed status, rating, like count |
| **Jastipper** | A delivery runner (e.g. "Shadow Milk", "100+ Mengantar") who buys & delivers the order |
| **Panggil Vendor** | A "call" sent to a vendor asking them to start selling / come to the customer's area |
| **Order states** | Terkirim ke penjual → Disiapkan penjual → Jastipper menuju penjual → Diantar ke kamu → Selesai (or Dibatalkan) |
| **Order ID format** | `#LB-XXXX` (e.g. `#LB-9021`) |
| **Currency** | IDR, formatted `Rp66.000` (dot as thousands separator) |

---

## 2. Tech Requirements

- **iOS 17+**, SwiftUI, Xcode project named `LaperBang`
- Architecture: **MVVM** — one `@Observable` view model per screen; `enum Router`/`NavigationStack` for navigation
- **MapKit** for all map screens (custom pins for Makanan 🍜 / Minuman 🥤 / Lokasimu 📍, route overlay for navigation)
- Networking behind a `VendorService` / `OrderService` / `ChatService` protocol so mocks can be swapped for a real API
- **Payments**: the payment sheet is Midtrans-style. Integrate the **Midtrans iOS SDK (Snap/Core** or a WebView to Snap URL**) behind a `PaymentService` protocol; all non-card methods open the Midtrans sheet, card method opens the card form
- Persist session + profile with **SwiftData** or `UserDefaults` behind a `SessionStore`
- Formatters: `Int` → `"Rp" + grouped decimal` (e.g. `Rp100.000`); dates → `"Hari ini, 12.40"` / `"28 Sep"`
- No third-party UI libraries. SF Symbols are fine for icons.

### Design system (derived from mockups)
| Token | Value |
|---|---|
| Primary blue | `#2563EB` |
| Deep blue (PAY NOW bar) | `#1E2A4A` |
| Background | `#F8FAFC` with subtle warm gradient (peach tint top corners on auth screens) |
| Card surface | White, corner radius 16–20, soft shadow (opacity ~0.08, y 4) |
| Success green | `#16A34A` (banner bg `#DCFCE7`) |
| Warning orange | `#EA580C` / amber banner bg `#FEF3C7`, icon container `#FDF0D5` |
| Error red | `#DC2626` |
| Status pill | "Buka" green-tint, "Diproses" amber-tint, "Selesai" green-tint, "Dibatalkan" red-tint, "Habis"/"Sedang tutup" dark/gray pill |
| Type | SF Pro / system; large bold headlines (28–34pt), body 14–15pt, captions 11–12pt gray `#64748B` |
| Buttons | Full-width, height ~52, corner radius ~14; filled blue, white bold label; outline variant = blue border, blue label |
| Pattern | **Bottom sheet** with drag indicator used on every map screen |

---

## 3. Screens (build all 21)

### Customer — Auth
1. **Splash** (`C0.1`) — full-screen blue, white "LaperBang" wordmark centered. After ~1.5 s route to Sign In (or Beranda if session exists).
2. **Masuk / Sign In** (`C0.2`) — headline "Jajan gampang, perut kenyang. Mulai dari **LaperBang**." (brand name in blue). Email field with live validation (green ✓ when valid), Password field with show/hide eye toggle, filled "Sign in" button, footer "Belum memiliki akun? **Sign Up**".
3. **Daftar / Sign Up** (`C0.3`) — back chevron, headline "Nyari jajanan nggak perlu nunggu lewat. Buka **LaperBang**, langsung sikat!". Fields: Nama, Email, Password (same validation ✓). Legal line "Dengan melanjutkan, anda menyetujui **Syarat dan Ketentuan** dan **Kebijakan Privasi** kami." Filled "Sign up" button.

### Customer — Discovery (tab bar: Beranda / Jajan / Pesanan / Akun)
4. **Beranda** (`C0.4`) — greeting row "Hi Axel Sanjiro" + avatar, notification bell & message icons (with badge). Search bar placeholder "mau jajan apa hari ini?". Two promo banner cards ("Pengen Batagor?", "Pengen Es Doger?") with dot pagination. Category shortcut grid: Makanan Berat, Minuman, Cemilan, Makanan Manis. Section "Jajanan di Sekitar": map with vendor pins + legend chips (● Makanan ● Minuman ● Lokasimu). Section "Rekomendasi Jajan": cards with item thumbnail, name, distance, "Buka" pill, price. Tap a vendor → Ringkasan Vendor.
5. **Ringkasan Vendor** (`C0.5`) — full-screen map (back + search overlay, legend chips). Bottom sheet: vendor name + "Navigasi" (blue) and "Order" (orange) buttons; vendor card (photo, ● Buka, address, distance `: 100m`, likes `: 100 Orang Suka ini`); "Mulai Dari: Rp10.000/pori" + Review dots; **Panggil Vendor** (outline, megaphone icon) and **Chat Vendor** (filled, chat icon); "Deskripsi" section.
   - **Panggil Vendor** → 6. **Panggilan Terkirim** (`C0.5a`): map dims behind a sheet — megaphone icon, title "Panggilan Terkirim", copy "Cilok Ipin sudah kami beri tahu dan akan menuju lokasimu. Kami kabari saat vendor mulai berjalan.", amber chip "Menunggu konfirmasi vendor", buttons **Lihat Posisi Vendor** (filled) / **Batalkan Panggilan** (outline).
   - **Navigasi** → 7. **Navigasi ke Vendor** (`C0.6`): map with blue **route polyline** from vendor pin to user pin; sheet shows vendor name + red **Berhenti** button, vendor card, Deskripsi, "Serupa" (similar vendors) section.
   - **Order / vendor card tap** → 8. **Detail Vendor** (`C0.7`): sheet with vendor name + ● Buka + red **Berhenti** (when navigation active), vendor card, filled **Chat Vendor**, "Deskripsi" with "Baca selengkapnya…" truncation, "Bisa dipesan" horizontal scroll cards (thumbnail, name, price; out-of-stock card dimmed with dark **Habis** pill), "Review Pembeli" + **Lihat Semua** with a quoted review card.
   - If vendor is **closed** → 17. **Vendor Tidak Aktif** instead.
6. **Pilih Makanan** (`C0.8`) — nav: back, title = vendor name, heart (favorite). Stats row: ★ rating "4.7(200+)", clock delivery time, truck "**Moving**". Green verified banner "Produk di jajan ini sudah diverifikasi oleh tim LaperBang". Filter chips (**Semua** selected, Minuman…). Menu rows: thumbnail, name, description, price "Rp1.000/Pcs", blue **+** button; sold-out rows dimmed + "Habis" pill, no add button. Sticky bottom bar (blue): box icon "Lihat Pesananku · 2 Item" + "Total: Rp100.000" → opens 9.
7. **Konfirmasi Permintaan / "Pesanan Kamu"** (`C0.9`) — nav: back, title "Pesanan Kamu", heart. Section **Jastipper**: runner card (avatar, name "Shadow Milk", "100+ Mengantar", chat icon). Section **Pesanan Kamu (2 Items)**: rows with thumbnail, name, desc, line total in green, and **+ / − quantity steppers**. Section **Rincian**: line items with per-line subtotals, **Jastipper Fee** Rp10.000, **Admin Fee** Rp6.000, bold **Total** Rp66.000. Filled **Bayar** button → payment sheet.
8. **Modal Metode Pembayaran** (`C0.10`) — modal sheet (✕ close, "LaperBang" title, "Select Payment"): scrollable list with brand logos and captions — Credit/Debit Card, ATM/Bank Transfer, GoPay/other e-Wallets (QR), KlikBCA, BCA KlikPay, ShopeePay/other e-Wallets (QR), OCTO Clicks, Danamon Online Banking, e-Pay BRI, Indomaret, Alfa Group. Choosing **Credit/Debit Card** → 9; others open Midtrans sheet/redirect.
9. **Modal Kartu Kredit/Debit** (`C0.11`) — Midtrans card form: "amount" row with **Rp10,000** right-aligned, hatched **Order ID** strip, fields Email / Phone number / Card number / Expiry date + CVV (half-width), "Midtrans secured payments" trust badges row, dark full-width **PAY NOW ›** bar. Card validation (number grouping, Luhn, expiry format) required before pay enables.
10. **Profil / Akun tab** (`C0.12`) — avatar, name, email. Menu list with chevrons: Riwayat Pesanan, Data Diri, Alamat Antar, Metode Pembayaran, Notifikasi, Bantuan, Tentang LaperBang. Red **Log Out** button in a gray pill. Tab bar with **Akun** active.

### Customer — Orders & support
11. **Status Pesanan** (`C1`) — nav: back; title "Status Pesanan", subtitle "#LB-9021 · Cilok Ipin". Green success banner "✔ **Pesanan terkirim** — Penjual akan segera mengonfirmasi pesananmu." Vertical **stepper**: ✔ Terkirim ke penjual (done, green) → ◯ Disiapkan penjual "Menunggu penjual menyiapkan pesananmu" (current, blue) → Jastipper menuju penjual → Diantar ke kamu → Selesai (future, gray). Two contact cards with **chat** and **phone** buttons: "Cilok Ipin (Penjual) — Hubungi penjual soal pesananmu", "Shadow Milk (Jastipper) — Akan mengantar pesananmu". Summary bar "2 item · termasuk fee Jastipper — **Rp66.000**". Bottom: outline **Lihat Riwayat Pesanan**, red text **Batalkan Pesanan**.
12. **Riwayat Pesanan** (`C2`) — nav: back; title "Riwayat Pesanan", subtitle "Pesanan berjalan & selesai". Filter chips: **Berjalan** (blue, active) / Selesai / Dibatalkan. Order cards: box icon, vendor name, "#LB-9021 · 2 item · Hari ini, 12.40", status pill (Diproses amber / Selesai green / Dibatalkan red), price, trailing link **Lihat Status** or **Pesan Lagi** (Dibatalkan shows Rp0). Section divider "SEBELUMNYA" for older orders.
13. **Chat Penjual** (`C3`) — room screen: back, title "Cilok Ipin" + "● Penjual • Aktif" subtitle, call icon. Blue order chip "#LB-9021 · Cilok Ipin". Date divider pill "HARI INI". Bubbles: **vendor left** (avatar + name label above, white bubble, time inside bottom-right), **customer right** (blue bubble, white text, time + read ✓). Composer: paperclip icon, rounded "Tulis pesan" input, blue circular **send** button; drag indicator at bottom (sheet-hosted). Chat opens from vendor cards and order contact cards.
14. **Notifikasi Kosong (empty)** (`C7`) — nav: back; title "Notifikasi", subtitle "Pembaruan pesananmu". Empty state: blue box icon in tinted circle, "Belum ada notifikasi", caption "Pembaruan status pesanan dan pesan dari penjual akan muncul di sini.", outline button "🔄 Kembali ke Beranda". (Implement the populated notification list behind the same container.)

### Customer — Edge states
15. **Vendor Tidak Aktif** (`C4`) — nav: back; title vendor name, subtitle "Vendor". Card: vendor row + gray pill "**Sedang tutup**"; amber warning banner "⚠ Cilok Ipin belum berjualan hari ini, jadi belum bisa dipesan."; disabled gray button "**Pesan Tidak Tersedia**". Below: "**Vendor serupa yang sedang buka**" list — rows with icon, name, "100 m · Cimol, Cilok", green ● Buka pill, chevron.
16. **Lokasi Tidak Terdeteksi** (`C5`) — search bar over a dimmed map; bottom sheet: orange pin icon in tinted circle, "**Lokasi tidak terdeteksi**", caption "Aktifkan lokasi agar kami bisa menampilkan jajanan di sekitarmu.", filled blue "**Aktifkan Lokasi**" (paper-plane icon) → requests `CLLocationManager` permission, outline "**Pilih Lokasi Manual**" → manual location picker. Tab bar with Jajan active.
17. **Permintaan Gagal (error)** (`C6`) — "Status Pesanan #LB-9021 · Cilok Ipin" header; centered warning icon in amber circle, "**Permintaan gagal dikirim**", caption "Koneksi terputus saat mengirim permintaan ke penjual. Pesananmu belum diproses dan kamu belum dikenai biaya."; bottom filled blue "**Coba Lagi**" + text button "**Kembali ke Beranda**".

### Seller side
18. **Daftar Chat** (`S3`) — seller-side inbox: rows with avatar circle, name (**Alwan**, **Customer Service**, **Siti Rahma**), last-message preview (1 line, truncated), timestamp right ("10.30", "Kemarin", "09.15"), blue unread badge with count on unread rows. Reuse the same row component for the customer's message inbox (bell icon on Beranda).

---

## 4. Key Flows

1. **Auth**: Splash → Sign In ⇄ Sign Up → Beranda (session persisted; Log Out returns to Sign In).
2. **Discovery**: Beranda (map/recommendations) → Ringkasan Vendor → { Panggil Vendor → Panggilan Terkirim → Lihat Posisi Vendor → Navigasi ke Vendor } or { Order → Detail Vendor → Pilih Makanan }.
3. **Ordering**: Pilih Makanan (+ steppers, sticky cart bar) → Pesanan Kamu (Jastipper, rincian, fees) → Bayar → Metode Pembayaran → (Card form → PAY NOW | Midtrans sheet) → Status Pesanan.
4. **Failure/edge**: payment or send failure → Permintaan Gagal → Coba Lagi retries; closed vendor → Vendor Tidak Aktif → similar vendors; no GPS → Lokasi Tidak Terdeteksi → Aktifkan Lokasi / Pilih Lokasi Manual.
5. **Tracking & chat**: Status Pesanan stepper advances live (poll/subscribe via `OrderService`); contact cards deep-link into Chat Penjual; Riwayat Pesanan filters by Berjalan/Selesai/Dibatalkan with Pesan Lagi re-ordering.
6. **Notifications**: order state changes and vendor chat messages produce notifications; empty state per `C7`.

---

## 5. Mock Data

Seed an in-memory catalog matching the mockups so every screen is populated on first run:
- Vendors: **Cilok Ipin** (Cilok, "Jl. Kebayoran lama RT.01/…", 100 m, ★4.7 (200+), 100 likes, "Mulai dari Rp10.000/pori", Buka; plus a closed twin for the C4 state), **Cimol Bojot AA** (Cimol/Cilok, 100 m, Buka), **Somay Hoki** (Somay/Batagor, 230 m, Buka), **Es Doger Mang Ujang**, **Kebab Farhan**.
- Menu items: Cilok Mozarela Rp1.000/Pcs, Cilok Sosis Rp1.000/Pcs, Cilok Ikan Rp1.000/Pcs (Habis) — description "Pedas manis".
- Jastipper: **Shadow Milk**, "100+ Mengantar". Fees: Jastipper Rp10.000, Admin Rp6.000.
- Orders: `#LB-9021` Cilok Ipin 2 item Rp66.000 (Diproses), `#LB-8874` Es Doger Rp16.000 (Selesai), `#LB-8810` Kebab Farhan Rp42.000 (Selesai), `#LB-8702` Somay Hoki (Dibatalkan, Rp0).
- Chat: vendor "Halo kak, ada yang bisa dibantu?" / customer "Cilok mozarela ada?" / vendor "Ada kak, mau berapa?" with times 10.30–10.31; inbox previews from `S3`.
- User: **Axel Sanjiro**, axel@binus.ac.id.

---

## 6. Acceptance Checklist

- [ ] All 21 screens implemented and navigable; each visually matches its mockup in `ui/`
- [ ] Tab bar (Beranda/Jajan/Pesanan/Akun) with correct active states across screens
- [ ] Map screens: pins, legend chips, route polyline, bottom-sheet drag behavior
- [ ] Quantity steppers, cart total, and fee math (items + Jastipper + Admin) are computed live, not hardcoded
- [ ] IDR currency & Indonesian date formatting correct everywhere
- [ ] Form validation (email ✓, password toggle), card form validation
- [ ] Empty (C7), error (C6), closed-vendor (C4), and no-location (C5) states reachable from real conditions, not just static routes
- [ ] Order stepper advances through the 5 states; Batalkan Pesanan moves order to Dibatalkan
- [ ] Chat: send appends an optimistic bubble with read check; inbox badge updates
- [ ] Clean build (`xcodebuild build`) with no warnings for force-unwraps in navigation logic
