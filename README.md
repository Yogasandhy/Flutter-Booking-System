# Flutter + GetX Firebase Booking Prototype

End-to-end 1-to-1 tutoring booking flow built with Flutter 3.x, GetX, and Firebase (Auth + Firestore).

Key features
- Email/password auth with role selection (parent or tutor)
- Tutor publishes availability windows (UTC in Firestore, local display)
- Parent searches tutors, picks a slot, creates booking
- Real-time updates for both parent (bookings) and tutor (sessions)
- Cancel/Rebook flow (free cancellation ≥24h before start)

## Tech
- Flutter 3.x, GetX
- Firebase Auth, Cloud Firestore
- google_fonts, intl
 - google_fonts, intl, get_storage (for theme preference)

## Structure
```
lib/
	core/
		app_binding.dart
		app_routes.dart
	data/
		datasources/firestore_service.dart
		models/
			user_model.dart
			tutor_model.dart
			availability_model.dart
			session_model.dart
			booking_model.dart
		repositories/
			tutor_repository.dart
			booking_repository.dart
	presentation/
		controllers/
			auth_controller.dart
			tutor_controller.dart
			booking_controller.dart
		pages/
			login_page.dart
			dashboard_page.dart
			tutor_list_page.dart
			tutor_detail_page.dart
			my_bookings_page.dart
			tutor_dashboard_page.dart
			availability_page.dart
			tutor_sessions_page.dart
		widgets/
			booking_card.dart
			slot_tile.dart
	utils/
		time_utils.dart
	main.dart
```

## Firestore Data Model
- users/{uid}: role, name, email, timezone
- tutors/{tutorId}: userId, name, subject, timezone
- tutors/{tutorId}/availability/{windowId}: startUTC, endUTC, capacity, status
- sessions/{sessionId}: tutorId, startUTC, endUTC, status, capacity
- bookings/{bookingId}: sessionId, tutorId, parentId, studentName, startUTC, endUTC, status, createdAt, clientRequestId

Times are stored as Firestore Timestamps in UTC; UI displays local time.

## Firestore Rules (simplified)
Put this in your rules when deploying:
```
rules_version = '2';
service cloud.firestore {
	match /databases/{database}/documents {
		function isAuthed() { return request.auth != null; }
		match /users/{uid} { allow read, write: if isAuthed(); }
		match /tutors/{tutorId} {
			allow read, write: if isAuthed();
			match /availability/{windowId} { allow read, write: if isAuthed(); }
		}
		match /sessions/{sessionId} { allow read, write: if isAuthed(); }
		match /bookings/{bookingId} { allow read, write: if isAuthed(); }
	}
}
```

## Setup
1) Create a Firebase project, enable Email/Password auth.
2) Add Android (and optionally iOS/web) apps and download configs (google-services.json, GoogleService-Info.plist).
3) Ensure `lib/firebase_options.dart` is present (already scaffolded here).
4) Install deps:
	 - In terminal:
		 - flutter pub get
5) Run the app on a device/emulator.

Notes
- First sign-in creates the user; if role = tutor, a tutors/{uid} doc is auto-created for discovery.
- For demo, sign in as a tutor to publish availability, then sign in as a parent to book.

## Demo Flow
1) Tutor logs in (role = Tutor) → Tutor Dashboard → Publish Availability → View Sessions.
2) Parent logs in (role = Parent) → Dashboard → Tutors → Pick tutor → Select slot → Confirm booking.
3) Parent opens My Bookings → sees real-time status; Cancel/Rebook as needed.
4) Tutor sees sessions update in real time.

## Booking Logic & Realtime Flow

This section explains the end-to-end data flow and realtime sync between Parent and Tutor.

### 1) Tutor publishes availability
- Path: `tutors/{tutorId}/availability/{windowId}`
- Fields: `startUTC`, `endUTC`, `capacity: 1`, `status: "open"`
- Parent sees these open windows in real time on Tutor Detail.

### 2) Parent views and selects slot
- Parent navigates to `/tutors/:id`, sees slots with `status = open`.
- Times are shown in local timezone (stored as UTC, converted on display).
- Tapping Book opens a confirmation bottom sheet with details (tutor name, local time, student name input).

### 3) Booking creation (Firestore transaction)
The app creates a booking atomically to keep data consistent:
1. Re-check availability is still `open`.
2. Create or ensure a `sessions/{sessionId}` document:
	 - `{ tutorId, startUTC, endUTC, capacity: 1, status: "scheduled" }`
3. Create `bookings/{bookingId}` document:
	 - `{ sessionId, tutorId, parentId, studentName, startUTC, endUTC, status: "confirmed", createdAt, clientRequestId }`
4. Update `tutors/{tutorId}/availability/{windowId}.status = "closed"`.
5. Commit; show success snackbar (with a mock "Add to Calendar").

Implemented in code:
- Controller: `presentation/controllers/booking_controller.dart` (createBooking)
- Repository: `data/repositories/booking_repository.dart` (transaction + writes)

### 4) Realtime updates
- Parent: `/bookings` list updates live; slot disappears from Tutor Detail (now `closed`).
- Tutor: `/sessions` updates live; dashboard counters reflect new sessions.
- Powered by Firestore `snapshots()` everywhere we list sessions/bookings/availability.

### 5) Cancellation
- Who: Parent cancels own bookings; Tutor cancels sessions.
- Effects:
	1. `bookings/{bookingId}.status = "cancelled"`
	2. `sessions/{sessionId}.status = "cancelled"` for 1-to-1
	3. Re-open availability when applicable: `tutors/{tutorId}/availability/{windowId}.status = "open"`
- Realtime UI:
	- Parent: booking moves to Cancelled tab; Tutor: session removed/cancelled.
- Implemented in code:
	- Parent: `BookingController.cancelBooking`
	- Tutor: `TutorController.cancelSessionAndBookings`
	- Repo: `BookingRepository.cancelBookingsBySession`
- UX: Confirmation dialogs added before cancel; snackbars on success.

### 6) Rebooking
- Parent opens `My Bookings → Cancelled` and taps Rebook → routed to Tutor Detail → select a different open slot → same transaction flow as above.

### 7) Timezone
- All timestamps stored in UTC; displayed via `TimeUtils.formatLocal`.
- `users/{uid}.timezone` can be stored for future precision; current demo converts using device locale.

### 8) Acceptance
- Parent: create, view, cancel bookings.
- Tutor: publish availability, cancel sessions.
- Realtime without manual refresh.
- Availability automatically open/close.
- Transaction guarantees consistency.
- UI feedback: confirmation dialogs, progress bars where applicable, snackbars.

## UI Guidelines
- Material 3 with Poppins typography (Google Fonts)
- Light and Dark themes
	- Seed color: #4CAF50 (Material 3 dynamic tones)
	- Theme preference persisted locally (get_storage)
	- Toggle in Profile → Preferences → Dark mode

## Dark Mode
The app supports system, light, and dark modes. In this prototype we expose a simple Dark mode toggle in Profile.

Implementation highlights:
- `ThemeController` manages `ThemeMode` and persists it in `GetStorage`.
- `GetMaterialApp` is wrapped with `GetX<ThemeController>` to reactively apply `themeMode`.
- Both `theme` and `darkTheme` use `ColorScheme.fromSeed` with Material 3.

## Troubleshooting
- If no tutors appear, log in as a tutor first (this creates tutors/{uid}).
- Ensure Firebase Auth/Firestore enabled and configs match your project.
- Use UTC when writing times; the app converts to local for display.

