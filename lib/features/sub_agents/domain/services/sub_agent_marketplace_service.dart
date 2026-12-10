import 'package:imrabo/features/connectors/runtime/connector_install_service.dart';
import 'package:imrabo/features/sub_agents/data/datasources/sub_agent_catalog_data_source.dart';
import 'package:imrabo/features/sub_agents/domain/entities/sub_agent_definition.dart';
import 'package:imrabo/features/sub_agents/domain/usecases/sub_agent_use_cases.dart';
import 'package:imrabo/features/tools/config/tool_registry.dart';

class SubAgentDependencyReport {
  final List<String> missingRequiredConnectors,
      missingBuiltinTools,
      missingOptionalConnectors;
  const SubAgentDependencyReport({
    this.missingRequiredConnectors = const [],
    this.missingBuiltinTools = const [],
    this.missingOptionalConnectors = const [],
  });
  bool get canInstall =>
      missingRequiredConnectors.isEmpty && missingBuiltinTools.isEmpty;
}

class SubAgentMarketplaceService {
  final SubAgentCatalogDataSource catalog;
  final SubAgentUseCases useCases;
  final ConnectorInstallService connectors;
  final ToolRegistry tools;
  const SubAgentMarketplaceService({
    required this.catalog,
    required this.useCases,
    required this.connectors,
    required this.tools,
  });
  Future<List<SubAgentCatalogEntry>> getCatalog() => catalog.getAgents();
  Future<SubAgentCatalogManifest> getManifest(SubAgentCatalogEntry entry) =>
      catalog.getManifest(entry);
  Future<SubAgentDefinition?> getInstalled(String id) => useCases.getById(id);

  Future<SubAgentDependencyReport> checkDependencies(
    SubAgentDefinition agent,
  ) async {
    final installed = await connectors.installed();
    final activeConnectorIds = installed
        .where((e) => e.enabled)
        .map((e) => e.id)
        .toSet();
    final toolNames = tools.all.map((e) => e.name).toSet();
    return SubAgentDependencyReport(
      missingRequiredConnectors: agent.requiredConnectorIds
          .where((id) => !activeConnectorIds.contains(id))
          .toList(),
      missingOptionalConnectors: agent.optionalConnectorIds
          .where((id) => !activeConnectorIds.contains(id))
          .toList(),
      missingBuiltinTools: agent.builtinDependencies
          .where((name) => !toolNames.contains(name))
          .toList(),
    );
  }

  Future<void> install(SubAgentCatalogManifest manifest) async {
    final current = await useCases.getById(manifest.agent.id);
    if (current != null && !current.marketplaceManaged) {
      throw StateError(
        'A user-created sub-agent already uses this ID. Rename or remove it before installing this marketplace agent.',
      );
    }
    final report = await checkDependencies(manifest.agent);
    if (!report.canInstall) {
      throw StateError(
        'Missing required dependencies: ${[...report.missingRequiredConnectors.map((e) => 'connector:$e'), ...report.missingBuiltinTools.map((e) => 'builtin:$e')].join(', ')}',
      );
    }
    final mapped = SubAgentDefinition.fromJson({
      ...manifest.json,
      'marketplace_managed': true,
      'catalog_id': manifest.entry.id,
      'version': manifest.entry.version,
      'enabled': current?.enabled ?? true,
    });
    await useCases.save(mapped);
  }

  Future<void> setEnabled(String id, bool enabled) async {
    final agent = await useCases.getById(id);
    if (agent == null || !agent.marketplaceManaged) {
      throw StateError('Marketplace sub-agent is not installed.');
    }
    if (enabled) {
      final report = await checkDependencies(agent);
      if (!report.canInstall) {
        throw StateError('Required dependencies are no longer available.');
      }
    }
    await useCases.setEnabled(id, enabled);
  }

  Future<void> uninstall(String id) async {
    final agent = await useCases.getById(id);
    if (agent == null) return;
    if (!agent.marketplaceManaged || agent.catalogId != id) {
      throw StateError(
        'Only marketplace-managed sub-agents can be removed here.',
      );
    }
    await useCases.delete(id);
  }
}
