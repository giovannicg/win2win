import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String name;
  final String phone;
  final String role; // 'client', 'store', 'admin'
  final String? photoUrl;
  final DateTime createdAt;
  final bool active;

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.phone,
    required this.role,
    this.photoUrl,
    required this.createdAt,
    this.active = true,
  });

  // Crear desde Firestore
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    // Manejar createdAt de forma segura
    DateTime createdAtDate;
    try {
      if (data['createdAt'] is Timestamp) {
        createdAtDate = (data['createdAt'] as Timestamp).toDate();
      } else if (data['createdAt'] is String) {
        createdAtDate = DateTime.parse(data['createdAt']);
      } else {
        createdAtDate = DateTime.now();
      }
    } catch (e) {
      print('Error parsing createdAt: $e');
      createdAtDate = DateTime.now();
    }
    
    return UserModel(
      uid: doc.id,
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      role: data['role'] ?? 'client',
      photoUrl: data['photoUrl'],
      createdAt: createdAtDate,
      active: data['active'] ?? true,
    );
  }

  // Convertir a Map para Firestore
  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'name': name,
      'phone': phone,
      'role': role,
      'photoUrl': photoUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'active': active,
    };
  }

  // Copiar con modificaciones
  UserModel copyWith({
    String? email,
    String? name,
    String? phone,
    String? role,
    String? photoUrl,
    bool? active,
  }) {
    return UserModel(
      uid: uid,
      email: email ?? this.email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt,
      active: active ?? this.active,
    );
  }

  bool get isClient => role == 'client';
  bool get isStore => role == 'store';
  bool get isAdmin => role == 'admin';
}

