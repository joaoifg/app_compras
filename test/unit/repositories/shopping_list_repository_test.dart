import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:economizabr/core/errors/failures.dart';
import 'package:economizabr/data/datasources/remote/api_client.dart';
import 'package:economizabr/data/datasources/local/shopping_list_local_datasource.dart';
import 'package:economizabr/data/models/shopping_list_model.dart';
import 'package:economizabr/data/repositories/shopping_list_repository_impl.dart';

@GenerateMocks([ApiClient, ShoppingListLocalDataSource])
import 'shopping_list_repository_test.mocks.dart';

void main() {
  late ShoppingListRepositoryImpl repository;
  late MockApiClient mockApiClient;
  late MockShoppingListLocalDataSource mockLocalDataSource;

  setUp(() {
    mockApiClient = MockApiClient();
    mockLocalDataSource = MockShoppingListLocalDataSource();
    repository = ShoppingListRepositoryImpl(mockApiClient, mockLocalDataSource);
  });

  final tNow = DateTime(2024, 1, 15);

  final tShoppingListModel = ShoppingListModel(
    id: 'list-1',
    userId: 'user-1',
    name: 'Compras da Semana',
    items: const [
      ShoppingListItemModel(
        id: 'item-1',
        productId: 'prod-1',
        productName: 'Arroz',
        quantity: 2,
        isChecked: false,
        price: 5.99,
      ),
    ],
    createdAt: tNow,
    updatedAt: tNow,
  );

  final tShoppingListModelList = [
    tShoppingListModel,
    ShoppingListModel(
      id: 'list-2',
      userId: 'user-1',
      name: 'Churrasco',
      items: const [],
      createdAt: tNow,
      updatedAt: tNow,
    ),
  ];

  group('getShoppingLists', () {
    test('should return lists from API and cache them', () async {
      // arrange
      when(mockApiClient.getShoppingLists())
          .thenAnswer((_) async => tShoppingListModelList);
      when(mockLocalDataSource.cacheShoppingLists(tShoppingListModelList))
          .thenAnswer((_) async {});

      // act
      final result = await repository.getShoppingLists();

      // assert
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected Right'),
        (lists) {
          expect(lists.length, 2);
          expect(lists[0].name, 'Compras da Semana');
          expect(lists[1].name, 'Churrasco');
        },
      );
      verify(mockApiClient.getShoppingLists());
      verify(mockLocalDataSource.cacheShoppingLists(tShoppingListModelList));
    });

    test('should return cached lists when API fails', () async {
      // arrange
      when(mockApiClient.getShoppingLists())
          .thenThrow(Exception('Network error'));
      when(mockLocalDataSource.getCachedShoppingLists())
          .thenAnswer((_) async => tShoppingListModelList);

      // act
      final result = await repository.getShoppingLists();

      // assert
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected Right'),
        (lists) {
          expect(lists.length, 2);
        },
      );
      verify(mockLocalDataSource.getCachedShoppingLists());
    });

    test('should return ServerFailure when both API and cache fail', () async {
      // arrange
      when(mockApiClient.getShoppingLists())
          .thenThrow(Exception('Network error'));
      when(mockLocalDataSource.getCachedShoppingLists())
          .thenAnswer((_) async => []);

      // act
      final result = await repository.getShoppingLists();

      // assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ServerFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });

  group('createShoppingList', () {
    test('should return ShoppingList when creation is successful', () async {
      // arrange
      when(mockApiClient.createShoppingList({'name': 'Nova Lista'}))
          .thenAnswer((_) async => tShoppingListModel);
      when(mockLocalDataSource.cacheShoppingList(tShoppingListModel))
          .thenAnswer((_) async {});

      // act
      final result = await repository.createShoppingList('Nova Lista');

      // assert
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected Right'),
        (list) {
          expect(list.name, 'Compras da Semana');
          expect(list.items.length, 1);
        },
      );
      verify(mockApiClient.createShoppingList({'name': 'Nova Lista'}));
      verify(mockLocalDataSource.cacheShoppingList(tShoppingListModel));
    });

    test('should return ServerFailure when creation throws', () async {
      // arrange
      when(mockApiClient.createShoppingList(any))
          .thenThrow(Exception('Server error'));

      // act
      final result = await repository.createShoppingList('Nova Lista');

      // assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ServerFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });

  group('deleteShoppingList', () {
    test('should return Right(null) when deletion is successful', () async {
      // arrange
      when(mockApiClient.deleteShoppingList('list-1'))
          .thenAnswer((_) async {});
      when(mockLocalDataSource.deleteShoppingList('list-1'))
          .thenAnswer((_) async {});

      // act
      final result = await repository.deleteShoppingList('list-1');

      // assert
      expect(result.isRight(), true);
      verify(mockApiClient.deleteShoppingList('list-1'));
      verify(mockLocalDataSource.deleteShoppingList('list-1'));
    });

    test('should return ServerFailure when deletion throws', () async {
      // arrange
      when(mockApiClient.deleteShoppingList('list-1'))
          .thenThrow(Exception('Server error'));

      // act
      final result = await repository.deleteShoppingList('list-1');

      // assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ServerFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });
}
