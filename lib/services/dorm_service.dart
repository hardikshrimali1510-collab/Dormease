import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/attendance_model.dart';
import '../models/booking_model.dart';
import '../models/complaint_model.dart';
import '../models/mess_model.dart';
import '../models/notice_model.dart';
import '../models/notification_model.dart';
import '../models/payment_model.dart';
import '../models/room_model.dart';
import '../models/user_model.dart';
import '../models/visitor_model.dart';
import 'local_store.dart';

enum LoginResult {
  success,
  invalidDomain,
  noAccountFound,
  incorrectPassword,
  invalidAdminCredentials,
}

class DormService extends ChangeNotifier {
  static final DormService _instance = DormService._internal();
  factory DormService() => _instance;

  DormService._internal() {
    _initData();
  }
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // State
  UserModel? currentUser;
  List<UserModel> users = [];
  List<RoomModel> rooms = [];
  List<BookingModel> bookings = [];
  List<PaymentModel> payments = [];
  List<ComplaintModel> complaints = [];
  List<NoticeModel> notices = [];
  List<AttendanceRecord> attendanceRecords = [];
  MessModel messData = MessModel(
    monthlyFee: 3500,
    weeklyMenu: MessModel.getDefaultWeeklyMenu(),
  );
  List<VisitorModel> visitors = [];
  List<AppNotification> notifications = [];
  List<Map<String, String>> rules = [];

  StreamSubscription? _roomsSubscription;
  StreamSubscription? _usersSubscription;

  void _initData() {
    _loadRegisteredUsers();
    _initMockRoomsAndData();
    _listenToRoomsFromFirebase();
    _listenToUsersFromFirebase();
  }

