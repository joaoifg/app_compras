import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:economizabr/core/errors/failures.dart';
import 'package:economizabr/data/datasources/remote/api_client.dart';
import 'package:economizabr/data/models/product_model.dart';
import 'package:economizabr/data/repositories/product_repository_impl.dart';

@GenerateMocks([ApiClient])
import 'product_repository_test.mocks.dart';

void main() {
  late ProductRepositoryImpl repository;
  late MockApiClient mockApiClient;

  setUp(() {
    mockApiClient = MockApiClient();
    repository = ProductRepositoryImpl(mockApiClient);
  });

  const tBarcode = '7891234567890';
  const tProductName = 'Arroz Integral';
  const tBrand = 'Tio Joao';
  const tCategory = 'Graos';

  final tProductModel = ProductModel(
    id: 'prod-1',
    name: tProductName,
    barcode: tBarcode,
    brand: tBrand,
    category: tCategory,
    createdAt: DateTime(2024, 1, 1),
  );

  final tProductModelList = [
    tProductModel,
    const ProductModel(
      id: 'prod-2',
      name: 'Feijao Preto',
      barcode: '7891234567891',
      brand: 'Camil',
      category: 'Graos',
    ),
  ];

  group('createProduct', () {
    test('should return Product when API call is successful', () async {
      // arrange
      when(mockApiClient.createProduct(any))
          .thenAnswer((_) async => tProductModel);

      // act
      final result = await repository.createProduct(
        name: tProductName,
        barcode: tBarcode,
        brand: tBrand,
        category: tCategory,
      );

      // assert
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected Right'),
        (product) {
          expect(product.name, tProductName);
          expect(product.barcode, tBarcode);
          expect(product.brand, tBrand);
          expect(product.category, tCategory);
        },
      );
      verify(mockApiClient.createProduct(any));
    });

    test('should return ServerFailure when API call throws', () async {
      // arrange
      when(mockApiClient.createProduct(any))
          .thenThrow(Exception('Server error'));

      // act
      final result = await repository.createProduct(
        name: tProductName,
        barcode: tBarcode,
      );

      // assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ServerFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });

  group('getProductByBarcode', () {
    test('should return Product when product is found', () async {
      // arrange
      when(mockApiClient.getProductByBarcode(tBarcode))
          .thenAnswer((_) async => tProductModel);

      // act
      final result = await repository.getProductByBarcode(tBarcode);

      // assert
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected Right'),
        (product) {
          expect(product.barcode, tBarcode);
          expect(product.name, tProductName);
        },
      );
      verify(mockApiClient.getProductByBarcode(tBarcode));
    });

    test('should return NotFoundFailure when product is not found', () async {
      // arrange
      when(mockApiClient.getProductByBarcode(tBarcode))
          .thenThrow(Exception('Not found'));

      // act
      final result = await repository.getProductByBarcode(tBarcode);

      // assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<NotFoundFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });

  group('searchProducts', () {
    test('should return list of Products when search is successful', () async {
      // arrange
      when(mockApiClient.searchProducts('arroz', 20))
          .thenAnswer((_) async => tProductModelList);

      // act
      final result = await repository.searchProducts('arroz');

      // assert
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected Right'),
        (products) {
          expect(products.length, 2);
          expect(products[0].name, tProductName);
          expect(products[1].name, 'Feijao Preto');
        },
      );
      verify(mockApiClient.searchProducts('arroz', 20));
    });

    test('should pass custom limit when provided', () async {
      // arrange
      when(mockApiClient.searchProducts('arroz', 5))
          .thenAnswer((_) async => [tProductModel]);

      // act
      final result = await repository.searchProducts('arroz', limit: 5);

      // assert
      expect(result.isRight(), true);
      verify(mockApiClient.searchProducts('arroz', 5));
    });

    test('should return ServerFailure when search throws', () async {
      // arrange
      when(mockApiClient.searchProducts(any, any))
          .thenThrow(Exception('Server error'));

      // act
      final result = await repository.searchProducts('arroz');

      // assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ServerFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });
}
