import 'package:flutter/material.dart';
import 'package:imrabo/core/constants/route_names.dart';
import 'package:imrabo/core/enums/user_enums.dart';
import 'package:imrabo/core/layouts/app_layout.dart';
import 'package:imrabo/core/screens/help_screen.dart';
import 'package:imrabo/core/screens/not_found_screen.dart';
import 'package:imrabo/core/screens/privacy_and_policy_screen.dart';
import 'package:imrabo/core/screens/terms_and_conditions_screen.dart';
import 'package:imrabo/core/utils/app_localizations_service.dart';
import 'package:imrabo/features/auth/presentation/screens/log_in_screen.dart';
import 'package:imrabo/features/auth/presentation/screens/user_not_found_screen.dart';
import 'package:imrabo/features/auth/presentation/screens/verification_screen.dart';
import 'package:imrabo/features/community/domain/entities/community_entity.dart';
import 'package:imrabo/features/community/presentation/screens/communities_screen.dart';
import 'package:imrabo/features/community/presentation/screens/community_detail_screen.dart';
import 'package:imrabo/features/community/presentation/screens/community_join_request_screen.dart';
import 'package:imrabo/features/expert_requests/presentation/screens/expert_requests_screen.dart';
import 'package:imrabo/features/feed/domain/entities/feed_post_entity.dart';
import 'package:imrabo/features/feed/presentation/screens/create_post_screen.dart';
import 'package:imrabo/features/feed/presentation/screens/my_posts_screen.dart';
import 'package:imrabo/features/feed/presentation/screens/post_detail_screen.dart';
import 'package:imrabo/features/feed/presentation/screens/saved_posts_screen.dart';
import 'package:imrabo/features/message/presentation/screens/announcement_messages_screen.dart';
import 'package:imrabo/features/message/presentation/screens/community_messages_screen.dart';
import 'package:imrabo/features/moderation/presentation/screens/bug_report_screen.dart';
import 'package:imrabo/features/moderation/presentation/screens/reports_screen.dart';
import 'package:imrabo/features/orders/presentation/screens/order_screen.dart';
import 'package:imrabo/features/resources/presentation/screens/resources_detail_screen.dart';
import 'package:imrabo/features/user/domain/entities/user_entity.dart';
import 'package:imrabo/features/user/presentation/screens/account_suspended_screen.dart';
import 'package:imrabo/features/user/presentation/screens/add_child_screen.dart';
import 'package:imrabo/features/user/presentation/screens/app_version_check_screen.dart';
import 'package:imrabo/features/user/presentation/screens/children_screen.dart';
import 'package:imrabo/features/user/presentation/screens/create_user_screen.dart';
import 'package:imrabo/features/user/presentation/screens/expert_detail_screen.dart';
import 'package:imrabo/features/user/presentation/screens/feedback_screen.dart';
import 'package:imrabo/features/user/presentation/screens/preferences_screen.dart';
import 'package:imrabo/features/user/presentation/screens/relationship_selection_screen.dart';
import 'package:imrabo/features/user/presentation/screens/session_check_screen.dart';
import 'package:imrabo/features/user/presentation/screens/splash_screen.dart';
import 'package:imrabo/features/user/presentation/screens/update_user_screen.dart';
import 'package:imrabo/features/user/presentation/screens/user_detail_screen.dart';
import 'package:imrabo/features/webinars/presentation/screens/webinar_registrations_screen.dart';
import 'package:imrabo/features/webinars/presentation/screens/webiner_detail_screen.dart';

