import 'package:flutter/material.dart';
import 'package:imrabo/core/agent/agent_execution_settings.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/core/storage/shared_pref.dart';
import 'package:imrabo/routes.dart';

class ConfigurationCenterScreen extends StatelessWidget {
  const ConfigurationCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pref = locator<SharedPref>();
    final config = AgentExecutionSettings.decode(
      pref.getString(AgentExecutionSettings.storageKey),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Configuration center')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Execution policies',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.tune),
              title: const Text('Agent execution'),
              subtitle: Text(
                'Main agent: ${config.mainMaxIterations} iterations • Sub-agent: ${config.subAgentMaxIterations} iterations',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AgentExecutionSettingsScreen(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Externally configured capabilities',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          _destination(
            context,
            Icons.smart_toy_outlined,
            'Sub-agents',
            'Imported and locally defined specialist agents',
            AppRoutes.subAgents,
          ),
          _destination(
            context,
            Icons.hub_outlined,
            'MCP connections',
            'Remote tool servers and their configuration',
            AppRoutes.mcpServers,
          ),
          _destination(
            context,
            Icons.extension_outlined,
            'Connectors & marketplace',
            'Installed connectors and marketplace-managed integrations',
            AppRoutes.marketplace,
          ),
          _destination(
            context,
            Icons.build_outlined,
            'Tools',
            'Built-in and connected tool availability',
            AppRoutes.tools,
          ),
          _destination(
            context,
            Icons.memory_outlined,
            'LLM configurations',
            'Saved provider and model profiles',
            AppRoutes.llmConfigurations,
          ),
        ],
      ),
    );
  }

  Widget _destination(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    String route,
  ) => Card(
    child: ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context).pushNamed(route),
    ),
  );
}

class AgentExecutionSettingsScreen extends StatefulWidget {
  const AgentExecutionSettingsScreen({super.key});
  @override
  State<AgentExecutionSettingsScreen> createState() =>
      _AgentExecutionSettingsScreenState();
}

class _AgentExecutionSettingsScreenState
    extends State<AgentExecutionSettingsScreen> {
  late AgentExecutionSettings value;

  @override
  void initState() {
    super.initState();
    value = AgentExecutionSettings.decode(
      locator<SharedPref>().getString(AgentExecutionSettings.storageKey),
    );
  }

  Future<void> _save() async {
    await locator<SharedPref>().setString(
      AgentExecutionSettings.storageKey,
      value.encode(),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Execution settings saved on this device.')),
    );
  }

  Widget _number(
    String title,
    String help,
    int current,
    int min,
    int max,
    ValueChanged<int> update,
  ) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          Text(help, style: Theme.of(context).textTheme.bodySmall),
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: current.toDouble(),
                  min: min.toDouble(),
                  max: max.toDouble(),
                  divisions: max - min,
                  label: '$current',
                  onChanged: (v) => setState(() => update(v.round())),
                ),
              ),
              SizedBox(
                width: 48,
                child: Text('$current', textAlign: TextAlign.end),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Agent execution settings')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Iteration and resource limits',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        _number(
          'Main agent iterations',
          'Maximum LLM/tool cycles for a normal chat request.',
          value.mainMaxIterations,
          1,
          100,
          (v) => value = value.copyWith(mainMaxIterations: v),
        ),
        _number(
          'Sub-agent iterations',
          'Default maximum for imported agents unless their manifest sets a lower limit.',
          value.subAgentMaxIterations,
          1,
          100,
          (v) => value = value.copyWith(subAgentMaxIterations: v),
        ),
        _number(
          'Main agent timeout (seconds)',
          'Wall-clock execution deadline for a main agent request.',
          value.mainTimeoutSeconds,
          5,
          1800,
          (v) => value = value.copyWith(mainTimeoutSeconds: v),
        ),
        _number(
          'Sub-agent timeout (seconds)',
          'Default wall-clock deadline for specialist agents.',
          value.subAgentTimeoutSeconds,
          5,
          1800,
          (v) => value = value.copyWith(subAgentTimeoutSeconds: v),
        ),
        _number(
          'Maximum tool calls',
          'Hard safety ceiling across one execution.',
          value.maxToolCalls,
          1,
          500,
          (v) => value = value.copyWith(maxToolCalls: v),
        ),
        Card(
          child: SwitchListTile(
            title: const Text('Detect repeated tool calls'),
            subtitle: const Text(
              'Stop an execution that repeats the same tool with identical arguments.',
            ),
            value: value.detectRepeatedToolCalls,
            onChanged: (v) => setState(
              () => value = value.copyWith(detectRepeatedToolCalls: v),
            ),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.save_outlined),
          label: const Text('Save configuration'),
        ),
      ],
    ),
  );
}
