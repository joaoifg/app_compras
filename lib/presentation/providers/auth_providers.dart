import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase;
import '../../domain/entities/user.dart';
import '../../domain/usecases/auth/sign_in_with_email.dart';
import '../../domain/usecases/auth/sign_up_with_email.dart';
import '../../domain/usecases/auth/sign_out.dart';
import 'repository_providers.dart';

// Firebase Auth Stream
final firebaseAuthProvider = StreamProvider<firebase.User?>((ref) {
  return firebase.FirebaseAuth.instance.authStateChanges();
});

// Use Cases
final signInWithEmailProvider = Provider<SignInWithEmail>((ref) {
  return SignInWithEmail(ref.read(authRepositoryProvider));
});

final signUpWithEmailProvider = Provider<SignUpWithEmail>((ref) {
  return SignUpWithEmail(ref.read(authRepositoryProvider));
});

final signOutProvider = Provider<SignOut>((ref) {
  return SignOut(ref.read(authRepositoryProvider));
});

// User Provider - gets current user from backend
final userProvider = FutureProvider<User?>((ref) async {
  final firebaseUser = await ref.watch(firebaseAuthProvider.future);
  if (firebaseUser == null) return null;

  final result = await ref.read(authRepositoryProvider).getCurrentUser();

  return result.fold(
    (failure) => throw Exception(failure.message),
    (user) => user,
  );
});

// Auth State
class AuthState {
  final bool isLoading;
  final String? error;

  AuthState({this.isLoading = false, this.error});

  AuthState copyWith({bool? isLoading, String? error}) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Auth State Notifier
class AuthNotifier extends StateNotifier<AuthState> {
  final SignInWithEmail _signInWithEmail;
  final SignUpWithEmail _signUpWithEmail;
  final SignOut _signOut;
  final Ref _ref;

  AuthNotifier(
    this._signInWithEmail,
    this._signUpWithEmail,
    this._signOut,
    this._ref,
  ) : super(AuthState());

  Future<bool> signIn(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _signInWithEmail(email, password);

    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return false;
      },
      (_) {
        state = state.copyWith(isLoading: false);
        return true;
      },
    );
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
    required String city,
    String? cpf,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _signUpWithEmail(
      email: email,
      password: password,
      name: name,
      city: city,
      cpf: cpf,
    );

    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return false;
      },
      (_) {
        state = state.copyWith(isLoading: false);
        return true;
      },
    );
  }

  Future<bool> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _ref.read(authRepositoryProvider).signInWithGoogle();

    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return false;
      },
      (_) {
        state = state.copyWith(isLoading: false);
        return true;
      },
    );
  }

  Future<bool> signInWithApple() async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _ref.read(authRepositoryProvider).signInWithApple();

    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return false;
      },
      (_) {
        state = state.copyWith(isLoading: false);
        return true;
      },
    );
  }

  Future<void> signOut() async {
    await _signOut();
  }
}

// Auth Notifier Provider
final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    ref.read(signInWithEmailProvider),
    ref.read(signUpWithEmailProvider),
    ref.read(signOutProvider),
    ref,
  );
});
