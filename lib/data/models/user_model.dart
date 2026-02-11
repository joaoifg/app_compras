import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/user.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
class UserModel with _$UserModel {
  const factory UserModel({
    required String id,
    required String name,
    required String email,
    String? cpf,
    required String city,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  factory UserModel.fromEntity(User user) => UserModel(
        id: user.id,
        name: user.name,
        email: user.email,
        cpf: user.cpf,
        city: user.city,
        createdAt: user.createdAt,
      );
}

extension UserModelX on UserModel {
  User toEntity() => User(
        id: id,
        name: name,
        email: email,
        cpf: cpf,
        city: city,
        createdAt: createdAt,
      );
}
