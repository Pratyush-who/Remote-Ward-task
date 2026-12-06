import 'package:flutter/animation.dart';

abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const xxxl = 48.0;
}

abstract final class AppRadius {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
}

abstract final class AppMotion {
  static const fast = Duration(milliseconds: 160);
  static const medium = Duration(milliseconds: 280);
  static const slow = Duration(milliseconds: 520);
  static const curve = Curves.easeOutCubic;
}

abstract final class AppConstants {
  static const appName = 'FeedbackHub';

  /// Max content width so forms stay readable on tablets/desktop.
  static const maxContentWidth = 480.0;

  static const maxBugDescriptionLength = 2000;
}

abstract final class HiveBoxes {
  static const session = 'session_box';
  static const userDetails = 'user_details_box';
  static const feedback = 'feedback_box';
}

abstract final class HiveTypeIds {
  static const userDetails = 1;
  static const feedback = 2;
}
