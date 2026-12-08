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
    todayMenu: MealMenu(
      breakfast: 'Masala Dosa, Sambhar & Tea/Coffee',
      lunch: 'Paneer Butter Masala, Dal Makhani, Roti, Rice & Salad',
      snacks: 'Samosa, Veg Sandwich & Tea',
      dinner: 'Dal Tadka, Mix Veg, Jeera Rice, Chapati & Gulab Jamun',
    ),
  );
  List<VisitorModel> visitors = [];
  List<AppNotification> notifications = [];
  List<Map<String, String>> rules = [];

  StreamSubscription? _roomsSubscription;

  void _initData() {
    _loadRegisteredUsers();
    _initMockRoomsAndData();
    _listenToRoomsFromFirebase();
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

  void _loadRegisteredUsers() {
    try {
      final rawJson = LocalStore.getString('dormease_registered_users');
      if (rawJson != null && rawJson.isNotEmpty) {
        final List<dynamic> jsonList = jsonDecode(rawJson);
        users = jsonList.map((j) => UserModel.fromJson(j)).toList();
      }
    } catch (_) {}

    // If no users were saved yet in LocalStore, initialize default registered accounts
    if (users.isEmpty) {
      final studentKaran = UserModel(
        id: 'usr_1',
        name: 'Karan Sharma',
        email: 'karan@dormease.com',
        password: 'karan123',
        role: UserRole.student,
        rollNumber: 'DE-2023-104',
        phone: '+91 9876543210',
        roomNumber: '302',
        block: 'Block B',
        address: '123 Park Street, New Delhi',
        emergencyContact: '+91 9876500000',
        guardianName: 'Rajesh Sharma',
        guardianPhone: '+91 9876500001',
        attendancePercentage: 92.0,
        messDues: 0.0,
        status: 'Active',
      );

      final studentAnanya = UserModel(
        id: 'usr_2',
        name: 'Ananya Roy',
        email: 'ananya@dormease.com',
        password: 'ananya12',
        role: UserRole.student,
        rollNumber: 'DE-2023-108',
        phone: '+91 9811223344',
        roomNumber: '201',
        block: 'Block B',
        address: '45 Lake View, Kolkata',
        attendancePercentage: 95.5,
        messDues: 500.0,
        status: 'Active',
      );

      users = [studentKaran, studentAnanya];
      _saveRegisteredUsers();
    }
  }

  void _saveRegisteredUsers() {
    try {
      final jsonList = users.map((u) => u.toJson()).toList();
      LocalStore.setString('dormease_registered_users', jsonEncode(jsonList));
    } catch (_) {}
  }

  void _initMockRoomsAndData() {
    // Rooms
    rooms = _get20DemoRooms();

    // Bookings
    bookings = [
      BookingModel(
        id: 'BK-1001',
        studentId: 'usr_1',
        studentName: 'Karan Sharma',
        studentEmail: 'karan@dormease.com',
        roomId: 'rm_302',
        roomNumber: '302',
        block: 'Block B',
        categoryName: 'Deluxe',
        package: BookingPackage.monthly,
        checkInDate: DateTime.now().subtract(const Duration(days: 15)),
        checkInTime: '10:00 AM',
        checkOutDate: DateTime.now().add(const Duration(days: 15)),
        totalAmount: 7500,
        status: BookingStatus.confirmed,
        createdAt: DateTime.now().subtract(const Duration(days: 16)),
      ),
    ];

    // Payments
    payments = [
      PaymentModel(
        id: 'PAY-9001',
        bookingId: 'BK-1001',
        studentId: 'usr_1',
        studentName: 'Karan Sharma',
        roomNumber: '302',
        packageName: '1 Month',
        amount: 7500,
        method: PaymentMethod.upi,
        transactionId: 'UPI-98765432100',
        paymentDate: DateTime.now().subtract(const Duration(days: 15)),
        status: PaymentStatus.verified,
        adminNote: 'Payment verified via bank statement.',
      ),
    ];

    // Complaints
    complaints = [
      ComplaintModel(
        id: 'CMP-501',
        studentId: 'usr_1',
        studentName: 'Karan Sharma',
        roomNumber: '302',
        category: ComplaintCategory.wifi,
        title: 'Intermittent WiFi connectivity in Room 302',
        description: 'The Wi-Fi signal drops frequently in the evening hours between 8 PM and 11 PM.',
        priority: 'Medium',
        status: ComplaintStatus.inProgress,
        assignedStaff: 'Ramesh (Network Engineer)',
        adminResponse: 'Tech team assigned. Router reboot and band re-configuration scheduled today at 4:00 PM.',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];

    // Notices
    notices = [
      NoticeModel(
        id: 'NTC-101',
        title: 'Water Supply Maintenance Schedule',
        description: 'Water supply to Block A & Block B will be temporarily paused tomorrow between 10:00 AM and 01:00 PM for overhead tank cleaning and plumbing maintenance.',
        date: DateTime.now().subtract(const Duration(days: 1)),
        priority: 'High',
        category: NoticeCategory.maintenance,
        isImportant: true,
        postedBy: 'Chief Warden',
      ),
      NoticeModel(
        id: 'NTC-102',
        title: 'Mess Menu Special Weekend Dinner',
        description: 'This Sunday mess dinner will feature a special buffet including South Indian specialties, North Indian paneer curries, and desserts.',
        date: DateTime.now().subtract(const Duration(days: 3)),
        priority: 'Medium',
        category: NoticeCategory.mess,
        isImportant: false,
        postedBy: 'Mess Committee',
      ),
    ];

    // Visitors
    visitors = [
      VisitorModel(
        id: 'VIS-301',
        studentId: 'usr_1',
        studentName: 'Karan Sharma',
        roomNumber: '302',
        visitorName: 'Rajesh Sharma',
        phone: '+91 9876500001',
        relation: 'Father',
        visitDate: DateTime.now().add(const Duration(days: 1)),
        visitTime: '04:00 PM',
        purpose: 'Delivering luggage and winter clothes',
        status: VisitorStatus.approved,
      ),
    ];

    // Notifications
    notifications = [
      AppNotification(
        id: 'NFT-1',
        userId: 'usr_1',
        title: 'Booking Approved',
        message: 'Your booking request for C-401 has been approved. Please proceed to payment.',
        date: DateTime.now().subtract(const Duration(days: 1)),
        isRead: false,
      ),
    ];

    // Rules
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

    if (existingUserIndex == -1) {
      return LoginResult.noAccountFound;
    }

    final user = users[existingUserIndex];
    if (user.password != password) {
      return LoginResult.incorrectPassword;
    }

    currentUser = user;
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
  Future<bool> seedDemoRoomsIfAdmin() async {
    if (currentUser?.role != UserRole.admin) return false;
    try {
      final demoRooms = _get20DemoRooms();
      for (var r in demoRooms) {
        await _firestore.collection('rooms').doc(r.id).set(r.toJson(), SetOptions(merge: true));
      }
      return true;
    } catch (e) {
      debugPrint('Error seeding demo rooms as admin: $e');
      rethrow;
    }
  }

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

  List<RoomModel> _get20DemoRooms() {
    return [
      // --- STANDARD ROOMS (8 Rooms: A-101 to A-108) ---
      RoomModel(
        id: 'A-101',
        roomNumber: 'A-101',
        block: 'Block A',
        floor: 1,
        category: RoomCategory.standard,
        totalBeds: 4,
        occupiedBeds: 4,
        priceHourly6: 150,
        priceHourly12: 250,
        priceHourly24: 400,
        priceMonthly: 4000,
        price6Months: 22000,
        priceYearly: 42000,
        facilities: ['Bed', 'Fan', 'Study Chair', 'Common Bathroom', 'Daily Housekeeping', 'Storage Locker'],
        description: 'A-101 is a vibrant, quad-sharing Standard room designed specifically for focused academic students. Features ergonomic personal study chairs, dedicated overhead storage lockers, and expansive window ventilation providing constant fresh air. Located conveniently on the first floor near the main study lounge and central laundry area. The common washroom facilities are cleaned twice daily by housekeeping staff.',
        rules: 'Keep noise levels low after 10 PM. No heavy electric appliances.',
        imageUrl: 'https://images.unsplash.com/photo-1555854877-bab0e564b8d5?q=80&w=800',
        status: RoomStatus.full,
      ),
      RoomModel(
        id: 'A-102',
        roomNumber: 'A-102',
        block: 'Block A',
        floor: 1,
        category: RoomCategory.standard,
        totalBeds: 4,
        occupiedBeds: 2,
        priceHourly6: 150,
        priceHourly12: 250,
        priceHourly24: 400,
        priceMonthly: 4200,
        price6Months: 23000,
        priceYearly: 44000,
        facilities: ['Bed', 'Fan', 'Study Desk', 'Common Bathroom', 'Daily Housekeeping', 'Locker'],
        description: 'Room A-102 offers a spacious quad layout with 2 open beds available for immediate occupancy. Receives abundant natural morning sunlight and includes individual wooden study desks with power outlets. Perfect for engineering and medical students seeking a quiet, cooperative study environment. High-speed central Wi-Fi access covers the room seamlessly with dedicated power backup for fans.',
        rules: 'Standard hostel decorum applies. Maintain room cleanliness.',
        imageUrl: 'https://images.unsplash.com/photo-1595526114035-0d45ed16cfbf?q=80&w=800',
        status: RoomStatus.partiallyOccupied,
      ),
      RoomModel(
        id: 'A-103',
        roomNumber: 'A-103',
        block: 'Block A',
        floor: 1,
        category: RoomCategory.standard,
        totalBeds: 4,
        occupiedBeds: 0,
        priceHourly6: 150,
        priceHourly12: 250,
        priceHourly24: 400,
        priceMonthly: 4200,
        price6Months: 23000,
        priceYearly: 44000,
        facilities: ['Bed', 'Fan', 'Study Desk', 'Common Bathroom', 'Cleaning', 'Window View'],
        description: 'A-103 is a freshly repainted Standard room with brand-new orthopaedic mattresses and individual study tables. Features a scenic garden view from the east window and high ceilings for natural cooling during summer. Shared bathroom facilities are located right across the hallway with 24/7 hot water supply. An ideal choice for group of friends looking to stay together.',
        rules: 'No smoking. Maintain hostel silence hours.',
        imageUrl: 'https://images.unsplash.com/photo-1513694203232-719a280e022f?q=80&w=800',
        status: RoomStatus.available,
      ),
      RoomModel(
        id: 'A-104',
        roomNumber: 'A-104',
        block: 'Block A',
        floor: 1,
        category: RoomCategory.standard,
        totalBeds: 4,
        occupiedBeds: 3,
        priceHourly6: 160,
        priceHourly12: 260,
        priceHourly24: 420,
        priceMonthly: 4500,
        price6Months: 25000,
        priceYearly: 48000,
        facilities: ['Bed', 'Fan', 'Study Desk', 'Common Bathroom', 'Daily Housekeeping'],
        description: 'A-104 provides a well-organized four-bed standard setup equipped with ceiling fans and individual wardrobes. The room maintains a disciplined and quiet atmosphere conducive to night studying. Located close to the ground-floor mess hall and warden room for quick access. Clean drinking water filter dispensers are situated nearby on the floor.',
        rules: 'No heavy appliances without prior permission.',
        imageUrl: 'https://images.unsplash.com/photo-1540518614846-7eded433c457?q=80&w=800',
        status: RoomStatus.partiallyOccupied,
      ),
      RoomModel(
        id: 'A-105',
        roomNumber: 'A-105',
        block: 'Block A',
        floor: 1,
        category: RoomCategory.standard,
        totalBeds: 4,
        occupiedBeds: 1,
        priceHourly6: 160,
        priceHourly12: 260,
        priceHourly24: 420,
        priceMonthly: 4500,
        price6Months: 25000,
        priceYearly: 48000,
        facilities: ['Bed', 'Fan', 'Study Table', 'Common Bathroom', 'Personal Locker'],
        description: 'Room A-105 is a comfortable quad shared room with modern steel frame beds and personal lockable storage drawers. Features large sliding windows with mosquito nets ensuring cross-ventilation. Maintained under daily hostel housekeeping services with weekly deep sanitation. A warm and welcoming room suitable for new undergraduate students.',
        rules: 'Keep common area clean.',
        imageUrl: 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?q=80&w=800',
        status: RoomStatus.partiallyOccupied,
      ),
      RoomModel(
        id: 'A-106',
        roomNumber: 'A-106',
        block: 'Block A',
        floor: 2,
        category: RoomCategory.standard,
        totalBeds: 3,
        occupiedBeds: 1,
        priceHourly6: 180,
        priceHourly12: 280,
        priceHourly24: 450,
        priceMonthly: 4800,
        price6Months: 26500,
        priceYearly: 51000,
        facilities: ['Bed', 'Fan', 'Study Desk', 'Common Bathroom', 'High-Speed WiFi'],
        description: 'A-106 is a cozy second-floor triple-sharing Standard room offering extra legroom and dedicated book racks for each resident. Equipped with high-speed internet access for uninterrupted online lectures and exam preparation. Located away from main staircase noise, ensuring an uninterrupted peaceful sleeping and studying environment.',
        rules: 'Quiet hours after 10:30 PM.',
        imageUrl: 'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?q=80&w=800',
        status: RoomStatus.partiallyOccupied,
      ),
      RoomModel(
        id: 'A-107',
        roomNumber: 'A-107',
        block: 'Block A',
        floor: 2,
        category: RoomCategory.standard,
        totalBeds: 3,
        occupiedBeds: 3,
        priceHourly6: 180,
        priceHourly12: 280,
        priceHourly24: 450,
        priceMonthly: 4800,
        price6Months: 26500,
        priceYearly: 51000,
        facilities: ['Bed', 'Fan', 'Study Desk', 'Common Bathroom', 'Balcony Access'],
        description: 'Room A-107 is a popular triple occupancy room featuring direct access to a quiet floor balcony overlooking the hostel courtyard. Complete with heavy-duty ceiling fans, full-length wardrobes, and personal reading lamps. Residents enjoy a friendly, collaborative academic ambiance with zero evening disturbances.',
        rules: 'Keep balcony area tidy.',
        imageUrl: 'https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?q=80&w=800',
        status: RoomStatus.full,
      ),
      RoomModel(
        id: 'A-108',
        roomNumber: 'A-108',
        block: 'Block A',
        floor: 2,
        category: RoomCategory.standard,
        totalBeds: 3,
        occupiedBeds: 0,
        priceHourly6: 200,
        priceHourly12: 300,
        priceHourly24: 500,
        priceMonthly: 5000,
        price6Months: 28000,
        priceYearly: 54000,
        facilities: ['Bed', 'Fan', 'Study Desk', 'Common Bathroom', 'Housekeeping', 'Locker'],
        description: 'A-108 is a premium-tier Standard triple room on the second floor with newly upgraded wooden study stations and lockable steel cupboards. Designed with wide windows ensuring maximum airflow and natural daylight throughout the day. Includes daily room cleaning, garbage collection, and prompt maintenance response.',
        rules: 'Standard hostel rules apply.',
        imageUrl: 'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?q=80&w=800',
        status: RoomStatus.available,
      ),

      // --- DELUXE ROOMS (7 Rooms: B-201 to B-207) ---
      RoomModel(
        id: 'B-201',
        roomNumber: 'B-201',
        block: 'Block B',
        floor: 2,
        category: RoomCategory.deluxe,
        totalBeds: 2,
        occupiedBeds: 1,
        priceHourly6: 250,
        priceHourly12: 400,
        priceHourly24: 700,
        priceMonthly: 6000,
        price6Months: 34000,
        priceYearly: 65000,
        facilities: ['Bed', 'Air Conditioner (AC)', 'High-Speed WiFi', 'Study Table', 'Attached Bathroom', 'Personal Locker'],
        description: 'Room B-201 is a modern Deluxe twin-sharing room featuring an energy-efficient split AC, attached bathroom with shower, and 200Mbps Wi-Fi. Outfitted with ergonomic study chairs, modern laminate wardrobes, and soundproof double-glazed windows. Perfectly tailored for senior students and postgraduate scholars wanting privacy and top-tier climate control.',
        rules: 'Turn off AC when leaving room. No unregistered visitors.',
        imageUrl: 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?q=80&w=800',
        status: RoomStatus.partiallyOccupied,
      ),
      RoomModel(
        id: 'B-202',
        roomNumber: 'B-202',
        block: 'Block B',
        floor: 2,
        category: RoomCategory.deluxe,
        totalBeds: 2,
        occupiedBeds: 0,
        priceHourly6: 280,
        priceHourly12: 450,
        priceHourly24: 750,
        priceMonthly: 6500,
        price6Months: 36000,
        priceYearly: 70000,
        facilities: ['Bed', 'Air Conditioner (AC)', 'High-Speed WiFi', 'Study Desk', 'Attached Bathroom', 'Balcony'],
        description: 'B-202 is an elegant Deluxe double room boasting a private balcony with scenic sunset views. Comes fully furnished with dual split AC units, attached western-style washroom, high-speed fiber internet, and individual study nooks. Excellent choice for roommates looking for high comfort and premium residential living.',
        rules: 'Keep balcony area clean.',
        imageUrl: 'https://images.unsplash.com/photo-1598928506311-c55ded91a20c?q=80&w=800',
        status: RoomStatus.available,
      ),
      RoomModel(
        id: 'B-203',
        roomNumber: 'B-203',
        block: 'Block B',
        floor: 2,
        category: RoomCategory.deluxe,
        totalBeds: 2,
        occupiedBeds: 2,
        priceHourly6: 280,
        priceHourly12: 450,
        priceHourly24: 750,
        priceMonthly: 6800,
        price6Months: 38000,
        priceYearly: 73000,
        facilities: ['Bed', 'Air Conditioner (AC)', 'High-Speed WiFi', 'Study Table', 'Attached Bathroom', 'Locker'],
        description: 'B-203 features a sleek twin-bed arrangement complete with remote-controlled air conditioning, attached tiled bath, and dedicated storage units. The room gets excellent cross-breeze and includes full blackout curtains for deep restful sleep. Fully maintained with bi-weekly AC servicing and daily floor cleaning.',
        rules: 'Maintain cleanliness and silence during night hours.',
        imageUrl: 'https://images.unsplash.com/photo-1566665797739-1674de7a421a?q=80&w=800',
        status: RoomStatus.full,
      ),
      RoomModel(
        id: 'B-204',
        roomNumber: 'B-204',
        block: 'Block B',
        floor: 2,
        category: RoomCategory.deluxe,
        totalBeds: 2,
        occupiedBeds: 1,
        priceHourly6: 300,
        priceHourly12: 500,
        priceHourly24: 850,
        priceMonthly: 7200,
        price6Months: 40000,
        priceYearly: 76000,
        facilities: ['Bed', 'Air Conditioner (AC)', 'High-Speed WiFi', 'Study Desk', 'Attached Bathroom', 'Wardrobe'],
        description: 'Room B-204 offers refined Deluxe double accommodation equipped with silent inverter AC, attached sanitary facilities, and custom wooden study desks with LED lamps. Features dedicated optical fiber Wi-Fi access points inside the room ensuring low-latency internet connectivity for online exams and coursework.',
        rules: 'AC maintenance every month.',
        imageUrl: 'https://images.unsplash.com/photo-1591088398332-8a7791972843?q=80&w=800',
        status: RoomStatus.partiallyOccupied,
      ),
      RoomModel(
        id: 'B-205',
        roomNumber: 'B-205',
        block: 'Block B',
        floor: 3,
        category: RoomCategory.deluxe,
        totalBeds: 2,
        occupiedBeds: 0,
        priceHourly6: 300,
        priceHourly12: 500,
        priceHourly24: 850,
        priceMonthly: 7500,
        price6Months: 42000,
        priceYearly: 80000,
        facilities: ['Bed', 'Air Conditioner (AC)', 'High-Speed WiFi', 'Study Table', 'Attached Bathroom', 'Balcony View'],
        description: 'B-205 is a bright third-floor Deluxe room with elevated courtyard views and a private attached bathroom. Includes powerful split cooling, soft orthopaedic mattresses, modular wardrobes, and personal lockable drawers. The serene third-floor elevation guarantees complete peace and quiet during study hours.',
        rules: 'Curfew time: Entry before 10 PM.',
        imageUrl: 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?q=80&w=800',
        status: RoomStatus.available,
      ),
      RoomModel(
        id: 'B-206',
        roomNumber: 'B-206',
        block: 'Block B',
        floor: 3,
        category: RoomCategory.deluxe,
        totalBeds: 2,
        occupiedBeds: 1,
        priceHourly6: 320,
        priceHourly12: 520,
        priceHourly24: 900,
        priceMonthly: 7800,
        price6Months: 43500,
        priceYearly: 83000,
        facilities: ['Bed', 'Air Conditioner (AC)', 'High-Speed WiFi', 'Study Table', 'Attached Bathroom', 'Housekeeping'],
        description: 'B-206 is a Deluxe twin room offering plush interior furnishings, powerful air conditioning, and attached washroom with instant water geyser. Designed with spacious study tables featuring multiple electrical charging ports and warm ambient lighting. Maintained with daily room cleaning and fresh linen changes.',
        rules: 'No heavy electrical appliances.',
        imageUrl: 'https://images.unsplash.com/photo-1540518614846-7eded433c457?q=80&w=800',
        status: RoomStatus.partiallyOccupied,
      ),
      RoomModel(
        id: 'B-207',
        roomNumber: 'B-207',
        block: 'Block B',
        floor: 3,
        category: RoomCategory.deluxe,
        totalBeds: 2,
        occupiedBeds: 0,
        priceHourly6: 350,
        priceHourly12: 550,
        priceHourly24: 950,
        priceMonthly: 8000,
        price6Months: 45000,
        priceYearly: 86000,
        facilities: ['Bed', 'Air Conditioner (AC)', 'High-Speed WiFi', 'Study Desk', 'Attached Bathroom', 'Balcony'],
        description: 'Room B-207 is a premier Deluxe twin-sharing suite with private balcony access, split air conditioning, and attached modern bathroom. Furnished with designer study desks, posture-correct executive chairs, and spacious two-door wardrobes. Offers an exclusive blend of luxury, comfort, and student convenience.',
        rules: 'Balcony area must be kept clean.',
        imageUrl: 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?q=80&w=800',
        status: RoomStatus.available,
      ),

      // --- PREMIUM / EXECUTIVE ROOMS (5 Rooms: C-301 to C-305) ---
      RoomModel(
        id: 'C-301',
        roomNumber: 'C-301',
        block: 'Block C',
        floor: 3,
        category: RoomCategory.premium,
        totalBeds: 1,
        occupiedBeds: 0,
        priceHourly6: 450,
        priceHourly12: 750,
        priceHourly24: 1200,
        priceMonthly: 9000,
        price6Months: 50000,
        priceYearly: 96000,
        facilities: ['Premium Bed', 'Air Conditioner (AC)', 'High-Speed WiFi', 'Food / Mess Included', 'Attached Bathroom', 'Study Station', 'Wardrobe'],
        description: 'C-301 is an Executive Single Suite offering ultimate privacy and luxury living. Features a king-single orthopaedic bed, split AC, attached luxury bathroom with geyser, and 300Mbps fiber broadband. Includes 3-time daily gourmet mess meals delivered to room upon request and full laundry services.',
        rules: 'Single occupancy only. Visitors in lounge only.',
        imageUrl: 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?q=80&w=800',
        status: RoomStatus.available,
      ),
      RoomModel(
        id: 'C-302',
        roomNumber: 'C-302',
        block: 'Block C',
        floor: 3,
        category: RoomCategory.premium,
        totalBeds: 1,
        occupiedBeds: 1,
        priceHourly6: 500,
        priceHourly12: 800,
        priceHourly24: 1300,
        priceMonthly: 10000,
        price6Months: 56000,
        priceYearly: 105000,
        facilities: ['Premium Bed', 'Air Conditioner (AC)', 'High-Speed WiFi', 'Food / Mess Included', 'Attached Bathroom', 'Daily Housekeeping', 'Laundry'],
        description: 'C-302 is a fully-serviced Executive Single Room tailored for medical interns and research scholars requiring an exclusive quiet sanctuary. Equipped with climate control, executive study station, LED smart light setup, attached private bathroom, daily room turnaround, and unlimited mess dining included.',
        rules: 'Quiet study environment required.',
        imageUrl: 'https://images.unsplash.com/photo-1590490360182-c33d57733427?q=80&w=800',
        status: RoomStatus.full,
      ),
      RoomModel(
        id: 'C-303',
        roomNumber: 'C-303',
        block: 'Block C',
        floor: 3,
        category: RoomCategory.premium,
        totalBeds: 1,
        occupiedBeds: 0,
        priceHourly6: 550,
        priceHourly12: 850,
        priceHourly24: 1400,
        priceMonthly: 10500,
        price6Months: 59000,
        priceYearly: 112000,
        facilities: ['Premium Bed', 'Air Conditioner (AC)', 'High-Speed WiFi', 'Food / Mess Included', 'Attached Bathroom', 'Balcony', 'Laundry Service'],
        description: 'Room C-303 is an ultra-luxurious Executive Single Suite featuring a private panoramic balcony overlooking campus greenery. Fully loaded with inverter AC, attached bathroom, high-speed Wi-Fi, comprehensive mess meals, full laundry care, and premium hardwood study desk with ergonomic chair.',
        rules: 'No smoking. Maintain room decorum.',
        imageUrl: 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?q=80&w=800',
        status: RoomStatus.available,
      ),
      RoomModel(
        id: 'C-304',
        roomNumber: 'C-304',
        block: 'Block C',
        floor: 4,
        category: RoomCategory.premium,
        totalBeds: 1,
        occupiedBeds: 0,
        priceHourly6: 580,
        priceHourly12: 900,
        priceHourly24: 1500,
        priceMonthly: 11500,
        price6Months: 64000,
        priceYearly: 122000,
        facilities: ['Premium Bed', 'Air Conditioner (AC)', 'High-Speed WiFi', 'Food / Mess Included', 'Attached Bathroom', 'Daily Housekeeping', 'Personal Locker', 'Laundry'],
        description: 'C-304 is a top-floor Executive Single Suite providing tranquility, high-speed gigabit Wi-Fi, and 5-star student amenities. Complete with personal refrigerator, attached bathroom, split air conditioning, full mess catering, daily maid housekeeping, and 24/7 power backup.',
        rules: 'Single resident occupancy.',
        imageUrl: 'https://images.unsplash.com/photo-1598928506311-c55ded91a20c?q=80&w=800',
        status: RoomStatus.available,
      ),
      RoomModel(
        id: 'C-305',
        roomNumber: 'C-305',
        block: 'Block C',
        floor: 4,
        category: RoomCategory.premium,
        totalBeds: 1,
        occupiedBeds: 0,
        priceHourly6: 600,
        priceHourly12: 1000,
        priceHourly24: 1600,
        priceMonthly: 12000,
        price6Months: 68000,
        priceYearly: 130000,
        facilities: ['Premium Bed', 'Air Conditioner (AC)', 'High-Speed WiFi', 'Food / Mess Included', 'Attached Bathroom', 'Balcony', 'Daily Housekeeping', 'Laundry Service', 'Premium Furniture'],
        description: 'C-305 represents the pinnacle of hostel accommodation in DormEase. This Master Executive Single Suite features private balcony views, plush orthopaedic queen bed, silent multi-stage split AC, attached luxury washroom, all-inclusive 4-meal mess subscription, and dedicated priority laundry and room maintenance.',
        rules: 'Executive suite decorum applies.',
        imageUrl: 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?q=80&w=800',
        status: RoomStatus.available,
      ),
    ];
  }
}
