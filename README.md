# 🏢 DormEase – Smart Hostel Management System

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-Framework-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Dart-Language-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart"/>
  <img src="https://img.shields.io/badge/Firebase-Backend-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" alt="Firebase"/>
  <img src="https://img.shields.io/badge/Cloud%20Firestore-Database-FF6F00?style=for-the-badge&logo=firebase&logoColor=white" alt="Firestore"/>
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20Web-34A853?style=for-the-badge" alt="Platform"/>
</p>

<p align="center">
  <strong>A Smart, Modern and Centralized Hostel Management Solution</strong>
</p>

<p align="center">
  DormEase is a Flutter-based hostel management application designed to simplify and digitalize hostel operations by connecting students and hostel administrators through a centralized platform.
</p>

---

## 📌 Table of Contents

- [About the Project](#-about-the-project)
- [Problem Statement](#-problem-statement)
- [Project Objectives](#-project-objectives)
- [Key Features](#-key-features)
- [Student Module](#-student-module)
- [Admin Module](#-admin-module)
- [Authentication System](#-authentication-system)
- [Technology Stack](#-technology-stack)
- [Application Architecture](#-application-architecture)
- [Project Structure](#-project-structure)
- [Database and Backend](#-database-and-backend)
- [User Interface and Design](#-user-interface-and-design)
- [Installation and Setup](#-installation-and-setup)
- [Firebase Configuration](#-firebase-configuration)
- [Running the Application](#-running-the-application)
- [Demo Accounts](#-demo-accounts)
- [Application Workflow](#-application-workflow)
- [Future Enhancements](#-future-enhancements)
- [Advantages](#-advantages)
- [Limitations](#-limitations)
- [Contributing](#-contributing)
- [License](#-license)
- [Developer](#-developer)

---

## 📖 About the Project

**DormEase** is a smart hostel and dormitory management application developed using Flutter and Firebase.

The application provides a centralized digital platform where students can access hostel-related services and administrators can manage day-to-day hostel activities.

Traditional hostel management often involves paperwork, manual record maintenance, communication gaps, and time-consuming administrative procedures.

DormEase aims to reduce these problems by providing a user-friendly digital solution.

The application consists of two major user modules:

1. **Student Portal:** Allows students to explore rooms, manage bookings, check attendance, view payments, submit complaints, access notices, and manage their profiles.
2. **Admin Panel:** Allows hostel administrators to manage students, rooms, bookings, payments, attendance, complaints, mess schedules, visitors, notices, and reports.

The application uses Flutter for its user interface and Firebase services for authentication and cloud database connectivity.

### Project Information

| Information | Details |
|---|---|
| Project Name | DormEase |
| Project Type | Hostel Management System |
| Application Type | Flutter Application |
| Frontend | Flutter |
| Programming Language | Dart |
| Backend Services | Firebase |
| Authentication | Firebase Authentication |
| Database | Cloud Firestore |
| UI Framework | Material Design 3 |
| Project Version | 1.0.0 |
| Repository | GitHub |

---

## 🎯 Problem Statement

Traditional hostel management systems face several challenges:

- Manual maintenance of student records.
- Difficulty managing room allocations.
- Lack of centralized booking information.
- Time-consuming payment verification.
- Inefficient complaint management.
- Communication gaps between students and administrators.
- Difficulty maintaining attendance records.
- Manual management of hostel notices and announcements.
- Lack of organized visitor records.

DormEase addresses these challenges by introducing a centralized hostel management platform that makes hostel operations more organized, accessible, and efficient.

---

## 🚀 Project Objectives

The main objectives of DormEase are:

1. To digitalize hostel management activities.
2. To provide separate interfaces for students and administrators.
3. To simplify room discovery and booking management.
4. To maintain organized student information.
5. To provide a centralized payment tracking system.
6. To simplify complaint submission and resolution tracking.
7. To provide digital attendance management.
8. To manage hostel mess information and meal schedules.
9. To improve communication through notices and notifications.
10. To provide administrators with better control over hostel operations.

---

## ✨ Key Features

### General Features

- Modern and responsive user interface.
- Separate Student and Admin dashboards.
- Firebase Authentication integration.
- Cloud Firestore database integration.
- Animated splash screen.
- Centralized navigation system.
- Global search functionality.
- Notification indicators.
- User profile management.
- Logout functionality.
- Material Design 3 interface.
- Desktop sidebar navigation.
- Mobile drawer navigation.

### Student Features

- Student dashboard.
- Room browsing and availability.
- Room booking management.
- Assigned room information.
- Payment and dues tracking.
- Attendance records.
- Complaint management.
- Mess menu information.
- Hostel notices and announcements.
- Visitor-related information.
- Student profile management.
- Notifications and settings.

### Administrator Features

- Admin dashboard.
- Student management.
- Room and bed management.
- Booking request management.
- Payment verification.
- Complaint management.
- Attendance management.
- Mess management.
- Notice publishing.
- Visitor management.
- Hostel rules management.
- Reports and analytics.
- Admin settings.

---

## 👨‍🎓 Student Module

The Student Portal is designed to provide students with easy access to their hostel-related information and services.

### 1. Student Dashboard

The dashboard provides students with a centralized overview of their hostel activities.

It acts as the main entry point for accessing different student services.

Features include:

- Student dashboard overview.
- Quick navigation to important modules.
- Hostel-related information.
- Notifications and updates.
- Access to room and booking sections.

### 2. My Room

Allows students to view information about their currently assigned hostel room.

Features:

- Assigned room details.
- Room number.
- Hostel block information.
- Room category.
- Room-related amenities.
- Room information overview.

### 3. Find a Room

Allows students to explore available hostel rooms.

Features:

- Room listing.
- Room number and block information.
- Room category.
- Monthly room pricing.
- Room availability information.
- Room browsing and booking access.

### 4. My Bookings

Provides students with information about their room booking requests.

Features:

- Booking history.
- Booking details.
- Booking status.
- Check-in information.
- Check-out information.
- Booking approval tracking.

### 5. Notices and Announcements

Allows students to stay informed about hostel-related announcements.

Features:

- Hostel announcements.
- Maintenance notices.
- Important updates.
- Mess-related announcements.
- Notice categories.
- Priority-based notices.

### 6. Complaints and Repairs

Provides students with a way to report hostel-related problems.

Features:

- Complaint submission.
- Complaint categories.
- Complaint description.
- Priority selection.
- Complaint status tracking.
- Assigned maintenance staff information.
- Administrator responses.

### 7. My Attendance

Provides access to student attendance information.

Features:

- Attendance history.
- Daily attendance records.
- Monthly attendance information.
- Attendance percentage overview.

### 8. Payments and Dues

Provides students with access to hostel payment information.

Features:

- Hostel fee information.
- Mess dues.
- Payment history.
- Transaction information.
- Payment status.
- Payment receipts and related information.

### 9. Mess Management

Allows students to access mess-related information.

Features:

- Daily meal schedule.
- Breakfast menu.
- Lunch menu.
- Snacks menu.
- Dinner menu.
- Mess subscription fee information.

### 10. My Profile

Allows students to view and manage their personal information.

Profile information includes:

- Student name.
- Email address.
- Roll number.
- Phone number.
- Room number.
- Hostel block.
- Address.
- Guardian information.
- Emergency contact information.

### 11. Notifications

Provides students with important alerts and updates.

Features:

- Booking notifications.
- Payment updates.
- Complaint updates.
- Hostel announcements.
- Notification indicators.

### 12. Settings

Provides access to application preferences and student-related settings.

---

## 🛡️ Admin Module

The Admin Panel is designed for hostel administrators and wardens to manage hostel operations from a centralized dashboard.

### 1. Admin Dashboard

Provides an overview of hostel activities.

Features:

- Hostel management overview.
- Quick access to administrative modules.
- Student and room management navigation.
- Booking and payment management navigation.
- Reports and analytics access.

### 2. Student Management

Allows administrators to manage student records.

Features:

- Student information.
- Student records.
- Contact information.
- Room assignments.
- Student status information.

### 3. Room Management

Allows administrators to manage hostel rooms and their availability.

Features:

- Room records.
- Room numbers.
- Hostel blocks.
- Room categories.
- Bed information.
- Room availability management.

### 4. Booking Requests

Allows administrators to manage student room booking requests.

Features:

- View booking requests.
- Review booking information.
- Approve booking requests.
- Reject booking requests.
- Track booking statuses.

### 5. Payment Management

Allows administrators to review and manage hostel payments.

Features:

- Student payment information.
- Payment records.
- Transaction IDs.
- Payment verification.
- Payment status.
- Administrator payment notes.

### 6. Complaint Management

Allows administrators to manage student complaints.

Features:

- View submitted complaints.
- Complaint categories.
- Complaint priority.
- Assign maintenance staff.
- Update complaint status.
- Provide administrator responses.
- Track complaint resolution.

### 7. Attendance Management

Provides administrators with attendance management functionality.

Features:

- Student attendance records.
- Daily attendance logs.
- Attendance information.
- Attendance monitoring.

### 8. Mess Management

Allows administrators to manage hostel mess information.

Features:

- Daily meal schedules.
- Breakfast menu.
- Lunch menu.
- Snacks menu.
- Dinner menu.
- Monthly mess subscription fee.

### 9. Notice Management

Allows administrators to publish hostel announcements.

Features:

- Create hostel notices.
- Add notice descriptions.
- Select notice categories.
- Set notice priorities.
- Publish important announcements.

### 10. Visitor Management

Provides visitor-related management functionality.

Features:

- Visitor information.
- Visitor contact details.
- Student-related visitor records.
- Visit date and time.
- Visit purpose.
- Visitor approval status.

### 11. Hostel Rules and Regulations

Provides access to hostel policies and rules.

Examples include:

- Hostel entry and night curfew.
- Visitor and guest policies.
- Quiet hours and decorum.
- Hostel discipline and regulations.

### 12. Reports and Analytics

Provides administrative access to hostel reporting and analytical information.

Features:

- Hostel occupancy information.
- Financial reporting.
- Student-related statistics.
- Administrative reports.

### 13. Admin Settings

Provides access to administrative configuration and application settings.

---

## 🔐 Authentication System

DormEase includes an authentication system with separate access for students and administrators.

### Authentication Screens

- Splash Screen.
- Login Screen.
- Student Registration Screen.
- Forgot Password Screen.
- Reset Password Screen.

### Student Authentication

Student authentication uses Firebase Authentication.

Student registration includes:

- Full name.
- Email address.
- Password.
- Roll number.
- Phone number.
- Emergency contact.

The application currently restricts student email addresses to the `@dormease.com` domain.

Student profile information is stored in the Firestore `users` collection.

### Admin Authentication

The application includes a separate administrator login flow for the hostel administration panel.

The administrator role provides access to administrative modules.

**Important:** The current repository contains hardcoded administrator credential checks for demonstration purposes. These should be replaced with secure server-side role authorization before production deployment.

---

## 🛠️ Technology Stack

The following technologies and tools are used in DormEase.

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application development |
| Dart | Application programming language |
| Firebase Core | Firebase initialization |
| Firebase Authentication | User authentication |
| Cloud Firestore | Cloud database |
| Material Design 3 | User interface components |
| Cupertino Icons | Icon library |
| Android Studio | Development environment |
| Visual Studio Code | Code editor |
| Git | Version control |
| GitHub | Source code hosting |

### Flutter Packages

The project uses the following dependencies:

```yaml
dependencies:
  flutter:
    sdk: flutter

  cupertino_icons: ^1.0.8
  firebase_core: ^5.1.0
  cloud_firestore: ^7.1.0
  firebase_auth: ^7.0.1

dev_dependencies:
  flutter_test:
    sdk: flutter

  flutter_lints: ^6.0.0
```

---

## 🏗️ Application Architecture

DormEase follows a modular application structure to separate different responsibilities.

### Main Components

**1. Presentation Layer**

Responsible for displaying the application interface.

Includes:

- Authentication screens.
- Student screens.
- Admin screens.
- Reusable widgets.
- Application theme.

**2. Service Layer**

Responsible for application operations and business logic.

The `DormService` handles:

- User authentication operations.
- Student information.
- Room information.
- Booking information.
- Payment information.
- Complaint information.
- Attendance information.
- Notice information.
- Visitor information.
- Notification information.

**3. Data Layer**

Responsible for application data and storage.

Includes:

- Firebase Authentication.
- Cloud Firestore.
- LocalStore.
- Application data models.

### Architecture Flow

```text
             DormEase Application
                      |
          -------------------------
          |                       |
      Student Portal          Admin Panel
          |                       |
          -------------------------
                      |
               DormService
                      |
          -------------------------
          |                       |
    Firebase Services          LocalStore
          |
    ------------------
    |                |
Firebase Auth    Cloud Firestore
```

---

## 📁 Project Structure

The repository follows a modular Flutter project structure.

```text
Dormease/
│
├── android/
│   └── Android platform configuration
│
├── ios/
│   └── iOS platform configuration
│
├── linux/
│   └── Linux platform configuration
│
├── macos/
│   └── macOS platform configuration
│
├── web/
│   └── Web platform configuration
│
├── windows/
│   └── Windows platform configuration
│
├── lib/
│   │
│   ├── main.dart
│   ├── firebase_options.dart
│   │
│   ├── models/
│   │   ├── attendance_model.dart
│   │   ├── booking_model.dart
│   │   ├── complaint_model.dart
│   │   ├── mess_model.dart
│   │   ├── notice_model.dart
│   │   ├── notification_model.dart
│   │   ├── payment_model.dart
│   │   ├── room_model.dart
│   │   ├── user_model.dart
│   │   └── visitor_model.dart
│   │
│   ├── screens/
│   │   │
│   │   ├── auth/
│   │   │   ├── splash_screen.dart
│   │   │   ├── login_screen.dart
│   │   │   ├── signup_screen.dart
│   │   │   ├── forgot_password_screen.dart
│   │   │   └── reset_password_screen.dart
│   │   │
│   │   ├── student/
│   │   │   ├── student_shell.dart
│   │   │   ├── student_home_dashboard.dart
│   │   │   ├── my_room_screen.dart
│   │   │   ├── room_listing_screen.dart
│   │   │   ├── my_bookings_screen.dart
│   │   │   ├── my_payments_screen.dart
│   │   │   ├── student_attendance_screen.dart
│   │   │   ├── student_complaints_screen.dart
│   │   │   ├── student_mess_screen.dart
│   │   │   ├── student_notifications_screen.dart
│   │   │   ├── student_profile_screen.dart
│   │   │   ├── student_settings_screen.dart
│   │   │   └── notices_screen.dart
│   │   │
│   │   └── admin/
│   │       ├── admin_shell.dart
│   │       ├── admin_dashboard_screen.dart
│   │       ├── admin_students_screen.dart
│   │       ├── admin_rooms_screen.dart
│   │       ├── admin_booking_requests_screen.dart
│   │       ├── admin_payments_screen.dart
│   │       ├── admin_complaints_screen.dart
│   │       ├── admin_attendance_screen.dart
│   │       ├── admin_mess_screen.dart
│   │       ├── admin_notices_screen.dart
│   │       ├── admin_visitors_screen.dart
│   │       ├── admin_rules_screen.dart
│   │       ├── admin_reports_screen.dart
│   │       └── admin_settings_screen.dart
│   │
│   ├── services/
│   │   ├── dorm_service.dart
│   │   └── local_store.dart
│   │
│   ├── theme/
│   │   └── app_theme.dart
│   │
│   └── widgets/
│       ├── confirmation_dialog.dart
│       ├── notification_badge.dart
│       └── dormease_logo_widget.dart
│
├── test/
│   └── Flutter test files
│
├── pubspec.yaml
├── pubspec.lock
├── firebase.json
├── analysis_options.yaml
└── README.md
```

*Note: The structure above highlights the principal source files and modules. Additional files may exist in the repository.*

---

## 🔥 Database and Backend

DormEase uses Firebase services for backend functionality.

### Firebase Authentication

Firebase Authentication is used for student account registration and login.

Main responsibilities:

- Student account creation.
- Student login.
- Authentication management.
- Firebase user identification.

### Cloud Firestore

Cloud Firestore is used for cloud-based application data.

The current implementation includes:

**Users Collection**

Stores student and administrator profile information.

Example:

```json
{
  "id": "firebase_user_id",
  "name": "Student Name",
  "email": "student@dormease.com",
  "role": "student",
  "rollNumber": "DE-2023-104",
  "phone": "9876543210",
  "roomNumber": "Unassigned",
  "block": "Unassigned",
  "status": "Active"
}
```

**Rooms Collection**

Used for storing room information.

Room data includes:

- Room ID.
- Room number.
- Hostel block.
- Room category.
- Pricing.
- Availability-related information.

The application subscribes to Firestore room updates through a real-time snapshot listener.

### Local Data Storage

The application also uses a local storage service for registered user information.

Some application modules are initialized with sample or demonstration data.

Therefore, not every module should be assumed to be fully synchronized with Firestore.

---

## 🎨 User Interface and Design

DormEase uses a modern and clean user interface based on Material Design 3.

### Design System

The application uses a blue and navy-based color palette.

| Color | Hex Code | Usage |
|---|---|---|
| Primary Blue | `#2563EB` | Primary buttons and highlights |
| Background | `#EAEFF5` | Application background |
| Surface | `#F8FAFC` | Cards and surfaces |
| Dark Navy | `#0F172A` | Sidebar and headings |
| Slate | `#475569` | Secondary text |
| Border | `#E2E8F0` | Card and input borders |

### Responsive Layout

The application provides different navigation layouts depending on screen size.

**Desktop Layout**

- Fixed left sidebar.
- Compact top navigation header.
- Main content area.
- Global search.
- Notification indicators.
- User profile information.

**Mobile Layout**

- App bar navigation.
- Drawer-based sidebar.
- Main content area.
- Search access.
- Notification access.

### Splash Screen

DormEase includes an animated splash screen featuring:

- Application branding.
- Logo fade-in animation.
- Logo scale animation.
- Shimmer highlight effect.
- Loading indicator.
- Animated subtitle transitions.
- Smooth transition to login.

---

## ⚙️ Installation and Setup

Follow these steps to run DormEase on your local machine.

### Prerequisites

Install the following tools:

1. Flutter SDK.
2. Dart SDK (included with Flutter).
3. Android Studio or Visual Studio Code.
4. Git.
5. Android Emulator or physical Android device.
6. Firebase project.

### Step 1: Clone the Repository

Open your terminal and execute:

```bash
git clone https://github.com/hardikshrimali1510-collab/Dormease.git
```

### Step 2: Navigate to the Project

```bash
cd Dormease
```

### Step 3: Install Dependencies

```bash
flutter pub get
```

### Step 4: Check Flutter Configuration

```bash
flutter doctor
```

Resolve any required Flutter SDK or platform configuration issues.

### Step 5: Configure Firebase

Make sure your Firebase project is properly configured.

See the Firebase Configuration section below.

### Step 6: Run the Application

```bash
flutter run
```

---

## 🔥 Firebase Configuration

DormEase uses Firebase Core, Firebase Authentication, and Cloud Firestore.

To configure Firebase for your own environment:

1. Visit the [Firebase Console](https://console.firebase.google.com/).
2. Create a Firebase project.
3. Add an Android application to the Firebase project.
4. Configure the Android package name.
5. Enable Firebase Authentication.
6. Enable the Email/Password authentication provider.
7. Create a Cloud Firestore database.
8. Configure the application using FlutterFire CLI.

Install FlutterFire CLI:

```bash
dart pub global activate flutterfire_cli
```

Configure Firebase:

```bash
flutterfire configure
```

Initialize Firebase in the Flutter application:

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

The repository already includes a `firebase_options.dart` configuration file.

For production use, configure your own Firebase project and replace the existing configuration.

**Important:** Firebase API keys are not a substitute for security rules. Configure Firestore Security Rules, role-based authorization, and appropriate Firebase Authentication permissions before deployment.

---

## ▶️ Running the Application

### Run on Android

```bash
flutter run -d android
```

### Run on Chrome

```bash
flutter run -d chrome
```

### Build Android APK

```bash
flutter build apk --release
```

The generated APK will be available at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

### Build Android App Bundle

```bash
flutter build appbundle --release
```

### Build Web Application

```bash
flutter build web
```

*Platform note: The current Firebase configuration explicitly provides Android and Web options. iOS, Windows, macOS, and Linux require their respective Firebase platform configurations before they can be run with Firebase enabled.*

---

## 👤 Demo Accounts

The application service contains sample user records for demonstration purposes.

### Student Demo Accounts

| Field | Account 1 | Account 2 |
|---|---|---|
| Name | Karan Sharma | Ananya Roy |
| Email | karan@dormease.com | ananya@dormease.com |
| Password | karan123 | ananya12 |
| Role | Student | Student |

### Admin Demo Account

The current administrator login implementation contains the following demonstration credentials:

| Field | Value |
|---|---|
| Email | admin@dormease.com |
| Password | admin123 |
| Role | Administrator |
| Designation | Chief Warden |

**Security Warning:** These are demonstration credentials present in the source code, not secure production credentials. Do not deploy the application with hardcoded administrator credentials.

---

## 🔄 Application Workflow

The general application workflow is:

```text
              Launch DormEase
                     |
                Splash Screen
                     |
                 Login Page
                     |
          -----------------------
          |                     |
       Student                 Admin
          |                     |
     Student Login         Admin Login
          |                     |
     Student Portal         Admin Panel
          |                     |
     Student Services     Admin Services
          |                     |
     Room & Booking       Student Management
     Attendance           Room Management
     Payments              Booking Requests
     Complaints            Payments
     Mess                  Complaints
     Notices               Attendance
     Profile               Mess
                           Visitors
                           Notices
                           Reports
```

---

## 🔮 Future Enhancements

The following features can further improve DormEase:

- Online payment gateway integration.
- Automated fee reminders.
- Push notifications.
- Advanced room recommendation system.
- QR-based student attendance.
- QR-based visitor entry management.
- Digital visitor passes.
- Downloadable payment receipts.
- Advanced analytics dashboard.
- PDF report generation.
- Email notifications.
- Real-time complaint updates.
- Advanced student search and filtering.
- Multi-hostel management.
- Staff and warden management.
- Enhanced role-based access control.
- Cloud synchronization for all application modules.

---

## 🌟 Advantages

DormEase provides several benefits:

1. Reduces manual hostel management work.
2. Centralizes student and hostel information.
3. Improves room booking management.
4. Makes hostel information easily accessible.
5. Simplifies complaint tracking.
6. Improves communication between students and administrators.
7. Organizes payment information.
8. Provides a modern and user-friendly interface.
9. Supports responsive desktop and mobile layouts.
10. Provides a foundation for future hostel automation.

---

## ⚠️ Limitations

The current implementation is a project-level application and has some areas that require further development before production deployment.

- Some modules use demonstration or locally initialized data.
- Not all application data is currently synchronized with Firestore.
- Payment gateway integration is not included.
- Some password recovery screens currently demonstrate the user interface rather than completing a Firebase password recovery workflow.
- Administrator authentication requires stronger server-side authorization.
- Additional Firebase security rules are required for production.
- Platform-specific Firebase configuration is needed for platforms other than Android and Web.

---

## 🤝 Contributing

Contributions, suggestions, and improvements are welcome.

To contribute:

1. Fork the repository.
2. Create a new branch.
3. Make your changes.
4. Commit your changes.
5. Push your branch.
6. Open a Pull Request.

Example:

```bash
git checkout -b feature/new-feature

git add .

git commit -m "Add new feature"

git push origin feature/new-feature
```

---

## 📄 License

This project is developed for educational and project demonstration purposes.

A formal open-source license has not yet been specified.

---

## 👨‍💻 Developer

**Developed by Hardik Shrimali**

GitHub: [hardikshrimali1510-collab](https://github.com/hardikshrimali1510-collab)

Project Repository: [DormEase](https://github.com/hardikshrimali1510-collab/Dormease)

---

<p align="center">
  <strong>DormEase – Making Hostel Management Smarter and Easier.</strong>
</p>

<p align="center">
  Made with ❤️ using Flutter and Firebase.
</p>
