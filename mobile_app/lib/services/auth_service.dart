import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  GoogleSignIn? _googleSignIn;
  
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;
  
  User? get firebaseUser => _auth.currentUser;

  AuthService() {
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(User? firebaseUser) async {
    try {
      if (firebaseUser != null) {
        print('🔐 Auth state changed: User logged in (${firebaseUser.uid})');
        await _loadUserData(firebaseUser.uid);
      } else {
        print('🔐 Auth state changed: User logged out');
        _currentUser = null;
        notifyListeners();
      }
    } catch (e, stackTrace) {
      print('❌ Error in _onAuthStateChanged: $e');
      print('📍 Stack trace: $stackTrace');
      _errorMessage = 'Error al procesar cambio de autenticación: ${e.toString()}';
      _currentUser = null;
      notifyListeners();
    }
  }

  Future<void> _loadUserData(String uid) async {
    try {
      print('🔍 Loading user data for $uid...');
      final doc = await FirebaseService.usersCollection.doc(uid).get();
      if (doc.exists) {
        print('✅ Document exists, parsing data...');
        print('📄 Document data: ${doc.data()}');
        _currentUser = UserModel.fromFirestore(doc);
        print('✅ User loaded: ${_currentUser?.name} (${_currentUser?.role})');
      } else {
        print('⚠️ User document does not exist for $uid');
        _currentUser = null;
      }
      notifyListeners();
    } catch (e, stackTrace) {
      print('❌ Error loading user data: $e');
      print('📚 Error type: ${e.runtimeType}');
      print('📍 Stack trace: $stackTrace');
      _errorMessage = 'Error al cargar datos del usuario: ${e.toString()}';
      _currentUser = null;
      notifyListeners();
      rethrow; // Re-lanzar para que el error se propague correctamente
    }
  }

  // Registro con email y contraseña
  Future<bool> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String role,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      // Crear usuario en Firebase Auth
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Crear documento de usuario en Firestore
      final user = UserModel(
        uid: userCredential.user!.uid,
        email: email,
        name: name,
        phone: phone,
        role: role,
        createdAt: DateTime.now(),
      );

      await FirebaseService.usersCollection
          .doc(userCredential.user!.uid)
          .set(user.toMap());

      // Actualizar el nombre de perfil en Auth
      await userCredential.user!.updateDisplayName(name);

      _currentUser = user;
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      _errorMessage = _getErrorMessage(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error al registrar usuario: $e';
      notifyListeners();
      return false;
    }
  }

  // Login con email y contraseña
  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      print('🔐 Attempting to sign in with email: $email');
      
      // Intentar login con manejo especial del error de PigeonUserDetails
      try {
        await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } catch (e) {
        // Si hay un error de tipo cast pero el usuario está autenticado, continuar
        if (e.toString().contains('PigeonUserDetails') && _auth.currentUser != null) {
          print('⚠️ PigeonUserDetails error detected, but user is authenticated. Continuing...');
          print('✅ Current user UID: ${_auth.currentUser!.uid}');
        } else {
          rethrow; // Re-lanzar si no es el error esperado o el usuario no está autenticado
        }
      }
      
      // Verificar que el usuario esté autenticado
      if (_auth.currentUser == null) {
        throw Exception('Usuario no autenticado después del login');
      }
      
      print('✅ Firebase auth successful: ${_auth.currentUser!.uid}');
      
      // Cargar datos del usuario directamente
      await _loadUserData(_auth.currentUser!.uid);
      
      // Esperar un momento para asegurar que todo se complete
      await Future.delayed(const Duration(milliseconds: 300));

      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      print('❌ Firebase auth error: ${e.code} - ${e.message}');
      _isLoading = false;
      _errorMessage = _getErrorMessage(e.code);
      notifyListeners();
      return false;
    } catch (e, stackTrace) {
      print('❌ Unexpected error during sign in: $e');
      print('📚 Error type: ${e.runtimeType}');
      print('📍 Stack trace: $stackTrace');
      _isLoading = false;
      _errorMessage = 'Error al iniciar sesión: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  // Login con Google
  Future<bool> signInWithGoogle({required String role}) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      print('🔐 Attempting to sign in with Google...');

      // Inicializar GoogleSignIn solo cuando se necesita
      _googleSignIn ??= GoogleSignIn();

      final GoogleSignInAccount? googleUser = await _googleSignIn!.signIn();
      if (googleUser == null) {
        print('⚠️ Google sign in cancelled by user');
        _isLoading = false;
        notifyListeners();
        return false;
      }

      print('✅ Google sign in successful, getting authentication...');
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      print('🔐 Signing in to Firebase with Google credential...');
      
      // Intentar login con manejo especial del error de PigeonUserDetails
      try {
        await _auth.signInWithCredential(credential);
      } catch (e) {
        // Si hay un error de tipo cast pero el usuario está autenticado, continuar
        if (e.toString().contains('PigeonUserDetails') && _auth.currentUser != null) {
          print('⚠️ PigeonUserDetails error detected, but user is authenticated. Continuing...');
          print('✅ Current user UID: ${_auth.currentUser!.uid}');
        } else {
          rethrow; // Re-lanzar si no es el error esperado o el usuario no está autenticado
        }
      }
      
      // Verificar que el usuario esté autenticado
      if (_auth.currentUser == null) {
        throw Exception('Usuario no autenticado después del login con Google');
      }
      
      print('✅ Firebase auth successful: ${_auth.currentUser!.uid}');
      
      // Verificar si el usuario ya existe en Firestore
      final doc = await FirebaseService.usersCollection
          .doc(_auth.currentUser!.uid)
          .get();

      if (!doc.exists) {
        print('📝 Creating new user in Firestore...');
        // Crear nuevo usuario
        final user = UserModel(
          uid: _auth.currentUser!.uid,
          email: _auth.currentUser!.email!,
          name: _auth.currentUser!.displayName ?? 'Usuario',
          phone: _auth.currentUser!.phoneNumber ?? '',
          role: role,
          photoUrl: _auth.currentUser!.photoURL,
          createdAt: DateTime.now(),
        );

        await FirebaseService.usersCollection
            .doc(_auth.currentUser!.uid)
            .set(user.toMap());

        _currentUser = user;
        print('✅ New user created: ${user.name} (${user.role})');
      } else {
        // Cargar datos del usuario existente
        print('📄 Loading existing user data...');
        await _loadUserData(_auth.currentUser!.uid);
      }

      // Esperar un momento para asegurar que todo se complete
      await Future.delayed(const Duration(milliseconds: 300));

      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      print('❌ Firebase auth error: ${e.code} - ${e.message}');
      _isLoading = false;
      _errorMessage = _getErrorMessage(e.code);
      notifyListeners();
      return false;
    } catch (e, stackTrace) {
      print('❌ Unexpected error during Google sign in: $e');
      print('📚 Error type: ${e.runtimeType}');
      print('📍 Stack trace: $stackTrace');
      _isLoading = false;
      _errorMessage = 'Error al iniciar sesión con Google: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  // Cerrar sesión
  Future<void> signOut() async {
    try {
      if (_googleSignIn != null) {
        await _googleSignIn!.signOut();
      }
      await _auth.signOut();
      _currentUser = null;
      notifyListeners();
    } catch (e) {
      print('Error signing out: $e');
    }
  }

  // Recuperar contraseña
  Future<bool> resetPassword(String email) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _auth.sendPasswordResetEmail(email: email);

      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      _errorMessage = _getErrorMessage(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error al enviar correo de recuperación: $e';
      notifyListeners();
      return false;
    }
  }

  // Actualizar perfil de usuario
  Future<bool> updateProfile({
    String? name,
    String? phone,
    String? photoUrl,
  }) async {
    if (_currentUser == null) return false;

    try {
      _isLoading = true;
      notifyListeners();

      final updatedUser = _currentUser!.copyWith(
        name: name,
        phone: phone,
        photoUrl: photoUrl,
      );

      await FirebaseService.usersCollection
          .doc(_currentUser!.uid)
          .update(updatedUser.toMap());

      if (name != null) {
        await _auth.currentUser!.updateDisplayName(name);
      }

      if (photoUrl != null) {
        await _auth.currentUser!.updatePhotoURL(photoUrl);
      }

      _currentUser = updatedUser;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error al actualizar perfil: $e';
      notifyListeners();
      return false;
    }
  }

  // Recargar datos del usuario
  Future<void> reloadUserData() async {
    if (_auth.currentUser != null) {
      await _loadUserData(_auth.currentUser!.uid);
    }
  }

  String _getErrorMessage(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Este correo ya está registrado';
      case 'invalid-email':
        return 'Correo electrónico inválido';
      case 'operation-not-allowed':
        return 'Operación no permitida';
      case 'weak-password':
        return 'La contraseña es muy débil';
      case 'user-disabled':
        return 'Este usuario ha sido deshabilitado';
      case 'user-not-found':
        return 'Usuario no encontrado';
      case 'wrong-password':
        return 'Contraseña incorrecta';
      case 'too-many-requests':
        return 'Demasiados intentos. Intenta más tarde';
      default:
        return 'Error desconocido: $code';
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

