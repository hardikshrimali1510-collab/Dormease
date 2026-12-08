enum UserRole { student, admin }

class UserModel {
  final String id;
  final String name;
  final String email;
  final String password;
  final UserRole role;
  final String? rollNumber;
  final String? phone;
  final String? roomNumber;
  final String? block;
  final String? address;
  final String? emergencyContact;
  final String? guardianName;
  final String? guardianPhone;
  final double attendancePercentage;
  final double messDues;
  final String status; // 'Active', 'Inactive', 'Pending'

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.rollNumber,
    this.phone,
    this.roomNumber,
    this.block,
    this.address,
    this.emergencyContact,
    this.guardianName,
    this.guardianPhone,
    this.attendancePercentage = 92.0,
    this.messDues = 0.0,
    this.status = 'Active',
  });

  UserModel copyWith({
    String? name,
    String? email,
    String? password,
    String? rollNumber,
    String? phone,
    String? roomNumber,
    String? block,
    String? address,
    String? emergencyContact,
    String? guardianName,
    String? guardianPhone,
    double? attendancePercentage,
    double? messDues,
    String? status,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role,
      rollNumber: rollNumber ?? this.rollNumber,
      phone: phone ?? this.phone,
      roomNumber: roomNumber ?? this.roomNumber,
      block: block ?? this.block,
      address: address ?? this.address,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      guardianName: guardianName ?? this.guardianName,
      guardianPhone: guardianPhone ?? this.guardianPhone,
      attendancePercentage: attendancePercentage ?? this.attendancePercentage,
      messDues: messDues ?? this.messDues,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'role': role == UserRole.admin ? 'admin' : 'student',
      'rollNumber': rollNumber,
      'phone': phone,
      'roomNumber': roomNumber,
      'block': block,
      'address': address,
      'emergencyContact': emergencyContact,
      'guardianName': guardianName,
      'guardianPhone': guardianPhone,
      'attendancePercentage': attendancePercentage,
      'messDues': messDues,
      'status': status,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      password: json['password'] as String,
      role: json['role'] == 'admin' ? UserRole.admin : UserRole.student,
      rollNumber: json['rollNumber'] as String?,
      phone: json['phone'] as String?,
      roomNumber: json['roomNumber'] as String?,
      block: json['block'] as String?,
      address: json['address'] as String?,
      emergencyContact: json['emergencyContact'] as String?,
      guardianName: json['guardianName'] as String?,
      guardianPhone: json['guardianPhone'] as String?,
      attendancePercentage: (json['attendancePercentage'] as num?)?.toDouble() ?? 92.0,
      messDues: (json['messDues'] as num?)?.toDouble() ?? 0.0,
      status: (json['status'] as String?) ?? 'Active',
    );
  }
}
