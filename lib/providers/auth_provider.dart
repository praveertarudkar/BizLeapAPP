import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart'; // Add this for kIsWeb
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/biometric_service.dart';

final apiServiceProvider = Provider((ref) => ApiService());

class AuthState {
  final UserModel? user;
  final bool isLoading;
  final bool isLocked;
  final bool isDeveloper;
  final String? error;

  AuthState({this.user, this.isLoading = false, this.isLocked = false, this.isDeveloper = false, this.error});

  AuthState copyWith({UserModel? user, bool? isLoading, bool? isLocked, bool? isDeveloper, String? error}) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      isLocked: isLocked ?? this.isLocked,
      isDeveloper: isDeveloper ?? this.isDeveloper,
      error: error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final _biometricService = BiometricService();

  AuthNotifier() : super(AuthState()) {
    _init();
  }

  Future<void> _init() async {
    state = state.copyWith(isLoading: true);
    
    _supabase.auth.onAuthStateChange.listen((data) async {
      final session = data.session;
      if (session != null && session.user != null) {
        final u = session.user!;
        
        try {
          final profileData = await _supabase.from('profiles').select().eq('id', u.id).maybeSingle();
          final isGuestUser = u.isAnonymous;
          final userModel = UserModel(
            id: u.id,
            email: u.email ?? '',
            fullName: profileData?['full_name'] ?? u.userMetadata?['full_name'] ?? u.userMetadata?['name'],
            avatarUrl: u.userMetadata?['avatar_url'],
            loginProvider: isGuestUser ? 'guest' : 'google',
            role: profileData?['role'] ?? 'Employee',
            age: profileData?['age'],
            isGuest: isGuestUser,
            profileCompleted: isGuestUser ? true : (profileData != null),
            createdAt: DateTime.parse(u.createdAt),
          );
          if (mounted) {
            final shouldLock = await _biometricService.isBiometricEnabled();
            state = state.copyWith(user: userModel, isLoading: false, isLocked: shouldLock && !isGuestUser);
            if (shouldLock && !isGuestUser) {
              unlockApp();
            }
          }
        } catch (e) {
          debugPrint('Error fetching profile: $e');
          final isGuestUser = u.isAnonymous;
          final userModel = UserModel(
            id: u.id,
            email: u.email ?? '',
            fullName: u.userMetadata?['full_name'] ?? u.userMetadata?['name'],
            avatarUrl: u.userMetadata?['avatar_url'],
            loginProvider: isGuestUser ? 'guest' : 'google',
            role: 'Employee',
            isGuest: isGuestUser,
            profileCompleted: isGuestUser ? true : false,
            createdAt: DateTime.parse(u.createdAt),
          );
          if (mounted) {
            final shouldLock = await _biometricService.isBiometricEnabled();
            state = state.copyWith(user: userModel, isLoading: false, isLocked: shouldLock && !isGuestUser);
            if (shouldLock && !isGuestUser) {
              unlockApp();
            }
          }
        }
      } else {
        if (mounted) state = AuthState(isLoading: false);
      }
    });
  }

  Future<void> unlockApp() async {
    final success = await _biometricService.authenticate();
    if (success && mounted) {
      state = state.copyWith(isLocked: false);
    }
  }

  Future<bool> saveProfile({required String fullName, required int age}) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return false;
    
    state = state.copyWith(isLoading: true);
    try {
      await _supabase.from('profiles').upsert({
        'id': user.id,
        'email': user.email,
        'full_name': fullName,
        'age': age,
      });
      // Trigger a session refresh to run onAuthStateChange and fetch the profile
      final session = _supabase.auth.currentSession;
      if (session != null) {
        final profileData = await _supabase.from('profiles').select().eq('id', user.id).maybeSingle();
        final userModel = UserModel(
          id: user.id,
          email: user.email ?? '',
          fullName: profileData?['full_name'],
          avatarUrl: user.userMetadata?['avatar_url'],
          loginProvider: 'google',
          role: profileData?['role'] ?? 'Employee',
          age: profileData?['age'],
          profileCompleted: true,
          createdAt: DateTime.parse(user.createdAt),
        );
        state = state.copyWith(user: userModel, isLoading: false);
      }
      return true;
    } catch (e) {
      debugPrint('Error saving profile: $e');
      state = state.copyWith(isLoading: false, error: 'Failed to save profile');
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final success = await _supabase.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: kIsWeb ? null : 'io.supabase.bizleap://login-callback',
      );
      
