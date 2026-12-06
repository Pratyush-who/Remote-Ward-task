import 'package:flutter/material.dart' hide Feedback;

import '../../features/bug_description/presentation/pages/bug_description_page.dart';
import '../../features/export/presentation/pages/export_page.dart';
import '../../features/feedback_history/domain/entities/feedback.dart';
import '../../features/feedback_history/presentation/pages/feedback_detail_page.dart';
import '../../features/feedback_history/presentation/pages/history_page.dart';
import '../../features/media_collection/presentation/pages/media_collection_page.dart';
import '../../features/thank_you/presentation/pages/thank_you_page.dart';

abstract final class AppRoutes {
  static const bugDescription = '/bug-description';
  static const media = '/media';
  static const thankYou = '/thank-you';
  static const history = '/history';
  static const historyDetail = '/history/detail';
  static const export = '/export';
}

abstract final class AppRouter {
  static final navigatorKey = GlobalKey<NavigatorState>();

  static Route<dynamic>? onGenerateRoute(RouteSettings s) {
    final Widget? page = switch (s.name) {
      AppRoutes.bugDescription => const BugDescriptionPage(),
      AppRoutes.media => const MediaCollectionPage(),
      AppRoutes.thankYou => ThankYouPage(feedbackId: s.arguments as String),
      AppRoutes.history => const HistoryPage(),
      AppRoutes.historyDetail =>
        FeedbackDetailPage(feedback: s.arguments as Feedback),
      AppRoutes.export => const ExportPage(),
      _ => null,
    };
    if (page == null) return null;
    return MaterialPageRoute<void>(settings: s, builder: (_) => page);
  }
}
