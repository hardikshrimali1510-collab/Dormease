# DormEase - Firebase Firestore Database Architecture & Migration Report

This report provides the complete database schema, collection structure, and data models for **DormEase (Dormitory Management System)** built in Flutter, ready to be used with Google Firebase Cloud Firestore.

---

## 1. Firestore Collection Architecture

Cloud Firestore is configured as a NoSQL document database. The database is organized into the following top-level collections:

| Collection Name | Document ID | Description |
| :--- | :--- | :--- |
| `users` | `userId` (Auth UID or custom ID) | Stores student and admin profile information, contact details, role, and dues. |
| `rooms` | `roomId` | Stores dormitory rooms, pricing tiers, facilities, and bed availability. |
| `bookings` | `bookingId` | Stores room booking requests, packages, dates, and approval status. |
| `payments` | `paymentId` | Stores fee payment transactions, methods, and receipts. |
| `complaints` | `complaintId` | Stores maintenance tickets raised by students. |
| `notices` | `noticeId` | Stores broadcast notices and hostel rules from admins. |
| `attendance` | `recordId` | Stores student attendance logs (Present/Absent/Late). |
| `visitors` | `visitorId` | Stores guest and visitor check-in logs. |
| `notifications` | `notificationId` | Stores in-app user notifications. |

---

## 2. Detailed Document Schemas

### A. `users` Collection
- **Document ID**: Unique user ID (e.g. Firebase Auth UID)
- **Fields**:
  - `id`: `String`
  - `name`: `String`
  - `email`: `String`
  - `password`: `String` (or managed via Firebase Auth)
  - `role`: `String` (`'student'` or `'admin'`)
  - `rollNumber`: `String?` (e.g. `'DE-2023-104'`)
  - `phone`: `String?`
  - `roomNumber`: `String?`
  - `block`: `String?` (e.g. `'Block B'`)
  - `address`: `String?`
  - `emergencyContact`: `String?`
  - `guardianName`: `String?`
  - `guardianPhone`: `String?`
  - `attendancePercentage`: `number` (e.g. `92.0`)
  - `messDues`: `number` (e.g. `0.0`)
  - `status`: `String` (`'Active'`, `'Inactive'`, `'Pending'`)

### B. `rooms` Collection
- **Document ID**: Unique room ID
- **Fields**:
  - `id`: `String`
  - `roomNumber`: `String` (e.g. `'302'`)
  - `block`: `String` (e.g. `'Block B'`)
  - `floor`: `number`
  - `category`: `String` (`'standard'`, `'deluxe'`, `'premium'`)
  - `totalBeds`: `number`
  - `occupiedBeds`: `number`
  - `priceHourly6`: `number`
  - `priceHourly12`: `number`
  - `priceHourly24`: `number`
  - `priceMonthly`: `number`
  - `price6Months`: `number`
  - `priceYearly`: `number`
  - `facilities`: `Array<String>` (e.g. `['AC', 'WiFi', 'Attached Bathroom']`)
  - `description`: `String`
  - `rules`: `String`
  - `imageUrl`: `String`
  - `status`: `String` (`'available'`, `'partiallyOccupied'`, `'full'`, `'maintenance'`)

### C. `bookings` Collection
- **Document ID**: Unique booking ID
- **Fields**:
  - `id`: `String`
  - `studentId`: `String`
  - `studentName`: `String`
  - `roomId`: `String`
  - `roomNumber`: `String`
  - `package`: `String` (`'hourly6'`, `'hourly12'`, `'hourly24'`, `'monthly'`, `'sixMonths'`, `'yearly'`)
  - `totalAmount`: `number`
  - `status`: `String` (`'pending'`, `'approved'`, `'rejected'`, `'active'`, `'completed'`)
  - `createdAt`: `Timestamp`
  - `startDate`: `Timestamp`
  - `endDate`: `Timestamp`

### D. `payments` Collection
- **Document ID**: Unique payment ID
- **Fields**:
  - `id`: `String`
  - `studentId`: `String`
  - `studentName`: `String`
  - `bookingId`: `String?`
  - `title`: `String` (e.g. `'Room Booking Fee'`, `'Mess Dues'`)
  - `amount`: `number`
  - `method`: `String` (`'upi'`, `'cash'`, `'cheque'`, `'bankTransfer'`, `'card'`)
  - `status`: `String` (`'successful'`, `'pending'`, `'failed'`)
  - `date`: `Timestamp`
  - `transactionId`: `String`

### E. `complaints` Collection
- **Document ID**: Unique complaint ID
- **Fields**:
  - `id`: `String`
  - `studentId`: `String`
  - `studentName`: `String`
  - `roomNumber`: `String`
  - `category`: `String` (`'wifi'`, `'electrical'`, `'plumbing'`, `'furniture'`, `'cleaning'`, `'ac'`, `'other'`)
  - `title`: `String`
  - `description`: `String`
  - `priority`: `String` (`'Low'`, `'Medium'`, `'High'`, `'Urgent'`)
  - `status`: `String` (`'pending'`, `'inProgress'`, `'resolved'`, `'rejected'`)
  - `createdAt`: `Timestamp`

### F. `notices` Collection
- **Document ID**: Unique notice ID
- **Fields**:
  - `id`: `String`
  - `title`: `String`
  - `description`: `String`
  - `category`: `String` (`'general'`, `'maintenance'`, `'mess'`, `'hostelRules'`)
  - `date`: `Timestamp`
  - `author`: `String`

---

## 3. Current Project Setup Status
- **Firebase Core & Firestore**: Installed (`firebase_core: ^3.15.2`, `cloud_firestore: ^5.6.1`).
- **Initialization**: Configured in `main.dart` with `Firebase.initializeApp()`.
- **Goal**: Ready for `DormService` to transition from in-memory lists (`List<UserModel>`, `List<RoomModel>`, etc.) to real-time Cloud Firestore streams and futures.
