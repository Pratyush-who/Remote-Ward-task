import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../../features/feedback_history/data/adapters/feedback_adapter.dart';
import '../../features/feedback_history/data/adapters/user_details_adapter.dart';
import '../../features/feedback_history/domain/entities/feedback.dart';
import '../../features/feedback_history/domain/entities/user_details.dart';
import 'database_exception.dart';

/// Owns Hive initialisation and box lifecycle. Repositories receive boxes from
/// here; nothing else in the app touches Hive directly.
class DatabaseService {
  Box<dynamic>? _session;
  Box<UserDetails>? _userDetails;
  Box<Feedback>? _feedback;

  bool get isInitialized => _feedback != null;

  /// [path] lets tests point Hive at a temp directory (skips path_provider).
  Future<void> init({String? path}) async {
    if (isInitialized) return;
    try {
      if (path != null) {
        Hive.init(path);
      } else {
        await Hive.initFlutter();
      }
      if (!Hive.isAdapterRegistered(HiveTypeIds.userDetails)) {
        Hive.registerAdapter(UserDetailsAdapter());
      }
      if (!Hive.isAdapterRegistered(HiveTypeIds.feedback)) {
        Hive.registerAdapter(FeedbackAdapter());
      }
      _session = await Hive.openBox<dynamic>(HiveBoxes.session);
      _userDetails = await Hive.openBox<UserDetails>(HiveBoxes.userDetails);
      _feedback = await Hive.openBox<Feedback>(HiveBoxes.feedback);
    } catch (e) {
      throw DatabaseException('Could not open the local database.', e);
    }
  }

  Box<dynamic> get sessionBox => _require(_session);
  Box<UserDetails> get userDetailsBox => _require(_userDetails);
  Box<Feedback> get feedbackBox => _require(_feedback);

  T _require<T>(T? box) {
    if (box == null) {
      throw DatabaseException('Database used before initialisation.');
    }
    return box;
  }

  Future<void> close() async {
    await Hive.close();
    _session = _userDetails = null;
    _feedback = null;
  }
}