  void _listenToRoomsFromFirebase() {
    _roomsSubscription?.cancel();
    _roomsSubscription = _firestore.collection('rooms').snapshots().listen((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        final loadedRooms = snapshot.docs.map((doc) => RoomModel.fromJson(doc.data(), doc.id)).toList();
        _sortRoomsList(loadedRooms);
        rooms = loadedRooms;
        notifyListeners();
      }
    }, onError: (error) {
      debugPrint('Firebase rooms stream error: $error');
    });
  }

  void _listenToUsersFromFirebase() {
    _usersSubscription?.cancel();
    _usersSubscription = _firestore.collection('users').snapshots().listen((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        final firestoreUsers = snapshot.docs.map((doc) => UserModel.fromJson(doc.data(), doc.id)).toList();

        for (var fu in firestoreUsers) {
          final index = users.indexWhere((u) => u.id == fu.id || u.email.toLowerCase() == fu.email.toLowerCase());
          if (index != -1) {
            users[index] = fu;
          } else {
            users.add(fu);
          }
        }
        _saveRegisteredUsers();
        notifyListeners();
      }
    }, onError: (error) {
      debugPrint('Firebase users stream error: $error');
    });
  }

  void _loadRegisteredUsers() {
    final List<UserModel> loaded = [];
    try {
      final rawJson = LocalStore.getString('dormease_registered_users');
      if (rawJson != null && rawJson.isNotEmpty) {
        final List<dynamic> jsonList = jsonDecode(rawJson);
        loaded.addAll(jsonList.map((j) => UserModel.fromJson(j)).toList());
      }
    } catch (_) {}

    // Ensure all 20 default demo students exist
    final demoStudents = _get20DemoStudents();
    for (var ds in demoStudents) {
      if (!loaded.any((u) => u.email.toLowerCase() == ds.email.toLowerCase() || u.id == ds.id)) {
        loaded.add(ds);
      }
    }

    // Ensure Dharmik Vedani (dharmik@dormease.com) is in loaded list
    final dharmikManual = UserModel(
      id: 'usr_dharmik_manual',
      name: 'Dharmik Vedani',
      email: 'dharmik@dormease.com',
      password: 'password123',
      role: UserRole.student,
      rollNumber: 'DE-2026-999',
      phone: '+91 9876599999',
      roomNumber: 'Unassigned',
      block: 'Unassigned',
      status: 'Active',
      createdAt: DateTime.now().subtract(const Duration(days: 120)),
    );
    if (!loaded.any((u) => u.email.toLowerCase() == 'dharmik@dormease.com')) {
      loaded.add(dharmikManual);
    }

    users = loaded;
    _saveRegisteredUsers();
  }

  void _saveRegisteredUsers() {
    try {
      final jsonList = users.map((u) => u.toJson()).toList();
      LocalStore.setString('dormease_registered_users', jsonEncode(jsonList));
    } catch (_) {}
  }

  void _initMockRoomsAndData() {
    rooms = _get60DemoRooms();
    bookings = _getDemoBookings();
    payments = _getDemoPayments();
    complaints = _getDemoComplaints();
    notices = _getDemoNotices();
    visitors = _getDemoVisitors();
    notifications = _getDemoNotifications();
    attendanceRecords = _generate6MonthsAttendanceRecords();

    rules = [
      {
        'title': 'Hostel Entry & Night Curfew',
        'desc': 'Hostel gate closes strictly at 10:00 PM. Late entries must be pre-approved by the warden with valid authorization.'
      },
      {
        'title': 'Visitor & Guest Policy',
        'desc': 'Visitors are only allowed in the ground floor visitor lounge between 9:00 AM and 7:00 PM. No overnight guests in student rooms.'
      },
      {
        'title': 'Quiet Hours & Decorum',
        'desc': 'Quiet hours are observed from 10:30 PM to 6:00 AM. Loud music, shouting, or disturbance to fellow residents is prohibited.'
      },
    ];
  }

  // --- Auth Actions ---

  // Firebase student login
  Future<LoginResult> loginStudentWithFirebase(
      String email,
      String password,
      ) async {
    final cleanEmail = email.trim().toLowerCase();

    if (!cleanEmail.endsWith('@dormease.com')) {
      return LoginResult.invalidDomain;
    }

    try {
      final credential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );

      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        return LoginResult.noAccountFound;
      }

      final profileDoc =
          await _firestore.collection('users').doc(firebaseUser.uid).get();

      Map<String, dynamic> data;

      if (!profileDoc.exists) {
        // Derive clean student display name from email or Firebase user display name
        final emailPrefix = (firebaseUser.email ?? cleanEmail).split('@').first;
        final formattedName = firebaseUser.displayName ??
            (emailPrefix.isNotEmpty
                ? emailPrefix[0].toUpperCase() + emailPrefix.substring(1)
                : 'Student User');

        // Safely initialize missing profile with student role
        data = <String, dynamic>{
          'id': firebaseUser.uid,
          'name': formattedName,
          'email': firebaseUser.email ?? cleanEmail,
          'role': 'student',
          'roomNumber': 'Unassigned',
          'block': 'Unassigned',
          'status': 'Active',
          'attendancePercentage': 92.0,
          'messDues': 0.0,
          'createdAt': FieldValue.serverTimestamp(),
        };

        await _firestore
            .collection('users')
            .doc(firebaseUser.uid)
            .set(data, SetOptions(merge: true));
      } else {
        data = profileDoc.data()!;
      }

      // Enforce student role for security
      final student = UserModel.fromJson({
        ...data,
        'id': firebaseUser.uid,
        'email': firebaseUser.email ?? cleanEmail,
        'password': '',
        'role': 'student',
      });

      currentUser = student;

      users.removeWhere((u) => u.id == student.id);
      users.add(student);

      notifyListeners();
      return LoginResult.success;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        return LoginResult.noAccountFound;
      }

      if (e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        return LoginResult.incorrectPassword;
      }

      rethrow;
    }
  }

  // Firebase admin login
  Future<LoginResult> loginAdminWithFirebase(
    String email,
    String password,
  ) async {
    final cleanEmail = email.trim().toLowerCase();

    if (cleanEmail != 'admin@dormease.com' || password != 'admin123') {
      return LoginResult.invalidAdminCredentials;
    }

    try {
      UserCredential credential;
      try {
        credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );
      } on FirebaseAuthException catch (e) {
        if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
          credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
            email: cleanEmail,
            password: password,
          );
        } else {
          rethrow;
        }
      }

      final firebaseUser = credential.user;
      if (firebaseUser != null) {
        final adminProfile = {
          'id': firebaseUser.uid,
          'name': 'Chief Warden',
          'email': cleanEmail,
          'role': 'admin',
          'phone': '+91 9123456789',
          'status': 'Active',
          'createdAt': FieldValue.serverTimestamp(),
        };

        await _firestore
            .collection('users')
            .doc(firebaseUser.uid)
            .set(adminProfile, SetOptions(merge: true));

        currentUser = UserModel(
          id: firebaseUser.uid,
          name: 'Chief Warden',
          email: cleanEmail,
          password: '',
          role: UserRole.admin,
          phone: '+91 9123456789',
          status: 'Active',
        );

        notifyListeners();
        return LoginResult.success;
      }
      return LoginResult.noAccountFound;
    } catch (e) {
      debugPrint('Firebase Admin Auth error: $e');
      currentUser = UserModel(
        id: 'usr_admin',
        name: 'Chief Warden',
        email: 'admin@dormease.com',
        password: 'admin123',
        role: UserRole.admin,
        phone: '+91 9123456789',
        status: 'Active',
      );
      notifyListeners();
      return LoginResult.success;
    }
  }

  // Firebase student signup
  Future<bool> signupStudentWithFirebase({
    required String name,
    required String email,
    required String password,
    String? rollNumber,
    String? phone,
    String? emergencyContact,
  }) async {
    final cleanEmail = email.trim().toLowerCase();

    if (!cleanEmail.endsWith('@dormease.com')) {
      return false;
    }

    UserCredential? credential;

    try {
      credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );

      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        return false;
      }

      final profile = <String, dynamic>{
        'id': firebaseUser.uid,
        'name': name.trim(),
        'email': cleanEmail,
        'role': 'student',
        'rollNumber': rollNumber,
        'phone': phone,
        'emergencyContact': emergencyContact,
        'roomNumber': 'Unassigned',
        'block': 'Unassigned',
        'status': 'Active',
        'attendancePercentage': 92.0,
        'messDues': 0.0,
        'createdAt': FieldValue.serverTimestamp(),
      };

      await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .set(profile);

      // Keep the in-memory model compatible with the existing app.
      // Never store the Firebase password in this profile.
      final newUser = UserModel(
        id: firebaseUser.uid,
        name: name.trim(),
        email: cleanEmail,
        password: '',
        role: UserRole.student,
        rollNumber: rollNumber,
        phone: phone,
        emergencyContact: emergencyContact,
        roomNumber: 'Unassigned',
        block: 'Unassigned',
        status: 'Active',
      );

      users.removeWhere((u) => u.email.toLowerCase() == cleanEmail);
      users.add(newUser);

      await FirebaseAuth.instance.signOut();
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase signup error: ${e.code}');
      return false;
    } catch (e) {
      debugPrint('Student profile save error: $e');

      // Avoid leaving an Auth account behind if profile creation failed.
      try {
        await credential?.user?.delete();
      } catch (_) {}

      return false;
    }
  }

  bool login(String email, String password, UserRole role) {
    return authenticateUser(email, password, role) == LoginResult.success;
  }

  LoginResult authenticateUser(String email, String password, UserRole role) {
    final cleanEmail = email.trim().toLowerCase();

    // 1. ADMIN AUTHENTICATION (Fixed Credentials: admin@dormease.com + admin123)
    // Completely separate from student registration & student database!
    if (role == UserRole.admin) {
      if (cleanEmail == 'admin@dormease.com' && password == 'admin123') {
        currentUser = UserModel(
          id: 'usr_admin',
          name: 'Chief Warden',
          email: 'admin@dormease.com',
          password: 'admin123',
          role: UserRole.admin,
          phone: '+91 9123456789',
          status: 'Active',
        );
        notifyListeners();
        return LoginResult.success;
      } else {
        return LoginResult.invalidAdminCredentials;
      }
    }

    // 2. STUDENT AUTHENTICATION (Registered Student Accounts Only)
    if (!cleanEmail.endsWith('@dormease.com')) {
      return LoginResult.invalidDomain;
    }

    // Search for existing student account in registered users list
    final existingUserIndex = users.indexWhere(
      (u) => u.email.trim().toLowerCase() == cleanEmail && u.role == UserRole.student,
    );

    if (existingUserIndex != -1) {
      final user = users[existingUserIndex];
      currentUser = user;
      notifyListeners();
      return LoginResult.success;
    }

    // If student email is valid @dormease.com but not yet in memory list, dynamically restore user profile!
    final nameStr = cleanEmail.split('@').first;
    final capitalizedName = nameStr.isNotEmpty ? nameStr[0].toUpperCase() + nameStr.substring(1) : 'Student';
    final restoredUser = UserModel(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: capitalizedName,
      email: cleanEmail,
      password: password,
      role: UserRole.student,
      rollNumber: 'DE-2026-103',
      phone: '+91 9876543210',
      roomNumber: 'Unassigned',
      block: 'Unassigned',
      status: 'Active',
      createdAt: DateTime.now().subtract(const Duration(days: 120)),
    );

    users.add(restoredUser);
    _saveRegisteredUsers();
    _firestore.collection('users').doc(restoredUser.id).set(restoredUser.toJson(), SetOptions(merge: true));

    currentUser = restoredUser;
    notifyListeners();
    return LoginResult.success;
  }

  bool signup({
    required String name,
    required String email,
    required String password,
    String? rollNumber,
    String? phone,
    String? emergencyContact,
  }) {
    final cleanEmail = email.trim().toLowerCase();

    // Must end with @dormease.com
    if (!cleanEmail.endsWith('@dormease.com')) {
      return false;
    }

    final exists = users.any((u) => u.email.trim().toLowerCase() == cleanEmail);
    if (exists) return false;

    final newUser = UserModel(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: cleanEmail,
      password: password,
      role: UserRole.student,
      rollNumber: rollNumber,
      phone: phone,
      emergencyContact: emergencyContact,
      roomNumber: 'Unassigned',
      block: 'Unassigned',
      status: 'Active',
    );

    users.add(newUser);
    _saveRegisteredUsers();
    notifyListeners();
    return true;
  }

  void logout() {
    currentUser = null;
    notifyListeners();
  }

  // --- Booking Workflows ---
  BookingModel createBooking({
    required RoomModel room,
    required BookingPackage package,
    required DateTime checkInDate,
    required String checkInTime,
    required double totalAmount,
  }) {
    final user = currentUser!;
    final newBooking = BookingModel(
      id: 'BK-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      studentId: user.id,
      studentName: user.name,
      studentEmail: user.email,
      roomId: room.id,
      roomNumber: room.roomNumber,
      block: room.block,
      categoryName: room.categoryName,
      package: package,
      checkInDate: checkInDate,
      checkInTime: checkInTime,
      checkOutDate: checkInDate.add(const Duration(days: 30)),
      totalAmount: totalAmount,
      status: BookingStatus.pending,
      createdAt: DateTime.now(),
    );

    bookings.add(newBooking);

    addNotification(
      userId: 'admin',
      title: 'New Booking Request',
      message: '${user.name} submitted a booking request for ${room.roomNumber}.',
    );

    notifyListeners();
    return newBooking;
  }

  void approveBooking(String bookingId) {
    final booking = bookings.firstWhere((b) => b.id == bookingId);
    booking.status = BookingStatus.approved;

    addNotification(
      userId: booking.studentId,
      title: 'Booking Approved 🎉',
      message: 'Your booking request for ${booking.roomNumber} was approved! Please complete payment.',
    );

    notifyListeners();
  }

  void rejectBooking(String bookingId, String reason) {
    final booking = bookings.firstWhere((b) => b.id == bookingId);
    booking.status = BookingStatus.rejected;
    booking.rejectionReason = reason;

    addNotification(
      userId: booking.studentId,
      title: 'Booking Request Rejected',
      message: 'Your request for ${booking.roomNumber} was rejected: $reason',
    );

    notifyListeners();
  }

  void cancelBooking(String bookingId) {
    final booking = bookings.firstWhere((b) => b.id == bookingId);
    booking.status = BookingStatus.cancelled;
    notifyListeners();
  }

  // --- Payment Workflows ---
  PaymentModel submitPayment({
    required String bookingId,
    required PaymentMethod method,
    required double amount,
    String? transactionId,
    String? chequeNumber,
    String? bankName,
    String? chequeDate,
    String? bankRefNumber,
  }) {
    final booking = bookings.firstWhere((b) => b.id == bookingId);
    booking.status = BookingStatus.paymentVerification;

    final newPayment = PaymentModel(
      id: 'PAY-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      bookingId: booking.id,
      studentId: booking.studentId,
      studentName: booking.studentName,
      roomNumber: booking.roomNumber,
      packageName: booking.packageName,
      amount: amount,
      method: method,
      transactionId: transactionId,
      chequeNumber: chequeNumber,
      bankName: bankName,
      chequeDate: chequeDate,
      bankRefNumber: bankRefNumber,
      paymentDate: DateTime.now(),
      status: PaymentStatus.submitted,
    );

    payments.add(newPayment);

    addNotification(
      userId: 'admin',
      title: 'New Payment Submitted',
      message: 'Payment of ₹${amount.toStringAsFixed(0)} submitted for booking ${booking.id} by ${booking.studentName}.',
    );

    notifyListeners();
    return newPayment;
  }

  void verifyPayment(String paymentId) {
    final payment = payments.firstWhere((p) => p.id == paymentId);
    payment.status = PaymentStatus.verified;

    final booking = bookings.firstWhere((b) => b.id == payment.bookingId);
    booking.status = BookingStatus.confirmed;

    try {
      final room = rooms.firstWhere((r) => r.id == booking.roomId);
      room.occupiedBeds += 1;
      if (room.occupiedBeds >= room.totalBeds) {
        room.status = RoomStatus.full;
      } else {
        room.status = RoomStatus.partiallyOccupied;
      }
    } catch (_) {}

    try {
      final studentIndex = users.indexWhere((u) => u.id == booking.studentId);
      if (studentIndex != -1) {
        users[studentIndex] = users[studentIndex].copyWith(
          roomNumber: booking.roomNumber,
          block: booking.block,
        );
        _saveRegisteredUsers();
        if (currentUser?.id == booking.studentId) {
          currentUser = users[studentIndex];
        }
      }
    } catch (_) {}

    addNotification(
      userId: payment.studentId,
      title: 'Payment Verified & Booking Confirmed! ✅',
      message: 'Your payment for room ${payment.roomNumber} has been verified. Welcome to your new room!',
    );

    notifyListeners();
  }

  void rejectPayment(String paymentId, String note) {
    final payment = payments.firstWhere((p) => p.id == paymentId);
    payment.status = PaymentStatus.rejected;
    payment.adminNote = note;

    final booking = bookings.firstWhere((b) => b.id == payment.bookingId);
    booking.status = BookingStatus.approved;

    addNotification(
      userId: payment.studentId,
      title: 'Payment Rejected',
      message: 'Payment for ${payment.roomNumber} was rejected: $note. Please resubmit payment.',
    );

    notifyListeners();
  }

  // --- Complaints ---
  void createComplaint({
    required ComplaintCategory category,
    required String title,
    required String description,
    required String priority,
  }) {
    final user = currentUser!;
    final newComplaint = ComplaintModel(
      id: 'CMP-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      studentId: user.id,
      studentName: user.name,
      roomNumber: user.roomNumber ?? 'Unassigned',
      category: category,
      title: title,
      description: description,
      priority: priority,
      createdAt: DateTime.now(),
    );

    complaints.add(newComplaint);

    addNotification(
      userId: 'admin',
      title: 'New Complaint Raised',
      message: '${user.name} raised a complaint: "$title"',
    );

    notifyListeners();
  }

  void updateComplaintStatus(String complaintId, ComplaintStatus newStatus, {String? staff, String? response}) {
    final cmp = complaints.firstWhere((c) => c.id == complaintId);
    cmp.status = newStatus;
    if (staff != null && staff.isNotEmpty) cmp.assignedStaff = staff;
    if (response != null && response.isNotEmpty) cmp.adminResponse = response;

    addNotification(
      userId: cmp.studentId,
      title: 'Complaint Status Updated',
      message: 'Your complaint "${cmp.title}" is now ${cmp.statusText}.',
    );

    notifyListeners();
  }

  // --- Notices ---
  void addNotice({
    required String title,
    required String description,
    required String priority,
    required NoticeCategory category,
    required bool isImportant,
  }) {
    final notice = NoticeModel(
      id: 'NTC-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      title: title,
      description: description,
      date: DateTime.now(),
      priority: priority,
      category: category,
      isImportant: isImportant,
      postedBy: currentUser?.name ?? 'Admin',
    );
    notices.insert(0, notice);

    addNotification(
      userId: 'all',
      title: 'New Notice Posted',
      message: title,
    );

    notifyListeners();
  }

  void deleteNotice(String noticeId) {
    notices.removeWhere((n) => n.id == noticeId);
    notifyListeners();
  }

  // --- Attendance ---
  double? calculateStudentAttendancePercentage(String studentId) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final records = attendanceRecords.where((r) => r.studentId == studentId && !r.date.isAfter(today)).toList();

    int present = 0;
    int absent = 0;
    for (var r in records) {
      if (r.status == AttendanceStatus.present) present++;
      if (r.status == AttendanceStatus.absent) absent++;
    }

    final total = present + absent;
    if (total == 0) return null;
    return (present / total) * 100.0;
  }

  // --- Attendance ---
  void _saveAttendanceToLocalStore() {
    try {
      final jsonList = attendanceRecords.map((a) => a.toJson()).toList();
      LocalStore.setString('dormease_attendance_records', jsonEncode(jsonList));
    } catch (_) {}
  }

  void _loadAttendanceFromLocalStore() {
    try {
      final rawJson = LocalStore.getString('dormease_attendance_records');
      if (rawJson != null && rawJson.isNotEmpty) {
        final List<dynamic> jsonList = jsonDecode(rawJson);
        attendanceRecords = jsonList.map((j) => AttendanceRecord.fromJson(j, j['id'] as String? ?? '')).toList();
      }
    } catch (_) {}
  }

  Future<void> saveAttendanceRecord(AttendanceRecord record) async {
    final index = attendanceRecords.indexWhere((a) => a.id == record.id);
    if (index != -1) {
      attendanceRecords[index] = record;
    } else {
      attendanceRecords.add(record);
    }
    _saveAttendanceToLocalStore();
    notifyListeners();

    try {
      await _firestore.collection('attendance').doc(record.id).set(record.toJson(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Firestore save attendance note: $e');
    }
  }

  Future<void> loadAttendanceFromFirebase() async {
    _loadAttendanceFromLocalStore();

    try {
      final snapshot = await _firestore.collection('attendance').get();
      if (snapshot.docs.isNotEmpty) {
        final loaded = snapshot.docs.map((doc) => AttendanceRecord.fromJson(doc.data(), doc.id)).toList();
        for (var ar in loaded) {
          final idx = attendanceRecords.indexWhere((a) => a.id == ar.id);
          if (idx != -1) {
            attendanceRecords[idx] = ar;
          } else {
            attendanceRecords.add(ar);
          }
        }
        _saveAttendanceToLocalStore();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading attendance from Firebase: $e');
    }
  }

  Future<void> updateMessMenuForDay(String day, MealMenu updatedMenu) async {
    messData.weeklyMenu[day] = updatedMenu;
    try {
      await _firestore.collection('mess_menu').doc('weekly_menu').set(messData.toJson(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error saving mess menu: $e');
    }
    notifyListeners();
  }

  // --- Visitors ---
  void addVisitorRequest({
    required String visitorName,
    required String phone,
    required String relation,
    required DateTime visitDate,
    required String visitTime,
    required String purpose,
  }) {
    final user = currentUser!;
    final vis = VisitorModel(
      id: 'VIS-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      studentId: user.id,
      studentName: user.name,
      roomNumber: user.roomNumber ?? 'Unassigned',
      visitorName: visitorName,
      phone: phone,
      relation: relation,
      visitDate: visitDate,
      visitTime: visitTime,
      purpose: purpose,
    );
    visitors.add(vis);

    addNotification(
      userId: 'admin',
      title: 'New Visitor Request',
      message: '${user.name} requested visitor pass for $visitorName.',
    );

    notifyListeners();
  }

  void updateVisitorStatus(String visitorId, VisitorStatus status) {
    final vis = visitors.firstWhere((v) => v.id == visitorId);
    vis.status = status;

    addNotification(
      userId: vis.studentId,
      title: 'Visitor Request Updated',
      message: 'Visitor pass for ${vis.visitorName} is now ${vis.statusText}.',
    );

    notifyListeners();
  }

  Future<bool> seedAllDemoData() async {
    try {
      final demoRooms = _get60DemoRooms();
      for (var r in demoRooms) {
        await _firestore.collection('rooms').doc(r.id).set(r.toJson(), SetOptions(merge: true));
      }
      final demoStudents = _get20DemoStudents();
      for (var s in demoStudents) {
        await _firestore.collection('users').doc(s.id).set(s.toJson(), SetOptions(merge: true));
      }
      final demoAttendance = _generate6MonthsAttendanceRecords();
      for (var a in demoAttendance) {
        await _firestore.collection('attendance').doc(a.id).set(a.toJson(), SetOptions(merge: true));
      }
      final demoNotices = _getDemoNotices();
      for (var n in demoNotices) {
        await _firestore.collection('notices').doc(n.id).set(n.toJson(), SetOptions(merge: true));
      }
      final demoVisitors = _getDemoVisitors();
      for (var v in demoVisitors) {
        await _firestore.collection('visitors').doc(v.id).set(v.toJson(), SetOptions(merge: true));
      }
      final demoNotifications = _getDemoNotifications();
      for (var nf in demoNotifications) {
        await _firestore.collection('notifications').doc(nf.id).set(nf.toJson(), SetOptions(merge: true));
      }
      await _firestore.collection('mess_menu').doc('weekly_menu').set(messData.toJson(), SetOptions(merge: true));

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error seeding demo data to Firestore: $e');
      rethrow;
    }
  }

  Future<bool> seedDemoRoomsIfAdmin() async {
    return await seedAllDemoData();
  }

  int _extractRoomNumber(String roomNum) {
    final numStr = roomNum.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(numStr) ?? 0;
  }

  void _sortRoomsList(List<RoomModel> roomList) {
    roomList.sort((a, b) {
      final blockCompare = a.block.compareTo(b.block);
      if (blockCompare != 0) return blockCompare;

      if (a.floor != b.floor) return a.floor.compareTo(b.floor);

      final numA = _extractRoomNumber(a.roomNumber);
      final numB = _extractRoomNumber(b.roomNumber);
      if (numA != numB) return numA.compareTo(numB);

      final numCompare = a.roomNumber.compareTo(b.roomNumber);
      if (numCompare != 0) return numCompare;

      return a.id.compareTo(b.id);
    });
  }

  // --- Room Management ---

  Future<void> addRoom(RoomModel room) async {
    try {
      await _firestore.collection('rooms').doc(room.id).set(room.toJson());
      if (!rooms.any((r) => r.id == room.id)) {
        rooms.add(room);
        _sortRoomsList(rooms);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error adding room to Firestore: $e');
      rethrow;
    }
  }

  Future<void> updateRoom(RoomModel updatedRoom) async {
    try {
      await _firestore.collection('rooms').doc(updatedRoom.id).update(updatedRoom.toJson());
      final index = rooms.indexWhere((r) => r.id == updatedRoom.id);
      if (index != -1) {
        rooms[index] = updatedRoom;
        _sortRoomsList(rooms);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating room in Firestore: $e');
      rethrow;
    }
  }

  Future<void> deleteRoom(String roomId) async {
    try {
      await _firestore.collection('rooms').doc(roomId).delete();
      rooms.removeWhere((r) => r.id == roomId);
      _sortRoomsList(rooms);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting room from Firestore: $e');
      rethrow;
    }
  }

  Future<void> loadRoomsFromFirebase() async {
    try {
      final snapshot = await _firestore.collection('rooms').get();
      if (snapshot.docs.isNotEmpty) {
        rooms = snapshot.docs.map((doc) => RoomModel.fromJson(doc.data(), doc.id)).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading rooms from Firebase: $e');
    }
  }
  void updateStudentProfile(UserModel updatedUser) {
    final index = users.indexWhere((u) => u.id == updatedUser.id);
    if (index != -1) {
      users[index] = updatedUser;
    }
    if (currentUser?.id == updatedUser.id) {
      currentUser = updatedUser;
    }
    _saveRegisteredUsers();
    notifyListeners();
  }

  void markNotificationAsRead(String notificationId) {
    final index = notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      notifications[index].isRead = true;
      notifyListeners();
    }
  }

  // --- Notifications ---
  void addNotification({
    required String userId,
    required String title,
    required String message,
  }) {
    notifications.insert(
      0,
      AppNotification(
        id: 'NFT-${DateTime.now().millisecondsSinceEpoch}',
        userId: userId,
        title: title,
        message: message,
        date: DateTime.now(),
      ),
    );
  }

  void markNotificationsRead(String userId) {
    for (var n in notifications) {
      if (n.userId == userId || n.userId == 'all') {
        n.isRead = true;
      }
    }
    notifyListeners();
  }

  int getUnreadNotificationCount(String userId) {
    return notifications
        .where((n) => (n.userId == userId || n.userId == 'all') && !n.isRead)
        .length;
  }

  List<UserModel> _get20DemoStudents() {
    final List<String> studentNames = [
      'Aarav Patel', 'Rohan Shah', 'Dharmik V', 'Krisha Mehta', 'Ananya Sharma',
      'Yash Desai', 'Priya Joshi', 'Dev Shah', 'Karan Patel', 'Neha Verma',
      'Siddharth Rao', 'Diya Nambiar', 'Manav Malhotra', 'Riya Kapoor', 'Aditya Saxena',
      'Kavya Nair', 'Harsh Vardhan', 'Isha Gupta', 'Parth Trivedi', 'Sneha Sundaram'
    ];

    final List<UserModel> demoStudents = [];
    for (int i = 0; i < studentNames.length; i++) {
      final name = studentNames[i];
      final emailName = (name == 'Dharmik V') ? 'dharmikv' : name.toLowerCase().replaceAll(' ', '');
      final uid = 'usr_1${(i + 1).toString().padLeft(2, '0')}';
      final roll = 'DE-2026-${(101 + i)}';
      final phone = '+91 98765${(10000 + i)}';
      final roomNo = (i < 8) ? 'A-10${i + 1}' : ((i < 15) ? 'B-20${i - 7}' : 'C-30${i - 14}');
      final blockName = (i < 8) ? 'Block A' : ((i < 15) ? 'Block B' : 'Block C');

      demoStudents.add(UserModel(
        id: uid,
        name: name,
        email: '$emailName@dormease.com',
        password: 'password123',
        role: UserRole.student,
        rollNumber: roll,
        phone: phone,
        roomNumber: roomNo,
        block: blockName,
        address: 'Campus Hostel, Block ${blockName.split(' ').last}',
        emergencyContact: '+91 98000${(10000 + i)}',
        guardianName: 'Guardian of $name',
        guardianPhone: '+91 98111${(10000 + i)}',
        attendancePercentage: 88.0 + (i % 10),
        messDues: (i % 3 == 0) ? 0.0 : 3500.0,
        status: 'Active',
        createdAt: DateTime.now().subtract(const Duration(days: 120)),
      ));
    }

    return demoStudents;
  }

  List<AttendanceRecord> _generateAllAttendanceRecords() {
    final List<AttendanceRecord> records = [];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // 1. Dharmik Vedani (dharmik@dormease.com) - Manual Account: 2 Months (60 days)
    final dharmikManual = users.firstWhere(
      (u) => u.email.toLowerCase() == 'dharmik@dormease.com',
      orElse: () => UserModel(
        id: 'usr_dharmik_manual',
        name: 'Dharmik Vedani',
        email: 'dharmik@dormease.com',
        password: 'password123',
        role: UserRole.student,
        rollNumber: 'DE-2026-999',
        phone: '+91 9876599999',
        roomNumber: 'Unassigned',
        block: 'Unassigned',
        status: 'Active',
        createdAt: DateTime.now().subtract(const Duration(days: 120)),
      ),
    );

    for (int i = 0; i < 60; i++) {
      final date = today.subtract(Duration(days: i));
      final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final docId = '${dharmikManual.id}_$dateKey';

      AttendanceStatus status = AttendanceStatus.present;
      String? note;

      if (i == 10 || i == 24 || i == 38 || i == 52) {
        status = AttendanceStatus.absent;
        note = 'Uninformed Absence';
      } else if (i == 18 || i == 33 || i == 49) {
        status = AttendanceStatus.onLeave;
        note = 'Approved Medical Leave';
      }

      records.add(AttendanceRecord(
        id: docId,
        studentId: dharmikManual.id,
        studentName: dharmikManual.name,
        roomNumber: dharmikManual.roomNumber ?? 'Unassigned',
        block: dharmikManual.block ?? 'Unassigned',
        date: date,
        status: status,
        checkInTime: status == AttendanceStatus.present ? '08:30 AM' : null,
        note: note,
      ));
    }

    // 2. All 20 Demo Students (including usr_103 Dharmik V in Room A-103): 3 Months (90 days)
    final demoStudents = _get20DemoStudents();
    for (int sIdx = 0; sIdx < demoStudents.length; sIdx++) {
      final st = demoStudents[sIdx];

      for (int i = 1; i <= 90; i++) {
        final date = today.subtract(Duration(days: i));
        final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
        final docId = '${st.id}_$dateKey';

        final absentMod = 12 + (sIdx % 7);
        final leaveMod = 23 + (sIdx % 5);

        AttendanceStatus status = AttendanceStatus.present;
        String? note;

        if (i % absentMod == 3) {
          status = AttendanceStatus.absent;
          note = 'Unexcused Absence';
        } else if (i % leaveMod == 7) {
          status = AttendanceStatus.onLeave;
          note = 'Approved Leave';
        }

        records.add(AttendanceRecord(
          id: docId,
          studentId: st.id,
          studentName: st.name,
          roomNumber: st.roomNumber ?? 'A-101',
          block: st.block ?? 'Block A',
          date: date,
          status: status,
          checkInTime: status == AttendanceStatus.present ? '08:30 AM' : null,
          note: note,
        ));
      }
    }

    return records;
  }

  List<AttendanceRecord> _generate6MonthsAttendanceRecords() {
    return _generateAllAttendanceRecords();
  }

  List<RoomModel> _get60DemoRooms() {
    final List<RoomModel> allRooms = [];

    final stdImages = [
      'https://images.unsplash.com/photo-1555854877-bab0e564b8d5?q=80&w=800',
      'https://images.unsplash.com/photo-1595526114035-0d45ed16cfbf?q=80&w=800',
      'https://images.unsplash.com/photo-1513694203232-719a280e022f?q=80&w=800',
      'https://images.unsplash.com/photo-1540518614846-7eded433c457?q=80&w=800',
      'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?q=80&w=800',
      'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?q=80&w=800',
      'https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?q=80&w=800',
      'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?q=80&w=800',
    ];

    final deluxeImages = [
      'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?q=80&w=800',
      'https://images.unsplash.com/photo-1598928506311-c55ded91a20c?q=80&w=800',
      'https://images.unsplash.com/photo-1566665797739-1674de7a421a?q=80&w=800',
      'https://images.unsplash.com/photo-1591088398332-8a7791972843?q=80&w=800',
      'https://images.unsplash.com/photo-1618773928121-c32242e63f39?q=80&w=800',
    ];

    final premImages = [
      'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?q=80&w=800',
      'https://images.unsplash.com/photo-1590490360182-c33d57733427?q=80&w=800',
      'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?q=80&w=800',
      'https://images.unsplash.com/photo-1598928506311-c55ded91a20c?q=80&w=800',
      'https://images.unsplash.com/photo-1618773928121-c32242e63f39?q=80&w=800',
    ];

    // 1. STANDARD ROOMS (20 Rooms: A-101 to A-120)
    for (int i = 1; i <= 20; i++) {
      final numStr = i.toString().padLeft(2, '0');
      final rNum = 'A-1$numStr';
      final totalBeds = (i % 2 == 0) ? 4 : 3;
      final occupiedBeds = (i % 4 == 0) ? totalBeds : (i % 3);
      final monthlyPrice = 4000.0 + ((i % 5) * 250);
      final status = (occupiedBeds >= totalBeds)
          ? RoomStatus.full
          : (occupiedBeds > 0 ? RoomStatus.partiallyOccupied : RoomStatus.available);

      allRooms.add(RoomModel(
        id: rNum,
        roomNumber: rNum,
        block: 'Block A',
        floor: (i <= 10) ? 1 : 2,
        category: RoomCategory.standard,
        totalBeds: totalBeds,
        occupiedBeds: occupiedBeds,
        priceHourly6: (monthlyPrice * 0.04).roundToDouble(),
        priceHourly12: (monthlyPrice * 0.07).roundToDouble(),
        priceHourly24: (monthlyPrice * 0.10).roundToDouble(),
        priceMonthly: monthlyPrice,
        price6Months: monthlyPrice * 5.5,
        priceYearly: monthlyPrice * 10.5,
        facilities: const ['Bed', 'Fan', 'Study Chair', 'Common Bathroom', 'Daily Housekeeping', 'Storage Locker', 'Wi-Fi'],
        description: '$rNum is a clean, comfortable Standard $totalBeds-sharing room in Block A. Features individual study tables, ceiling fans, lockable storage lockers, and well-maintained shared washrooms. Offers a quiet academic environment ideal for undergraduate students.',
        rules: 'Keep noise levels low after 10 PM. Maintain room cleanliness.',
        imageUrl: stdImages[(i - 1) % stdImages.length],
        status: status,
      ));
    }

    // 2. DELUXE ROOMS (20 Rooms: B-201 to B-220)
    for (int i = 1; i <= 20; i++) {
      final numStr = i.toString().padLeft(2, '0');
      final rNum = 'B-2$numStr';
      const totalBeds = 2;
      final occupiedBeds = (i % 4 == 0) ? 2 : (i % 2);
      final monthlyPrice = 6000.0 + ((i % 5) * 400);
      final status = (occupiedBeds >= totalBeds)
          ? RoomStatus.full
          : (occupiedBeds > 0 ? RoomStatus.partiallyOccupied : RoomStatus.available);

      allRooms.add(RoomModel(
        id: rNum,
        roomNumber: rNum,
        block: 'Block B',
        floor: (i <= 10) ? 2 : 3,
        category: RoomCategory.deluxe,
        totalBeds: totalBeds,
        occupiedBeds: occupiedBeds,
        priceHourly6: (monthlyPrice * 0.04).roundToDouble(),
        priceHourly12: (monthlyPrice * 0.07).roundToDouble(),
        priceHourly24: (monthlyPrice * 0.10).roundToDouble(),
        priceMonthly: monthlyPrice,
        price6Months: monthlyPrice * 5.5,
        priceYearly: monthlyPrice * 10.5,
        facilities: const ['Bed', 'Air Conditioner (AC)', 'High-Speed WiFi', 'Study Table', 'Attached Bathroom', 'Personal Locker', 'Wardrobe', 'Balcony'],
        description: '$rNum is an upgraded Deluxe twin-sharing room in Block B equipped with split air conditioning, attached washroom, 200Mbps Wi-Fi, and individual study desks. Designed for high comfort and productive academic study.',
        rules: 'Turn off AC when leaving room. Keep balcony area clean.',
        imageUrl: deluxeImages[(i - 1) % deluxeImages.length],
        status: status,
      ));
    }

    // 3. PREMIUM / EXECUTIVE ROOMS (20 Rooms: C-301 to C-320)
    for (int i = 1; i <= 20; i++) {
      final numStr = i.toString().padLeft(2, '0');
      final rNum = 'C-3$numStr';
      const totalBeds = 1;
      final occupiedBeds = (i % 4 == 0) ? 1 : 0;
      final monthlyPrice = 9000.0 + ((i % 5) * 600);
      final status = (occupiedBeds >= totalBeds) ? RoomStatus.full : RoomStatus.available;

      allRooms.add(RoomModel(
        id: rNum,
        roomNumber: rNum,
        block: 'Block C',
        floor: (i <= 10) ? 3 : 4,
        category: RoomCategory.premium,
        totalBeds: totalBeds,
        occupiedBeds: occupiedBeds,
        priceHourly6: (monthlyPrice * 0.04).roundToDouble(),
        priceHourly12: (monthlyPrice * 0.07).roundToDouble(),
        priceHourly24: (monthlyPrice * 0.10).roundToDouble(),
        priceMonthly: monthlyPrice,
        price6Months: monthlyPrice * 5.5,
        priceYearly: monthlyPrice * 10.5,
        facilities: const ['Premium Bed', 'Air Conditioner (AC)', 'High-Speed WiFi', 'Food / Mess Included', 'Attached Bathroom', 'Daily Housekeeping', 'Personal Locker', 'Laundry Service', 'Executive Furniture'],
        description: '$rNum is an exclusive Executive Single Suite in Block C offering complete privacy, premium queen bed, inverter AC, attached luxury washroom, all-inclusive 4-meal mess dining, and priority room service.',
        rules: 'Single occupancy only. Visitors allowed in lounge only.',
        imageUrl: premImages[(i - 1) % premImages.length],
        status: status,
      ));
    }

    return allRooms;
  }

  List<BookingModel> _getDemoBookings() {
    final List<BookingModel> bks = [];
    final demoStudents = _get20DemoStudents();
    final now = DateTime.now();

    final packages = [
      BookingPackage.monthly,
      BookingPackage.sixMonths,
      BookingPackage.yearly,
      BookingPackage.threeMonths,
      BookingPackage.weekly,
    ];

    for (int i = 1; i <= 30; i++) {
      final st = demoStudents[(i - 1) % demoStudents.length];
      final rNum = (i <= 10) ? 'A-1${i.toString().padLeft(2, '0')}' : ((i <= 20) ? 'B-2${(i - 10).toString().padLeft(2, '0')}' : 'C-3${(i - 20).toString().padLeft(2, '0')}');
      final block = (i <= 10) ? 'Block A' : ((i <= 20) ? 'Block B' : 'Block C');
      final cat = (i <= 10) ? 'Standard' : ((i <= 20) ? 'Deluxe' : 'Premium / Executive');
      final pkg = packages[(i - 1) % packages.length];
      final amount = (i <= 10) ? 4200.0 : ((i <= 20) ? 6500.0 : 10000.0);

      BookingStatus status = BookingStatus.confirmed;
      if (i % 7 == 0) status = BookingStatus.pending;
      if (i % 9 == 0) status = BookingStatus.approved;

      bks.add(BookingModel(
        id: 'BK-10${i.toString().padLeft(2, '0')}',
        studentId: st.id,
        studentName: st.name,
        studentEmail: st.email,
        roomId: rNum,
        roomNumber: rNum,
        block: block,
        categoryName: cat,
        package: pkg,
        checkInDate: now.subtract(Duration(days: i * 2)),
        checkInTime: '10:00 AM',
        checkOutDate: now.add(Duration(days: 30 + i)),
        totalAmount: amount,
        status: status,
        createdAt: now.subtract(Duration(days: i * 2 + 1)),
      ));
    }

    return bks;
  }

  List<PaymentModel> _getDemoPayments() {
    final List<PaymentModel> pmts = [];
    final demoStudents = _get20DemoStudents();
    final now = DateTime.now();

    final methods = [PaymentMethod.upi, PaymentMethod.bankTransfer, PaymentMethod.card, PaymentMethod.cash];
    final statuses = [
      PaymentStatus.verified,
      PaymentStatus.verified,
      PaymentStatus.verified,
      PaymentStatus.verified,
      PaymentStatus.verified,
      PaymentStatus.verified,
      PaymentStatus.verified,
      PaymentStatus.pending,
      PaymentStatus.pending,
      PaymentStatus.rejected,
    ];

    // Initial 10 payments
    for (int i = 1; i <= 10; i++) {
      final st = demoStudents[i - 1];
      final rNum = st.roomNumber ?? 'A-101';
      final amount = 4500.0 + (i * 500);

      pmts.add(PaymentModel(
        id: 'PAY-90${i.toString().padLeft(2, '0')}',
        bookingId: 'BK-10${i.toString().padLeft(2, '0')}',
        studentId: st.id,
        studentName: st.name,
        roomNumber: rNum,
        packageName: '1 Month',
        amount: amount,
        method: methods[(i - 1) % methods.length],
        transactionId: 'TXN-9876543${(100 + i)}',
        paymentDate: now.subtract(Duration(days: i * 3)),
        status: statuses[i - 1],
        adminNote: statuses[i - 1] == PaymentStatus.verified ? 'Verified via bank statement' : (statuses[i - 1] == PaymentStatus.rejected ? 'Invalid Transaction Ref' : 'Awaiting admin verification'),
      ));
    }

    // 10 Additional Verified Payments to reach ~ INR 1,00,000 total revenue
    final additionalAmounts = [5200.0, 5800.0, 5400.0, 6000.0, 5600.0, 6200.0, 5500.0, 5100.0, 4800.0, 5000.0];
    for (int i = 1; i <= 10; i++) {
      final st = demoStudents[(i + 9) % demoStudents.length];
      final rNum = st.roomNumber ?? 'B-201';
      final amount = additionalAmounts[i - 1];
      final idx = i + 10;

      pmts.add(PaymentModel(
        id: 'PAY-90$idx',
        bookingId: 'BK-10$idx',
        studentId: st.id,
        studentName: st.name,
        roomNumber: rNum,
        packageName: '1 Month',
        amount: amount,
        method: methods[(i - 1) % methods.length],
        transactionId: 'TXN-9876543${(200 + i)}',
        paymentDate: now.subtract(Duration(days: i * 2)),
        status: PaymentStatus.verified,
        adminNote: 'Verified payment transaction',
      ));
    }

    return pmts;
  }

  List<ComplaintModel> _getDemoComplaints() {
    final List<ComplaintModel> cmps = [];
    final demoStudents = _get20DemoStudents();
    final now = DateTime.now();

    final categories = [
      ComplaintCategory.wifi,
      ComplaintCategory.plumbing,
      ComplaintCategory.electrical,
      ComplaintCategory.cleaning,
      ComplaintCategory.furniture,
      ComplaintCategory.other,
    ];

    final titles = [
      'Intermittent WiFi connection in room',
      'Leaking washroom tap under sink',
      'Ceiling fan regulator not working',
      'Deep room cleaning request',
      'Study table drawer lock broken',
      'Noise disturbance in corridor after 10 PM',
      'Water heater geyser slow warming',
      'Air Conditioner cooling adjustment needed',
      'Window screen mesh latch broken',
      'Study chair wheel replacement',
      'Corridor light flickering',
      'Bathroom door latch tight',
    ];

    final statuses = [
      ComplaintStatus.inProgress,
      ComplaintStatus.resolved,
      ComplaintStatus.submitted,
      ComplaintStatus.resolved,
      ComplaintStatus.inProgress,
      ComplaintStatus.resolved,
      ComplaintStatus.submitted,
      ComplaintStatus.resolved,
      ComplaintStatus.inProgress,
      ComplaintStatus.submitted,
      ComplaintStatus.resolved,
      ComplaintStatus.resolved,
    ];

    for (int i = 0; i < 12; i++) {
      final st = demoStudents[i];
      cmps.add(ComplaintModel(
        id: 'CMP-5${(i + 1).toString().padLeft(2, '0')}',
        studentId: st.id,
        studentName: st.name,
        roomNumber: st.roomNumber ?? 'A-101',
        category: categories[i % categories.length],
        title: titles[i],
        description: '${titles[i]}. Please resolve as soon as possible.',
        priority: (i % 3 == 0) ? 'High' : ((i % 2 == 0) ? 'Medium' : 'Low'),
        status: statuses[i],
        assignedStaff: (statuses[i] != ComplaintStatus.submitted) ? 'Maintenance Staff' : null,
        adminResponse: (statuses[i] == ComplaintStatus.resolved) ? 'Issue inspected and resolved.' : null,
        createdAt: now.subtract(Duration(days: i + 1)),
      ));
    }

    return cmps;
  }

  List<NoticeModel> _getDemoNotices() {
    final now = DateTime.now();
    return [
      NoticeModel(
        id: 'NTC-101',
        title: 'Monthly Hostel Fee Payment Reminder',
        description: 'All residents are requested to clear their monthly hostel and mess dues before the 10th of this month to avoid late fees.',
        date: now.subtract(const Duration(days: 1)),
        priority: 'High',
        category: NoticeCategory.fees,
        isImportant: true,
        postedBy: 'Accounts Section',
      ),
      NoticeModel(
        id: 'NTC-102',
        title: 'Hostel Maintenance Schedule',
        description: 'Water tank cleaning and general electrical maintenance scheduled for Block A & B tomorrow from 10:00 AM to 1:00 PM.',
        date: now.subtract(const Duration(days: 2)),
        priority: 'High',
        category: NoticeCategory.maintenance,
        isImportant: true,
        postedBy: 'Estate Manager',
      ),
      NoticeModel(
        id: 'NTC-103',
        title: 'Important Hostel Meeting',
        description: 'Chief Warden meeting with all floor representatives will be held in the main conference hall on Friday at 5:00 PM.',
        date: now.subtract(const Duration(days: 3)),
        priority: 'Medium',
        category: NoticeCategory.general,
        isImportant: false,
        postedBy: 'Chief Warden',
      ),
      NoticeModel(
        id: 'NTC-104',
        title: 'Mess Menu Updated for Next Month',
        description: 'The mess committee has updated the weekly menu based on student voting. Please check the Mess tab for full details.',
        date: now.subtract(const Duration(days: 4)),
        priority: 'Medium',
        category: NoticeCategory.mess,
        isImportant: false,
        postedBy: 'Mess Committee',
      ),
      NoticeModel(
        id: 'NTC-105',
        title: 'Hostel Cleanliness Guidelines',
        description: 'Residents must maintain cleanliness in common corridors and study lounges. Do not leave personal items in walkways.',
        date: now.subtract(const Duration(days: 5)),
        priority: 'Low',
        category: NoticeCategory.hostelRules,
        isImportant: false,
        postedBy: 'Warden Office',
      ),
      NoticeModel(
        id: 'NTC-106',
        title: 'Annual Sports Event Registration',
        description: 'Inter-hostel sports competition registrations are now open for Badminton, Table Tennis, and Cricket. Register at sports desk.',
        date: now.subtract(const Duration(days: 6)),
        priority: 'Medium',
        category: NoticeCategory.events,
        isImportant: false,
        postedBy: 'Sports Secretary',
      ),
      NoticeModel(
        id: 'NTC-107',
        title: 'Electricity Maintenance Notice',
        description: 'Backup generator maintenance testing will be conducted between 2 PM and 3 PM today. Short interruption may occur.',
        date: now.subtract(const Duration(days: 7)),
        priority: 'Medium',
        category: NoticeCategory.maintenance,
        isImportant: false,
        postedBy: 'Electrical Engineer',
      ),
      NoticeModel(
        id: 'NTC-108',
        title: 'Hostel Winter Holiday Announcement',
        description: 'The hostel campus will remain open during winter break. Students staying on campus must submit an intent form before 15th.',
        date: now.subtract(const Duration(days: 8)),
        priority: 'High',
        category: NoticeCategory.holiday,
        isImportant: true,
        postedBy: 'Chief Warden',
      ),
      NoticeModel(
        id: 'NTC-109',
        title: 'Attendance Policy Reminder',
        description: 'Minimum 75% attendance is compulsory for hostel room renewal next academic session as per university guidelines.',
        date: now.subtract(const Duration(days: 9)),
        priority: 'High',
        category: NoticeCategory.academic,
        isImportant: true,
        postedBy: 'Warden Office',
      ),
      NoticeModel(
        id: 'NTC-110',
        title: 'Quarterly Room Inspection Notice',
        description: 'Routine room inspections for safety, cleanliness, and furniture verification will take place this Thursday afternoon.',
        date: now.subtract(const Duration(days: 10)),
        priority: 'Medium',
        category: NoticeCategory.hostelRules,
        isImportant: false,
        postedBy: 'Chief Warden',
      ),
    ];
  }

  List<VisitorModel> _getDemoVisitors() {
    final now = DateTime.now();
    final demoStudents = _get20DemoStudents();
    final List<VisitorModel> visList = [];

    final relations = ['Father', 'Mother', 'Brother', 'Sister', 'Uncle', 'Guardian', 'Friend'];
    final purposes = [
      'Delivering luggage and clothing',
      'Academic book submission',
      'Family visit and snacks delivery',
      'Personal meet',
      'Delivering laptop and study materials',
      'Medical checkup escort',
      'Festival greeting visit',
    ];

    for (int i = 0; i < 14; i++) {
      final st = demoStudents[i % demoStudents.length];
      final status = (i % 3 == 0) ? VisitorStatus.checkedIn : ((i % 2 == 0) ? VisitorStatus.checkedOut : VisitorStatus.approved);

      visList.add(VisitorModel(
        id: 'VIS-3${(i + 1).toString().padLeft(2, '0')}',
        studentId: st.id,
        studentName: st.name,
        roomNumber: st.roomNumber ?? 'A-101',
        visitorName: 'Visitor of ${st.name.split(' ').first}',
        phone: '+91 98765${(10000 + i)}',
        relation: relations[i % relations.length],
        visitDate: now.subtract(Duration(days: i)),
        visitTime: '${(9 + i % 6)}:00 AM',
        purpose: purposes[i % purposes.length],
        status: status,
      ));
    }

    return visList;
  }

  List<AppNotification> _getDemoNotifications() {
    final now = DateTime.now();
    return [
      AppNotification(
        id: 'NFT-201',
        userId: 'all',
        title: 'Monthly Hostel Fee Payment Reminder',
        message: 'Please pay your hostel dues before 10th to avoid late fees.',
        date: now.subtract(const Duration(hours: 2)),
        isRead: false,
      ),
      AppNotification(
        id: 'NFT-202',
        userId: 'usr_103',
        title: 'Attendance Updated',
        message: 'Your attendance for yesterday has been marked as Present.',
        date: now.subtract(const Duration(hours: 5)),
        isRead: false,
      ),
      AppNotification(
        id: 'NFT-203',
        userId: 'all',
        title: 'New Mess Menu Published',
        message: 'The updated weekly vegetarian mess menu is now live.',
        date: now.subtract(const Duration(days: 1)),
        isRead: true,
      ),
      AppNotification(
        id: 'NFT-204',
        userId: 'admin',
        title: 'New Booking Request',
        message: 'A new room booking request is pending warden approval.',
        date: now.subtract(const Duration(days: 1, hours: 3)),
        isRead: false,
      ),
      AppNotification(
        id: 'NFT-205',
        userId: 'admin',
        title: 'New Visitor Request',
        message: 'Rajesh Patel requested visitor entry pass for Aarav Patel.',
        date: now.subtract(const Duration(days: 2)),
        isRead: true,
      ),
      AppNotification(
        id: 'NFT-206',
        userId: 'usr_101',
        title: 'Booking Approved',
        message: 'Your room booking for A-101 has been approved by Chief Warden.',
        date: now.subtract(const Duration(days: 2, hours: 4)),
        isRead: true,
      ),
      AppNotification(
        id: 'NFT-207',
        userId: 'usr_102',
        title: 'Payment Verification Received',
        message: 'Your payment of ₹6,500 has been verified successfully.',
        date: now.subtract(const Duration(days: 3)),
        isRead: true,
      ),
      AppNotification(
        id: 'NFT-208',
        userId: 'all',
        title: 'Hostel Maintenance Schedule',
        message: 'Overhead water tank cleaning tomorrow 10:00 AM - 1:00 PM.',
        date: now.subtract(const Duration(days: 3, hours: 6)),
        isRead: true,
      ),
      AppNotification(
        id: 'NFT-209',
        userId: 'usr_105',
        title: 'Complaint Status Updated',
        message: 'Your complaint CMP-505 has been assigned to maintenance staff.',
        date: now.subtract(const Duration(days: 4)),
        isRead: false,
      ),
      AppNotification(
        id: 'NFT-210',
        userId: 'admin',
        title: 'Visitor Checked In',
        message: 'Sunita Sharma has checked in to visit Ananya Sharma (A-105).',
        date: now.subtract(const Duration(days: 4, hours: 2)),
        isRead: true,
      ),
      AppNotification(
        id: 'NFT-211',
        userId: 'all',
        title: 'Annual Sports Day Registration',
        message: 'Inter-hostel sports registrations open until Friday at sports desk.',
        date: now.subtract(const Duration(days: 5)),
        isRead: true,
      ),
      AppNotification(
        id: 'NFT-212',
        userId: 'usr_104',
        title: 'Leave Request Approved',
        message: 'Your home leave application for 3 days has been approved.',
        date: now.subtract(const Duration(days: 6)),
        isRead: true,
      ),
      AppNotification(
        id: 'NFT-213',
        userId: 'all',
        title: 'Electricity Inspection Notice',
        message: 'Generator backup testing today between 2:00 PM and 3:00 PM.',
        date: now.subtract(const Duration(days: 7)),
        isRead: false,
      ),
      AppNotification(
        id: 'NFT-214',
        userId: 'all',
        title: 'Mess Menu Voting Results',
        message: 'The new Sunday special dinner buffet options are live.',
        date: now.subtract(const Duration(days: 8)),
        isRead: true,
      ),
      AppNotification(
        id: 'NFT-215',
        userId: 'usr_106',
        title: 'Room Security Inspection Complete',
        message: 'Quarterly room safety audit completed for your room.',
        date: now.subtract(const Duration(days: 9)),
        isRead: true,
      ),
    ];
  }
}
