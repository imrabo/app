import 'package:flutter/material.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/core/widgets/help_app_bar_action.dart';
import 'package:imrabo/features/sub_agents/data/datasources/sub_agent_catalog_data_source.dart'
    show SubAgentCatalogEntry;
import 'package:imrabo/features/sub_agents/domain/services/sub_agent_marketplace_service.dart';

import 'sub_agent_marketplace_detail_screen.dart';

class SubAgentMarketplaceScreen extends StatefulWidget {
  const SubAgentMarketplaceScreen({super.key});
  @override
  State<SubAgentMarketplaceScreen> createState() =>
      _SubAgentMarketplaceScreenState();
}

class _SubAgentMarketplaceScreenState extends State<SubAgentMarketplaceScreen> {
  late final SubAgentMarketplaceService _service;
  late Future<List<SubAgentCatalogEntry>> _catalog;
  String _filter = 'All';
  @override
  void initState() {
    super.initState();
    _service = locator<SubAgentMarketplaceService>();
    _catalog = _service.getCatalog();
  }

  void _reload() => _catalog = _service.getCatalog();
  Future<void> _open(SubAgentCatalogEntry entry) async {
    try {
      final manifest = await _service.getManifest(entry);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => SubAgentMarketplaceDetailScreen(
            manifest: manifest,
            service: _service,
          ),
        ),
      );
      if (mounted) setState(_reload);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Unable to open agent: $error')));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Sub-Agent marketplace'),
      actions: [
        const HelpAppBarAction(),
        IconButton(
          tooltip: 'Refresh',
          onPressed: () => setState(_reload),
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: FutureBuilder<List<SubAgentCatalogEntry>>(
      future: _catalog,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off_outlined, size: 40),
                  const SizedBox(height: 12),
                  const Text('Unable to load sub-agents'),
                  Text(snapshot.error.toString(), textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => setState(_reload),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }
        final entries = snapshot.data ?? const <SubAgentCatalogEntry>[];
        final visible = entries
            .where(
              (e) =>
                  _filter == 'All' ||
                  e.category.toLowerCase() == _filter.toLowerCase(),
            )
            .toList();
        final categories = entries.map((e) => e.category).toSet().toList()
          ..sort();
        final filters = ['All', ...categories];
        return RefreshIndicator(
          onRefresh: () async {
            setState(_reload);
            await _catalog;
          },
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Install specialist agents into your local ImRabo agent library. Required connectors and built-in tools are checked before installation.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: filters
                        .map(
                          (f) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ChoiceChip(
                              label: Text(f),
                              selected: _filter == f,
                              onSelected: (_) => setState(() => _filter = f),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
              if (visible.isEmpty)
                const SliverFillRemaining(
                  child: Center(child: Text('No sub-agents in this category.')),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList.separated(
                    itemCount: visible.length,
                    itemBuilder: (context, index) {
                      final entry = visible[index];
                      return Card(
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.smart_toy_outlined),
                          ),
                          title: Text(entry.name),
                          subtitle: Text(
                            entry.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'v${entry.version}',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              const Icon(Icons.chevron_right),
                            ],
                          ),
                          onTap: () => _open(entry),
                        ),
                      );
                    },
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );
}
