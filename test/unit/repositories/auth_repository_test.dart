import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:economizabr/core/errors/failures.dart';
import 'package:economizabr/data/datasources/remote/auth_remote_datasource.dart';
import 'package:economizabr/data/datasources/remote/api_client.dart';
import 'package:economizabr/data/datasources/local/user_local_datasource.dart';
import 'package:economizabr/data/models/user_model.dart';
import 'package:economizabr/data/repositories/auth_repository_impl.dart';

@GenerateMocks([AuthRemoteDataSource, ApiClient, UserLocalDataSource])
import 'auth_repository_test.mocks.dart';

void main() {
  late AuthRepositoryImpl repository;
  late MockAuthRemoteDataSource mockAuthRemoteDataSource;
  late MockApiClient mockApiClient;
  late MockUserLocalDataSource mockUserLocalDataSource;

  setUp(() {
    mockAuthRemoteDataSource = MockAuthRemoteDataSource();
    mockApiClient = MockApiClient();
    mockUserLocalDataSource = MockUserLocalDataSource();
    repository = AuthRepositoryImpl(
      mockAuthRemoteDataSource,
      mockApiClient,
      mockUserLocalDataSource,
    );
  });

  const tEmail = 'test@example.com';
  const tPassword = 'password123';
  const tName = 'Test User';
  const tCity = 'Sao Paulo';

  final tUserModel = UserModel(
    id: '1',
    name: tName,
    email: tEmail,
    city: tCity,
    createdAt: DateTime(2024, 1, 1),
  );

  group('signInWithEmail', () {
    test('should return User when sign in is successful', () async {
      // arrange
      when(mockAuthRemoteDataSource.signInWithEmail(tEmail, tPassword))
          .thenAnswer((_) async => _FakeUserCredential());
      when(mockApiClient.getCurrentUser())
          .thenAnswer((_) async => tUserModel);
      when(mockUserLocalDataSource.cacheUser(tUserModel))
          .thenAnswer((_) async {});

      // act
      final result = await repository.signInWithEmail(tEmail, tPassword);

      // assert
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected Right'),
        (user) {
          expect(user.email, tEmail);
          expect(user.name, tName);
          expect(user.city, tCity);
        },
      );
      verify(mockAuthRemoteDataSource.signInWithEmail(tEmail, tPassword));
      verify(mockApiClient.getCurrentUser());
      verify(mockUserLocalDataSource.cacheUser(tUserModel));
    });

    test('should return ServerFailure when an exception occurs', () async {
      // arrange
      when(mockAuthRemoteDataSource.signInWithEmail(tEmail, tPassword))
          .thenThrow(Exception('Network error'));

      // act
      final result = await repository.signInWithEmail(tEmail, tPassword);

      // assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ServerFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });

  group('signUpWithEmail', () {
    test('should return User when sign up is successful', () async {
      // arrange
      when(mockAuthRemoteDataSource.signUpWithEmail(tEmail, tPassword))
          .thenAnswer((_) async => _FakeUserCredential());
      when(mockApiClient.register(any))
          .thenAnswer((_) async => tUserModel);
      when(mockUserLocalDataSource.cacheUser(tUserModel))
          .thenAnswer((_) async {});

      // act
      final result = await repository.signUpWithEmail(
        email: tEmail,
        password: tPassword,
        name: tName,
        city: tCity,
      );

      // assert
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected Right'),
        (user) {
          expect(user.email, tEmail);
          expect(user.name, tName);
        },
      );
      verify(mockAuthRemoteDataSource.signUpWithEmail(tEmail, tPassword));
      verify(mockApiClient.register(any));
      verify(mockUserLocalDataSource.cacheUser(tUserModel));
    });

    test('should return ServerFailure when sign up throws', () async {
      // arrange
      when(mockAuthRemoteDataSource.signUpWithEmail(tEmail, tPassword))
          .thenThrow(Exception('Registration failed'));

      // act
      final result = await repository.signUpWithEmail(
        email: tEmail,
        password: tPassword,
        name: tName,
        city: tCity,
      );

      // assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ServerFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });

  group('signOut', () {
    test('should return Right(null) when sign out is successful', () async {
      // arrange
      when(mockAuthRemoteDataSource.signOut())
          .thenAnswer((_) async {});
      when(mockUserLocalDataSource.clearCache())
          .thenAnswer((_) async {});

      // act
      final result = await repository.signOut();

      // assert
      expect(result.isRight(), true);
      verify(mockAuthRemoteDataSource.signOut());
      verify(mockUserLocalDataSource.clearCache());
    });

    test('should return AuthFailure when sign out throws', () async {
      // arrange
      when(mockAuthRemoteDataSource.signOut())
          .thenThrow(Exception('Sign out failed'));

      // act
      final result = await repository.signOut();

      // assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<AuthFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });

  group('getCurrentUser', () {
    test('should return cached user when available', () async {
      // arrange
      when(mockUserLocalDataSource.getCachedUser())
          .thenAnswer((_) async => tUserModel);

      // act
      final result = await repository.getCurrentUser();

      // assert
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected Right'),
        (user) {
          expect(user.email, tEmail);
          expect(user.name, tName);
        },
      );
      verify(mockUserLocalDataSource.getCachedUser());
      verifyNever(mockApiClient.getCurrentUser());
    });

    test('should fetch from API when no cached user', () async {
      // arrange
      when(mockUserLocalDataSource.getCachedUser())
          .thenAnswer((_) async => null);
      when(mockApiClient.getCurrentUser())
          .thenAnswer((_) async => tUserModel);
      when(mockUserLocalDataSource.cacheUser(tUserModel))
          .thenAnswer((_) async {});

      // act
      final result = await repository.getCurrentUser();

      // assert
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected Right'),
        (user) {
          expect(user.email, tEmail);
          expect(user.name, tName);
        },
      );
      verify(mockUserLocalDataSource.getCachedUser());
      verify(mockApiClient.getCurrentUser());
      verify(mockUserLocalDataSource.cacheUser(tUserModel));
    });

    test('should return ServerFailure when both cache and API fail', () async {
      // arrange
      when(mockUserLocalDataSource.getCachedUser())
          .thenAnswer((_) async => null);
      when(mockApiClient.getCurrentUser())
          .thenThrow(Exception('API error'));

      // act
      final result = await repository.getCurrentUser();

      // assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ServerFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });
}

/// Fake UserCredential for testing purposes since Firebase UserCredential
/// cannot be easily instantiated.
class _FakeUserCredential extends Fake
    implements firebase_auth.UserCredential {}
