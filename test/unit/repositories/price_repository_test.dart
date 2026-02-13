import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:economizabr/core/errors/failures.dart';
import 'package:economizabr/data/datasources/remote/api_client.dart';
import 'package:economizabr/data/models/price_model.dart';
import 'package:economizabr/data/repositories/price_repository_impl.dart';

@GenerateMocks([ApiClient])
import 'price_repository_test.mocks.dart';

void main() {
  late PriceRepositoryImpl repository;
  late MockApiClient mockApiClient;

  setUp(() {
    mockApiClient = MockApiClient();
    repository = PriceRepositoryImpl(mockApiClient);
  });

  const tProductId = 'prod-1';
  const tSupermarketId = 'super-1';
  const tCity = 'Sao Paulo';
  const tPrice = 9.99;

  final tPriceModel = PriceModel(
    id: 'price-1',
    productId: tProductId,
    supermarketId: tSupermarketId,
    userId: 'user-1',
    price: tPrice,
    date: DateTime(2024, 1, 15),
  );

  final tPriceModelList = [
    tPriceModel,
    PriceModel(
      id: 'price-2',
      productId: tProductId,
      supermarketId: 'super-2',
      userId: 'user-1',
      price: 10.49,
      date: DateTime(2024, 1, 10),
    ),
  ];

  group('createPrice', () {
    test('should return Price when API call is successful', () async {
      // arrange
      when(mockApiClient.createPrice(any))
          .thenAnswer((_) async => tPriceModel);

      // act
      final result = await repository.createPrice(
        productId: tProductId,
        supermarketId: tSupermarketId,
        price: tPrice,
      );

      // assert
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected Right'),
        (price) {
          expect(price.productId, tProductId);
          expect(price.supermarketId, tSupermarketId);
          expect(price.price, tPrice);
        },
      );
      verify(mockApiClient.createPrice({
        'product_id': tProductId,
        'supermarket_id': tSupermarketId,
        'price': tPrice,
      }));
    });

    test('should return ServerFailure when API call throws', () async {
      // arrange
      when(mockApiClient.createPrice(any))
          .thenThrow(Exception('Server error'));

      // act
      final result = await repository.createPrice(
        productId: tProductId,
        supermarketId: tSupermarketId,
        price: tPrice,
      );

      // assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ServerFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });

  group('getPriceHistory', () {
    test('should return list of Prices when successful', () async {
      // arrange
      when(mockApiClient.getPriceHistory(tProductId, tCity, 30))
          .thenAnswer((_) async => tPriceModelList);

      // act
      final result = await repository.getPriceHistory(
        productId: tProductId,
        city: tCity,
      );

      // assert
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected Right'),
        (prices) {
          expect(prices.length, 2);
          expect(prices[0].price, tPrice);
          expect(prices[1].price, 10.49);
        },
      );
      verify(mockApiClient.getPriceHistory(tProductId, tCity, 30));
    });

    test('should pass custom days parameter when provided', () async {
      // arrange
      when(mockApiClient.getPriceHistory(tProductId, tCity, 7))
          .thenAnswer((_) async => [tPriceModel]);

      // act
      final result = await repository.getPriceHistory(
        productId: tProductId,
        city: tCity,
        days: 7,
      );

      // assert
      expect(result.isRight(), true);
      verify(mockApiClient.getPriceHistory(tProductId, tCity, 7));
    });

    test('should return ServerFailure when API call throws', () async {
      // arrange
      when(mockApiClient.getPriceHistory(any, any, any))
          .thenThrow(Exception('Server error'));

      // act
      final result = await repository.getPriceHistory(
        productId: tProductId,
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

  group('comparePrices', () {
    final tComparisonData = [
      {
        'supermarket_name': 'Extra',
        'price': 9.99,
        'last_updated': '2024-01-15',
      },
      {
        'supermarket_name': 'Carrefour',
        'price': 10.49,
        'last_updated': '2024-01-14',
      },
    ];

    test('should return comparison data when successful', () async {
      // arrange
      when(mockApiClient.comparePrices(tProductId, tCity))
          .thenAnswer((_) async => tComparisonData);

      // act
      final result = await repository.comparePrices(
        productId: tProductId,
        city: tCity,
      );

      // assert
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected Right'),
        (comparison) {
          expect(comparison.length, 2);
          expect(comparison[0]['supermarket_name'], 'Extra');
          expect(comparison[1]['supermarket_name'], 'Carrefour');
        },
      );
      verify(mockApiClient.comparePrices(tProductId, tCity));
    });

    test('should return ServerFailure when API call throws', () async {
      // arrange
      when(mockApiClient.comparePrices(any, any))
          .thenThrow(Exception('Server error'));

      // act
      final result = await repository.comparePrices(
        productId: tProductId,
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
}