      if (!success) {
        state = state.copyWith(isLoading: false, error: 'Google Login cancelled or failed');
        return false;
      }
      return true; // onAuthStateChange will handle the state update
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> developerLogin(String secretKey) async {
    state = state.copyWith(isLoading: true, error: null);
    await Future.delayed(const Duration(milliseconds: 800)); // Simulate network
    
    if (secretKey == 'bizleap_dev_2026') {
      final devUser = UserModel(
        id: 'dev_super_admin',
        email: 'dev@bizleap.app',
        fullName: 'Super Admin (Dev)',
        loginProvider: 'secret_key',
        role: 'Developer',
        profileCompleted: true,
        createdAt: DateTime.now(),
      );
      state = state.copyWith(user: devUser, isLoading: false, isDeveloper: true);
      return true;
    } else {
      state = state.copyWith(isLoading: false, error: 'Invalid Developer Key');
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _supabase.auth.signInWithPassword(email: email, password: password);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Invalid credentials');
      return false;
    }
  }

  Future<bool> register(String email, String password, String fullName) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _supabase.auth.signUp(email: email, password: password, data: {'full_name': fullName});
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Registration failed');
      return false;
    }
  }

  Future<bool> guestLogin() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _supabase.auth.signInAnonymously();
      return true;
    } catch (e) {
      debugPrint('Guest Login Error: $e');
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> requestOtp(String email) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _supabase.auth.signInWithOtp(email: email);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'OTP request failed');
      return false;
    }
  }

  Future<bool> verifyOtp(String email, String token) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _supabase.auth.verifyOTP(type: OtpType.email, email: email, token: token);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Invalid OTP');
      return false;
    }
  }

  Future<bool> requestPhoneOtp(String phone) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await http.post(
        Uri.parse('https://api.otp.dev/v1/verifications'),
        headers: {
          'X-OTP-Key': '17e2eccda1660d075b5b522881ba0e94',
          'accept': 'application/json',
          'content-type': 'application/json',
        },
        body: jsonEncode({
          "data": {
            "channel": "sms",
            "sender": "51eae26d-4cfa-4ee8-b1c7-539c8ab684b3",
            "phone": phone,
            "template": "3aa086b4-d3f4-4eaf-b0ab-dc629d4957c2",
            "code_length": 4
          }
        }),
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        state = state.copyWith(isLoading: false);
        return true;
      } else {
        debugPrint('GetOTP Error: ${response.statusCode} - ${response.body}');
        state = state.copyWith(isLoading: false, error: 'Phone OTP request failed');
        return false;
      }
    } catch (e) {
      debugPrint('GetOTP Exception: $e');
      state = state.copyWith(isLoading: false, error: 'Phone OTP request failed');
      return false;
    }
  }

  Future<bool> verifyPhoneOtp(String phone, String code) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await http.get(
        Uri.parse('https://api.otp.dev/v1/verifications?code=$code&phone=$phone'),
        headers: {
          'X-OTP-Key': '17e2eccda1660d075b5b522881ba0e94',
          'accept': 'application/json',
        },
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data != null && data['data'] != null && data['data'].isNotEmpty) {
           final mockEmail = '$phone@phone.bizleap.app';
           final mockPassword = 'GetOTP_$phone!2026';
           
           try {
             await _supabase.auth.signInWithPassword(email: mockEmail, password: mockPassword);
           } catch (e) {
             try {
               await _supabase.auth.signUp(email: mockEmail, password: mockPassword, data: {'phone': phone});
             } catch (e2) {
               state = state.copyWith(isLoading: false, error: 'Auth mapping failed');
               return false;
             }
           }
           
           return true;
        } else {
          state = state.copyWith(isLoading: false, error: 'Invalid OTP');
          return false;
        }
      } else {
        state = state.copyWith(isLoading: false, error: 'Invalid OTP');
        return false;
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Invalid OTP');
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      debugPrint('Logout error: $e');
    } finally {
      state = AuthState();
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
