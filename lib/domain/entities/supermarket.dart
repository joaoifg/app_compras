import 'package:freezed_annotation/freezed_annotation.dart';

part 'supermarket.freezed.dart';

@freezed
class Supermarket with _$Supermarket {
  const factory Supermarket({
    required String id,
    required String name,
    required String city,
    double? latitude,
    double? longitude,
  }) = _Supermarket;
}
