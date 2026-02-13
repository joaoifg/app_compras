import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/user_score.dart';

part 'user_score_model.freezed.dart';
part 'user_score_model.g.dart';

@freezed
class UserScoreModel with _$UserScoreModel {
  const factory UserScoreModel({
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'user_name') required String userName,
    @JsonKey(name: 'total_points') required int totalPoints,
    required int level,
    @JsonKey(name: 'prices_submitted') required int pricesSubmitted,
    @JsonKey(name: 'products_added') required int productsAdded,
    @JsonKey(name: 'lists_created') required int listsCreated,
    @Default([]) List<UserBadgeModel> badges,
  }) = _UserScoreModel;

  factory UserScoreModel.fromJson(Map<String, dynamic> json) =>
      _$UserScoreModelFromJson(json);
}

extension UserScoreModelX on UserScoreModel {
  UserScore toEntity() => UserScore(
        userId: userId,
        userName: userName,
        totalPoints: totalPoints,
        level: level,
        pricesSubmitted: pricesSubmitted,
        productsAdded: productsAdded,
        listsCreated: listsCreated,
        badges: badges.map((b) => b.toEntity()).toList(),
      );
}

@freezed
class UserBadgeModel with _$UserBadgeModel {
  const factory UserBadgeModel({
    required UserBadgeInfoModel badge,
    @JsonKey(name: 'earned_at') required DateTime earnedAt,
  }) = _UserBadgeModel;

  factory UserBadgeModel.fromJson(Map<String, dynamic> json) =>
      _$UserBadgeModelFromJson(json);
}

extension UserBadgeModelX on UserBadgeModel {
  UserBadge toEntity() => UserBadge(
        id: badge.id,
        name: badge.name,
        description: badge.description,
        icon: badge.icon,
        requiredPoints: badge.requiredPoints,
        earnedAt: earnedAt,
      );
}

@freezed
class UserBadgeInfoModel with _$UserBadgeInfoModel {
  const factory UserBadgeInfoModel({
    required String id,
    required String name,
    required String description,
    required String icon,
    @JsonKey(name: 'required_points') required int requiredPoints,
  }) = _UserBadgeInfoModel;

  factory UserBadgeInfoModel.fromJson(Map<String, dynamic> json) =>
      _$UserBadgeInfoModelFromJson(json);
}
