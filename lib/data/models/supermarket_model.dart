import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/supermarket.dart';

part 'supermarket_model.freezed.dart';
part 'supermarket_model.g.dart';

@freezed
class SupermarketModel with _$SupermarketModel {
  const factory SupermarketModel({
    required String id,
    required String name,
    required String city,
    double? latitude,
    double? longitude,
  }) = _SupermarketModel;

  factory SupermarketModel.fromJson(Map<String, dynamic> json) =>
      _$SupermarketModelFromJson(json);

  factory SupermarketModel.fromEntity(Supermarket supermarket) =>
      SupermarketModel(
        id: supermarket.id,
        name: supermarket.name,
        city: supermarket.city,
        latitude: supermarket.latitude,
        longitude: supermarket.longitude,
      );
}

extension SupermarketModelX on SupermarketModel {
  Supermarket toEntity() => Supermarket(
        id: id,
        name: name,
        city: city,
        latitude: latitude,
        longitude: longitude,
      );
}
