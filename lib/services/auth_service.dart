import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // Set this to true to use mock authentication for testing
  static const bool _useMockAuth = false;

  // Get current user
  User? get currentUser {
    try {
      return _auth.currentUser;
    } catch (e) {
      print('Error getting current user: $e');
      return null;
    }
  }

  // Auth state changes stream
  Stream<User?> get authStateChanges {
    try {
      return _auth.authStateChanges();
    } catch (e) {
      print('Error getting auth state changes: $e');
      return Stream.value(null);
    }
  }

  // Sign in with email and password
  Future<UserCredential> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    if (_useMockAuth) {
      return _mockSignIn(email, password);
    }
    
    try {
      print('=== FIREBASE AUTH DEBUG ===');
      print('Attempting to sign in with email: $email');
      print('Firebase Auth instance: $_auth');
      print('Firebase Auth current user: ${_auth.currentUser}');
      
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      print('Sign in successful for user: ${result.user?.uid}');
      print('User email: ${result.user?.email}');
      print('User display name: ${result.user?.displayName}');
      print('=== END FIREBASE AUTH DEBUG ===');
      
      return result;
    } catch (e) {
      print('=== FIREBASE AUTH ERROR ===');
      print('Sign in error: $e');
      print('Error type: ${e.runtimeType}');
      print('Error details: ${e.toString()}');
      print('=== END FIREBASE AUTH ERROR ===');
      
      // Check if this is the known type casting error
      if (e.toString().contains('List<Object?> is not a subtype of type') ||
          e.toString().contains('PigeonUserDetails')) {
        print('Detected known Firebase Auth type casting error');
        print('Checking if user was actually authenticated...');
        
        // Check if the user was actually authenticated despite the error
        final currentUser = _auth.currentUser;
        if (currentUser != null) {
          print('User was successfully authenticated: ${currentUser.uid}');
          print('Treating this as a successful authentication');
          
          // Throw a custom exception that indicates success
          throw 'FIREBASE_SUCCESS:${currentUser.uid}:${currentUser.email}';
        }
      }
      
      throw _handleAuthError(e);
    }
  }

  // Register with email and password
  Future<UserCredential> registerWithEmailAndPassword(
    String email,
    String password,
  ) async {
    if (_useMockAuth) {
      return _mockRegister(email, password);
    }
    
    try {
      print('=== FIREBASE AUTH DEBUG ===');
      print('Attempting to register with email: $email');
      print('Firebase Auth instance: $_auth');
      
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      print('Registration successful for user: ${result.user?.uid}');
      print('User email: ${result.user?.email}');
      print('=== END FIREBASE AUTH DEBUG ===');
      
      return result;
    } catch (e) {
      print('=== FIREBASE AUTH ERROR ===');
      print('Registration error: $e');
      print('Error type: ${e.runtimeType}');
      print('Error details: ${e.toString()}');
      print('=== END FIREBASE AUTH ERROR ===');
      
      // Check if this is the known type casting error
      if (e.toString().contains('List<Object?> is not a subtype of type') ||
          e.toString().contains('PigeonUserDetails')) {
        print('Detected known Firebase Auth type casting error');
        print('Checking if user was actually created...');
        
        // Check if the user was actually created despite the error
        final currentUser = _auth.currentUser;
        if (currentUser != null) {
          print('User was successfully created: ${currentUser.uid}');
          print('Treating this as a successful registration');
          
          // Throw a custom exception that indicates success
          throw 'FIREBASE_SUCCESS:${currentUser.uid}:${currentUser.email}';
        }
      }
      
      throw _handleAuthError(e);
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Send email verification
  Future<void> sendEmailVerification() async {
    if (currentUser != null && !currentUser!.emailVerified) {
      await currentUser!.sendEmailVerification();
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Handle Firebase Auth errors
  String _handleAuthError(dynamic error) {
    print('Firebase Auth Error: $error');
    print('Error type: ${error.runtimeType}');
    
    // Handle the specific type casting error
    if (error.toString().contains('List<Object?> is not a subtype of type') ||
        error.toString().contains('PigeonUserDetails')) {
      return 'Authentication service error. Please try again or contact support.';
    }
    
    if (error is FirebaseAuthException) {
      print('Firebase Auth Exception Code: ${error.code}');
      print('Firebase Auth Exception Message: ${error.message}');
      
      switch (error.code) {
        case 'user-not-found':
          return 'No user found with this email address.';
        case 'wrong-password':
          return 'Incorrect password.';
        case 'email-already-in-use':
          return 'An account already exists with this email address.';
        case 'weak-password':
          return 'Password is too weak. Please use at least 6 characters.';
        case 'invalid-email':
          return 'Invalid email address.';
        case 'user-disabled':
          return 'This account has been disabled.';
        case 'too-many-requests':
          return 'Too many failed attempts. Please try again later.';
        case 'operation-not-allowed':
          return 'Email/password authentication is not enabled. Please contact support.';
        case 'network-request-failed':
          return 'Network error. Please check your internet connection.';
        case 'invalid-credential':
          return 'Invalid credentials. Please check your email and password.';
        default:
          return 'Authentication failed: ${error.message ?? 'Unknown error'}.';
      }
    }
    return 'An unexpected error occurred: $error';
  }

  // Mock authentication methods
  Future<UserCredential> _mockSignIn(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
    
    if (email.isEmpty || password.isEmpty) {
      throw 'Email and password are required.';
    }
    
    if (password.length < 6) {
      throw 'Password must be at least 6 characters.';
    }
    
    print('Mock sign in successful for: $email');
    
    // For mock authentication, we'll simulate success but throw an exception
    // that the auth bloc can handle as a successful authentication
    throw 'MOCK_SUCCESS:$email';
  }

  Future<UserCredential> _mockRegister(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
    
    if (email.isEmpty || password.isEmpty) {
      throw 'Email and password are required.';
    }
    
    if (password.length < 6) {
      throw 'Password must be at least 6 characters.';
    }
    
    print('Mock registration successful for: $email');
    
    // For mock authentication, we'll simulate success but throw an exception
    // that the auth bloc can handle as a successful authentication
    throw 'MOCK_SUCCESS:$email';
  }
} 