import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:imrabo/features/auth/presentation/auth_screen.dart';
import 'package:imrabo/features/chat/presentation/screens/chat_screen.dart';
import 'package:imrabo/features/marketplace/presentation/marketplace_screen.dart';
import 'package:imrabo/features/mcp/presentation/screens/connector_catalog_screen.dart';
import 'package:imrabo/features/mcp/presentation/screens/mcp_server_detail_screen.dart';
import 'package:imrabo/features/mcp/presentation/screens/mcp_servers_screen.dart';
import 'package:imrabo/features/memory/presentation/screens/memory_screen.dart';
import 'package:imrabo/features/settings/presentation/screens/ai_provider_screen.dart';
import 'package:imrabo/features/settings/presentation/screens/configuration_center_screen.dart';
import 'package:imrabo/features/settings/presentation/screens/settings_screen.dart';
import 'package:imrabo/features/storage/presentation/local_data_screen.dart';
import 'package:imrabo/features/settings/presentation/views/help_feedback_view.dart';
import 'package:imrabo/features/settings/presentation/views/llm_configurations_view.dart';
import 'package:imrabo/features/splash/permission_screen.dart';
import 'package:imrabo/features/splash/splash_screen.dart';
import 'package:imrabo/features/sub_agents/presentation/screens/sub_agent_marketplace_screen.dart';
import 'package:imrabo/features/sub_agents/presentation/screens/sub_agents_screen.dart';
import 'package:imrabo/features/tools/presentation/screens/tools_screen.dart';

/// Application route names.
///
/// Keep route names centralized here so navigation does not depend
/// on hard-coded strings throughout the application.
abstract final class AppRoutes {
  // ---------------------------------------------------------------------------
  // Root
  // ---------------------------------------------------------------------------

  static const String home = '/';

  // ---------------------------------------------------------------------------
  // Features
  // ---------------------------------------------------------------------------

  static const String chat = '/chat';
  static const String auth = '/auth';
  static const String permissions = '/permissions';
  static const String memory = '/memory';
  static const String settings = '/settings';
  static const String localData = '/local-data';
  static const String aiProvider = '/ai-provider';
  static const String mcpServers = '/mcp-servers';
  static const String connectorCatalog = '/connector-catalog';
  static const String marketplace = '/marketplace';
  static const String subAgentMarketplace = '/sub-agent-marketplace';
  static const String mcpServersDetails = '/mcp-servers-details';
  static const String tools = '/tools';
  static const String subAgents = '/sub-agents';
  static const String llmConfigurations = '/llm-configurations';
  static const String helpFeedback = '/help-feedback';
  static const String configurationCenter = '/configuration-center';

  // ---------------------------------------------------------------------------
  // Route generation
  // ---------------------------------------------------------------------------

  static Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SplashScreen(),
        );
      case auth:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (_) => locator<AuthBloc>(),
            child: const AuthScreen(),
          ),
        );
      case chat:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ChatScreen(),
        );
      case permissions:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const PermissionScreen(),
        );

      case memory:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const MemoryScreen(),
        );

      case AppRoutes.settings:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SettingsScreen(),
        );
      case AppRoutes.localData:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const LocalDataScreen(),
        );
      case AppRoutes.configurationCenter:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ConfigurationCenterScreen(),
        );
      case AppRoutes.aiProvider:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const AiProviderScreen(),
        );
      case AppRoutes.mcpServers:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const McpServersScreen(),
        );
      case AppRoutes.connectorCatalog:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ConnectorCatalogScreen(),
        );
      case AppRoutes.marketplace:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const MarketplaceScreen(),
        );
      case AppRoutes.subAgentMarketplace:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SubAgentMarketplaceScreen(),
        );
      case AppRoutes.mcpServersDetails:
        final serverId = settings.arguments as String;
        if (kDebugMode) {
          print('--------------------server details: $serverId');
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => McpServerDetailScreen(serverId: serverId),
        );
      case AppRoutes.subAgents:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SubAgentsScreen(),
        );
      case AppRoutes.tools:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ToolsScreen(),
        );
      case AppRoutes.llmConfigurations:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const LlmConfigurationsView(),
        );
      case AppRoutes.helpFeedback:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const HelpFeedbackView(),
        );

      default:
        return _notFound(settings);
    }
  }

  // ---------------------------------------------------------------------------
  // Fallback
  // ---------------------------------------------------------------------------

  static Route<dynamic> _notFound(RouteSettings settings) {
    return MaterialPageRoute(
      settings: settings,
      builder: (_) => const _RouteNotFoundScreen(),
    );
  }
}

/// Minimal fallback screen.
///
/// Keep this local to the routing layer unless ImRabo later needs
/// a reusable application-wide error screen.
class _RouteNotFoundScreen extends StatelessWidget {
  const _RouteNotFoundScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: const Center(child: Text('The requested page could not be found.')),
    );
  }
}
