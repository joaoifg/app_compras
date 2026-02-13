import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_score.freezed.dart';

@freezed
class UserScore with _$UserScore {
  const factory UserScore({
    required String userId,
    required String userName,
    required int totalPoints,
    required int level,
    required int pricesSubmitted,
    required int productsAdded,
    required int listsCreated,
    required List<UserBadge> badges,
  }) = _UserScore;
}

@freezed
class UserBadge with _$UserBadge {
  const factory UserBadge({
    required String id,
    required String name,
    required String description,
    required String icon,
    required int requiredPoints,
    required DateTime earnedAt,
  }) = _UserBadge;
}
