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
      users = _get20DemoStudents();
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
    rooms = _get60DemoRooms();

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

  Future<void> saveAttendanceRecord(AttendanceRecord record) async {
    try {
      await _firestore.collection('attendance').doc(record.id).set(record.toJson(), SetOptions(merge: true));
      final index = attendanceRecords.indexWhere((a) => a.id == record.id);
      if (index != -1) {
        attendanceRecords[index] = record;
      } else {
        attendanceRecords.add(record);
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error saving attendance: $e');
      rethrow;
    }
  }

  Future<void> loadAttendanceFromFirebase() async {
    try {
      final snapshot = await _firestore.collection('attendance').get();
      if (snapshot.docs.isNotEmpty) {
        attendanceRecords = snapshot.docs.map((doc) => AttendanceRecord.fromJson(doc.data(), doc.id)).toList();
      } else {
        attendanceRecords = _generate6MonthsAttendanceRecords();
        for (var r in attendanceRecords) {
          _firestore.collection('attendance').doc(r.id).set(r.toJson(), SetOptions(merge: true));
        }
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading attendance: $e');
      if (attendanceRecords.isEmpty) {
        attendanceRecords = _generate6MonthsAttendanceRecords();
        notifyListeners();
      }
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
      final demoRooms = _get60DemoRooms();
      for (var r in demoRooms) {
        await _firestore.collection('rooms').doc(r.id).set(r.toJson(), SetOptions(merge: true));
      }
      final demoStudents = _get20DemoStudents();
      for (var s in demoStudents) {
        await _firestore.collection('users').doc(s.id).set(s.toJson(), SetOptions(merge: true));
      }
      return true;
    } catch (e) {
      debugPrint('Error seeding demo data as admin: $e');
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
      final emailName = (name == 'Dharmik V') ? 'dharmik' : name.toLowerCase().replaceAll(' ', '');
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
      ));
    }

    return demoStudents;
  }

  List<AttendanceRecord> _generate6MonthsAttendanceRecords() {
    final List<AttendanceRecord> records = [];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final demoStudents = _get20DemoStudents();

    for (int sIdx = 0; sIdx < demoStudents.length; sIdx++) {
      final st = demoStudents[sIdx];
      final isDharmik = st.email == 'dharmik@dormease.com' || st.name.contains('Dharmik');

      for (int i = 1; i <= 180; i++) {
        final date = today.subtract(Duration(days: i));
        final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
        final docId = '${st.id}_$dateKey';

        AttendanceStatus status = AttendanceStatus.present;
        String? note;

        if (isDharmik) {
          if (i == 14 || i == 45 || i == 82 || i == 124) {
            status = AttendanceStatus.absent;
            note = 'Uninformed Absence';
          } else if (i == 28 || i == 70 || i == 115) {
            status = AttendanceStatus.onLeave;
            note = 'Approved Medical Leave';
          }
        } else {
          final absentMod = 12 + (sIdx % 7);
          final leaveMod = 23 + (sIdx % 5);

          if (i % absentMod == 3) {
            status = AttendanceStatus.absent;
            note = 'Unexcused Absence';
          } else if (i % leaveMod == 7) {
            status = AttendanceStatus.onLeave;
            note = 'Approved Leave';
          }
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
}
