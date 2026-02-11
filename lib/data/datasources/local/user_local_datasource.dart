import 'package:hive/hive.dart';
import '../../models/user_model.dart';
import '../../../core/utils/logger.dart';

abstract class UserLocalDataSource {
  Future<void> cacheUser(UserModel user);
  Future<UserModel?> getCachedUser();
  Future<void> clearCache();
}

class UserLocalDataSourceImpl implements UserLocalDataSource {
  static const String _userBoxName = 'user_box';
  static const String _userKey = 'current_user';

  @override
  Future<void> cacheUser(UserModel user) async {
    try {
      final box = await Hive.openBox<Map>(_userBoxName);
      await box.put(_userKey, user.toJson());
      appLogger.i('User cached successfully');
    } catch (e) {
      appLogger.e('Error caching user: $e');
      rethrow;
    }
  }

  @override
  Future<UserModel?> getCachedUser() async {
    try {
      final box = await Hive.openBox<Map>(_userBoxName);
      final data = box.get(_userKey);
      if (data == null) {
        appLogger.d('No cached user found');
        return null;
      }
      return UserModel.fromJson(Map<String, dynamic>.from(data));
    } catch (e) {
      appLogger.e('Error getting cached user: $e');
      return null;
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      final box = await Hive.openBox<Map>(_userBoxName);
      await box.clear();
      appLogger.i('User cache cleared');
    } catch (e) {
      appLogger.e('Error clearing user cache: $e');
      rethrow;
    }
  }
}
