// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_score_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserScoreModelImpl _$$UserScoreModelImplFromJson(Map<String, dynamic> json) =>
    _$UserScoreModelImpl(
      userId: json['user_id'] as String,
      userName: json['user_name'] as String,
      totalPoints: (json['total_points'] as num).toInt(),
      level: (json['level'] as num).toInt(),
      pricesSubmitted: (json['prices_submitted'] as num).toInt(),
      productsAdded: (json['products_added'] as num).toInt(),
      listsCreated: (json['lists_created'] as num).toInt(),
      badges: (json['badges'] as List<dynamic>?)
              ?.map((e) => UserBadgeModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$UserScoreModelImplToJson(
        _$UserScoreModelImpl instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'user_name': instance.userName,
      'total_points': instance.totalPoints,
      'level': instance.level,
      'prices_submitted': instance.pricesSubmitted,
      'products_added': instance.productsAdded,
      'lists_created': instance.listsCreated,
      'badges': instance.badges,
    };

_$UserBadgeModelImpl _$$UserBadgeModelImplFromJson(Map<String, dynamic> json) =>
    _$UserBadgeModelImpl(
      badge: UserBadgeInfoModel.fromJson(json['badge'] as Map<String, dynamic>),
      earnedAt: DateTime.parse(json['earned_at'] as String),
    );

Map<String, dynamic> _$$UserBadgeModelImplToJson(
        _$UserBadgeModelImpl instance) =>
    <String, dynamic>{
      'badge': instance.badge,
      'earned_at': instance.earnedAt.toIso8601String(),
    };

_$UserBadgeInfoModelImpl _$$UserBadgeInfoModelImplFromJson(
        Map<String, dynamic> json) =>
    _$UserBadgeInfoModelImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      icon: json['icon'] as String,
      requiredPoints: (json['required_points'] as num).toInt(),
    );

Map<String, dynamic> _$$UserBadgeInfoModelImplToJson(
        _$UserBadgeInfoModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'icon': instance.icon,
      'required_points': instance.requiredPoints,
    };
