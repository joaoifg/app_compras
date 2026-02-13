import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/remote/auth_remote_datasource.dart';
import '../datasources/remote/api_client.dart';
import '../datasources/local/user_local_datasource.dart';
import '../models/user_model.dart';
import '../../core/utils/logger.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _authRemoteDataSource;
  final ApiClient _apiClient;
  final UserLocalDataSource _localDataSource;

  AuthRepositoryImpl(
    this._authRemoteDataSource,
    this._apiClient,
    this._localDataSource,
  );

  @override
  FutureResult<User> signInWithEmail(String email, String password) async {
    try {
      // Sign in with Firebase
      await _authRemoteDataSource.signInWithEmail(email, password);

      // Get user from backend
      final userModel = await _apiClient.getCurrentUser();
      final user = userModel.toEntity();

      // Cache user locally
      await _localDataSource.cacheUser(userModel);

      appLogger.i('User signed in successfully: ${user.email}');
      return Right(user);
    } on firebase_auth.FirebaseAuthException catch (e) {
      appLogger.e('Firebase auth error: ${e.code} - ${e.message}');
      return Left(AuthFailure(_getAuthErrorMessage(e.code)));
    } catch (e) {
      appLogger.e('Sign in error: $e');
      return Left(ServerFailure('Falha ao fazer login: $e'));
    }
  }

  @override
  FutureResult<User> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String city,
    String? cpf,
  }) async {
    try {
      // Create Firebase account
      await _authRemoteDataSource.signUpWithEmail(email, password);

      // Register user in backend
      final userModel = await _apiClient.register({
        'email': email,
        'name': name,
        'city': city,
        if (cpf != null) 'cpf': cpf,
      });

      final user = userModel.toEntity();
      await _localDataSource.cacheUser(userModel);

      appLogger.i('User registered successfully: ${user.email}');
      return Right(user);
    } on firebase_auth.FirebaseAuthException catch (e) {
      appLogger.e('Firebase auth error: ${e.code} - ${e.message}');
      return Left(AuthFailure(_getAuthErrorMessage(e.code)));
    } catch (e) {
      appLogger.e('Sign up error: $e');
      return Left(ServerFailure('Falha ao criar conta: $e'));
    }
  }

  @override
  FutureResult<User> signInWithGoogle() async {
    try {
      final googleSignIn = GoogleSignIn();
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        return Left(AuthFailure('Login com Google cancelado'));
      }

      final googleAuth = await googleUser.authentication;
      final credential = firebase_auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await firebase_auth.FirebaseAuth.instance.signInWithCredential(credential);

      // Register or get user from backend
      final firebaseUser = firebase_auth.FirebaseAuth.instance.currentUser!;
      try {
        final userModel = await _apiClient.getCurrentUser();
        await _localDataSource.cacheUser(userModel);
        return Right(userModel.toEntity());
      } catch (_) {
        // User not registered yet, register
        final userModel = await _apiClient.register({
          'email': firebaseUser.email ?? '',
          'name': firebaseUser.displayName ?? 'Usuario',
          'city': '',
        });
        await _localDataSource.cacheUser(userModel);
        return Right(userModel.toEntity());
      }
    } on firebase_auth.FirebaseAuthException catch (e) {
      appLogger.e('Google sign-in Firebase error: ${e.code}');
      return Left(AuthFailure(_getAuthErrorMessage(e.code)));
    } catch (e) {
      appLogger.e('Google sign-in error: $e');
      return Left(ServerFailure('Falha ao fazer login com Google: $e'));
    }
  }

  @override
  FutureResult<User> signInWithApple() async {
    try {
      final appleProvider = firebase_auth.AppleAuthProvider();
      appleProvider.addScope('email');
      appleProvider.addScope('name');

      await firebase_auth.FirebaseAuth.instance.signInWithProvider(appleProvider);

      final firebaseUser = firebase_auth.FirebaseAuth.instance.currentUser!;
      try {
        final userModel = await _apiClient.getCurrentUser();
        await _localDataSource.cacheUser(userModel);
        return Right(userModel.toEntity());
      } catch (_) {
        final userModel = await _apiClient.register({
          'email': firebaseUser.email ?? '',
          'name': firebaseUser.displayName ?? 'Usuario',
          'city': '',
        });
        await _localDataSource.cacheUser(userModel);
        return Right(userModel.toEntity());
      }
    } on firebase_auth.FirebaseAuthException catch (e) {
      appLogger.e('Apple sign-in Firebase error: ${e.code}');
      return Left(AuthFailure(_getAuthErrorMessage(e.code)));
    } catch (e) {
      appLogger.e('Apple sign-in error: $e');
      return Left(ServerFailure('Falha ao fazer login com Apple: $e'));
    }
  }

  @override
  Future<String?> getAuthToken() async {
    return await _authRemoteDataSource.getIdToken();
  }

  @override
  FutureResult<void> signOut() async {
    try {
      await _authRemoteDataSource.signOut();
      await _localDataSource.clearCache();
      // Also sign out of Google
      try {
        await GoogleSignIn().signOut();
      } catch (_) {}
      appLogger.i('User signed out successfully');
      return const Right(null);
    } catch (e) {
      appLogger.e('Sign out error: $e');
      return Left(AuthFailure('Falha ao sair: $e'));
    }
  }

  @override
  FutureResult<User> getCurrentUser() async {
    try {
      // Try cache first
      final cachedUser = await _localDataSource.getCachedUser();
      if (cachedUser != null) {
        return Right(cachedUser.toEntity());
      }

      // Fetch from backend
      final userModel = await _apiClient.getCurrentUser();
      await _localDataSource.cacheUser(userModel);
      return Right(userModel.toEntity());
    } catch (e) {
      appLogger.e('Get current user error: $e');
      return Left(ServerFailure('Falha ao obter usuario: $e'));
    }
  }

  @override
  Stream<bool> get authStateChanges {
    return _authRemoteDataSource.authStateChanges.map((user) => user != null);
  }

  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Usuario nao encontrado';
      case 'wrong-password':
        return 'Senha incorreta';
      case 'email-already-in-use':
        return 'Email ja cadastrado';
      case 'weak-password':
        return 'Senha muito fraca';
      case 'invalid-email':
        return 'Email invalido';
      case 'user-disabled':
        return 'Usuario desativado';
      default:
        return 'Erro de autenticacao';
    }
  }
}