class AppRoutes {
  static Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      // ---------------- Splash / Auth ----------------
      case AppRouteNames.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());

      case AppRouteNames.logIn:
        return MaterialPageRoute(builder: (_) => const LogInScreen());

      case AppRouteNames.verification:
        return MaterialPageRoute(builder: (_) => const VerificationScreen());

      case AppRouteNames.userNotFound:
        return MaterialPageRoute(builder: (_) => const UserNotFoundScreen());

      case AppRouteNames.help:
        return MaterialPageRoute(builder: (_) => const HelpScreen());

      case AppRouteNames.messages:
        final community = settings.arguments as CommunityEntity;
        return MaterialPageRoute(
          builder: (_) => CommunityMessagesScreen(community: community),
        );

      case AppRouteNames.announcementMessages:
        final community = settings.arguments as CommunityEntity;
        return MaterialPageRoute(
          builder: (_) => AnnouncementMessagesScreen(community: community),
        );

      case AppRouteNames.home:
        return MaterialPageRoute(builder: (_) => const AppNavigationScreen());
      case AppRouteNames.termsAndConditions:
        return MaterialPageRoute(
          builder: (_) => const TermsAndConditionsScreen(),
        );
      case AppRouteNames.privacyPolicy:
        return MaterialPageRoute(
          builder: (_) => const PrivacyAndPolicyScreen(),
        );
      case AppRouteNames.createUser:
        final relationship =
            settings.arguments as Relationships? ?? Relationships.MOM;

        return MaterialPageRoute(
          builder: (_) => CreateUserScreen(relationship: relationship),
        );
      case AppRouteNames.userDetails:
        return MaterialPageRoute(builder: (_) => const UserDetailScreen());
      case AppRouteNames.updateUserDetails:
        return MaterialPageRoute(builder: (_) => const UpdateUserScreen());
      case AppRouteNames.childrens:
        return MaterialPageRoute(builder: (_) => const ChildrenScreen());
      case AppRouteNames.preferences:
        return MaterialPageRoute(builder: (_) => const PreferencesScreen());
      case AppRouteNames.accountSuspended:
        return MaterialPageRoute(
          builder: (_) => const AccountSuspendedScreen(),
        );
      case AppRouteNames.feedback:
        return MaterialPageRoute(builder: (_) => const FeedbackScreen());
      case AppRouteNames.createPost:
        return MaterialPageRoute(builder: (_) => const CreatePostScreen());
      case AppRouteNames.relationshipSelection:
        return MaterialPageRoute(
          builder: (_) => const RelationshipSelectionScreen(),
        );
      case AppRouteNames.addChild:
        return MaterialPageRoute(builder: (_) => const AddChildScreen());
      case AppRouteNames.resourceDetail:
        final args = settings.arguments as Map<String, dynamic>?;

        return MaterialPageRoute(
          builder: (_) => ResourcesDetailScreen(
            resourceId: args?['resourceId'] as String? ?? '',
          ),
        );

      case AppRouteNames.communities:
        final arguments = settings.arguments as Map<String, dynamic>?;

        final searchMode = arguments?['searchMode'] as bool? ?? false;

        return MaterialPageRoute(
          builder: (_) => CommunitiesScreen(searchMode: searchMode),
        );
      case AppRouteNames.communityJoinRequest:
        final community = settings.arguments as CommunityEntity;

        return MaterialPageRoute(
          builder: (_) => CommunityJoinRequestScreen(community: community),
        );
      case AppRouteNames.expertDetails:
        final expert = settings.arguments as UserEntity;

        return MaterialPageRoute(
          builder: (_) => ExpertDetailScreen(expert: expert),
        );
      case AppRouteNames.communityDetail:
        final communityId = settings.arguments as String;

        return MaterialPageRoute(
          builder: (_) => CommunityDetailScreen(communityId: communityId),
        );

      case AppRouteNames.postDetail:
        final post = settings.arguments as FeedPostEntity;

        return MaterialPageRoute(builder: (_) => PostDetailScreen(post: post));
      case AppRouteNames.reports:
        final userId = settings.arguments as String;

        return MaterialPageRoute(builder: (_) => ReportsScreen(userId: userId));
      case AppRouteNames.savedPosts:
        return MaterialPageRoute(builder: (_) => const SavedPostsScreen());
      case AppRouteNames.myPosts:
        return MaterialPageRoute(builder: (_) => const MyPostsScreen());
      case AppRouteNames.bugReport:
        return MaterialPageRoute(builder: (_) => const BugReportScreen());
      case AppRouteNames.appVersionCheck:
        final forceUpdate = settings.arguments as bool?;

        return MaterialPageRoute(
          builder: (_) =>
              AppVersionCheckScreen(forceUpdate: forceUpdate ?? false),
        );
      case AppRouteNames.sessionCheck:
        return MaterialPageRoute(builder: (_) => const SessionCheckScreen());
      case AppRouteNames.bugReport:
        return MaterialPageRoute(builder: (_) => const BugReportScreen());
      case AppRouteNames.webinarDetails:
        final webinarId = settings.arguments as String;

        return MaterialPageRoute(
          builder: (_) => WebinarDetailScreen(webinarId: webinarId),
        );

      case AppRouteNames.expertRequests:
        final userId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => ExpertRequestsScreen(userId: userId),
        );
      case AppRouteNames.myOrders:
        return MaterialPageRoute(builder: (_) => OrderScreen());
      case AppRouteNames.webinarRegistrations:
        final userId = settings.arguments as String;

        return MaterialPageRoute(
          builder: (_) => WebinarRegistrationsScreen(userId: userId),
        );

      // ---------------- Fallback ----------------
      default:
        return _notFound();
    }
  }

  static MaterialPageRoute _notFound() => MaterialPageRoute(
    builder: (context) => NotFoundScreen(
      title: AppLocalizationsService.current.routeNotFound,
      message: AppLocalizationsService.current.routeNotFound,
    ),
  );
}
