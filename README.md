# CityBus Go — mobile app (new build from the Figma design)

Flutter app for passengers and conductors, built fresh from the Figma file
"CityBus Go — App UI". It runs on sample data, so every screen works without the backend.

## Run it in Android Studio (first time)
1. Double-click `setup.bat` (or run `flutter create --platforms=android .` then `flutter pub get` in this folder).
2. In Android Studio: **File > Open** and pick this folder.
3. Choose an emulator or a phone in the device list and press **Run**.

## What's inside
| Figma | Screen | File |
|---|---|---|
| P1 / C1 | Sign in (Passenger / Conductor switch) | `lib/screens/auth/sign_in_screen.dart` |
| P2 | Create account | `lib/screens/auth/create_account_screen.dart` |
| P3 | Verify phone (6-digit code) | `lib/screens/auth/verify_phone_screen.dart` |
| P4 / C5 | Reset password | `lib/screens/auth/reset_password_screen.dart` |
| P5 | Home | `lib/screens/passenger/home_tab.dart` |
| P6 | Choose a bus | `lib/screens/passenger/choose_bus_screen.dart` |
| P7 | Live tracking | `lib/screens/passenger/live_tracking_screen.dart` |
| P8 | Choose seat | `lib/screens/passenger/choose_seat_screen.dart` |
| P9 | Payment (5-minute seat hold) | `lib/screens/passenger/payment_screen.dart` |
| P10 | Ticket with QR code | `lib/screens/passenger/ticket_screen.dart` |
| P11 | My tickets | `lib/screens/passenger/my_tickets_tab.dart` |
| P12 | Live map | `lib/screens/passenger/live_map_tab.dart` |
| P13 | Notifications | `lib/screens/passenger/notifications_screen.dart` |
| P14 | Profile and sign out | `lib/screens/passenger/profile_tab.dart` |
| C2–C4 | Register as conductor, bus & route, waiting for approval | `lib/screens/conductor/register_screens.dart` |
| C6 | Trip dashboard | `lib/screens/conductor/trip_dashboard_tab.dart` |
| C7 | Update seats | `lib/screens/conductor/update_seats_tab.dart` |
| C8 | Issue ticket | `lib/screens/conductor/issue_ticket_screen.dart` |
| C9 | Scan ticket (simulated camera) | `lib/screens/conductor/scan_ticket_screen.dart` |
| C10 | Trip timeline / confirm departure | `lib/screens/conductor/trip_timeline_screen.dart` |
| C11 | Today's sales | `lib/screens/conductor/sales_tab.dart` |

- Design tokens (colours, text styles): `lib/core/theme.dart`
- Shared components (buttons, inputs, chips, seat map, map, QR): `lib/widgets/`
- Sample data and app logic: `lib/data/app_state.dart`

## Demo tips
- Sign-in fields are pre-filled; just press **Sign in**. Use the switch for conductor mode.
- Booking: Home > a bus > Book a seat > pick a green seat > Continue > Pay. The seat then shows as Booked
  in conductor mode too (Seats tab), and the conductor's Scan tab "reads" that ticket.
- Codes on the verify / reset screens: type any 6 digits.

## Next steps (connecting the real system)
- Replace the methods in `AppState` with calls to the Go REST API and WebSocket.
- Real camera scanning: add `mobile_scanner`. Real QR codes: add `qr_flutter`. Real map: add `google_maps_flutter`.
- Payments: PayHere SDK on the payment screen.

Only the Flutter SDK is used (no extra packages). Font: Plus Jakarta Sans (SIL Open Font License, `assets/fonts/OFL.txt`).
