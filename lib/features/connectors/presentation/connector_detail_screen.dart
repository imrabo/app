import 'package:flutter/material.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/features/tools/presentation/bloc/tools_bloc.dart';
import 'package:imrabo/features/tools/presentation/bloc/tools_event.dart';
import 'package:imrabo/features/connectors/runtime/connector_install_service.dart';
import 'package:imrabo/features/mcp/data/models/connector_catalog_entry.dart';

import 'connector_configuration_screen.dart';

class ConnectorDetailScreen extends StatefulWidget {
  final ConnectorCatalogEntry entry;
  final ConnectorManifest manifest;
  final ConnectorInstallService installService;
  const ConnectorDetailScreen({super.key,required this.entry,required this.manifest,required this.installService});
  @override State<ConnectorDetailScreen> createState()=>_ConnectorDetailScreenState();
}
class _ConnectorDetailScreenState extends State<ConnectorDetailScreen> {
  late Future<InstalledConnector?> _installed;
  bool _working=false;
  @override void initState(){super.initState();_reload();}
  void _reload()=>_installed=widget.installService.findInstalled(widget.manifest.id);
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(widget.manifest.name)),
    body:FutureBuilder<InstalledConnector?>(future:_installed,builder:(context,snapshot){
      if(snapshot.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
      final installed=snapshot.data;final manifest=widget.manifest;
      final fields=widget.installService.credentialFields(manifest);
      return ListView(padding:const EdgeInsets.all(16),children:[
        Wrap(spacing:8,runSpacing:4,children:[
          Chip(label:Text(manifest.connectorType.toUpperCase())),
          Chip(label:Text('v${manifest.version}')),
          if(installed!=null)Chip(label:Text(installed.enabled?'Installed':'Disabled'))
        ]),
        const SizedBox(height:8),Text(manifest.description,style:Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height:20),Text('Connection details',style:Theme.of(context).textTheme.titleMedium),
        _info('Execution type',manifest.connectorType),_info('Authentication',manifest.authType),
        if(manifest.connectorType=='mcp')_info('Endpoint',manifest.endpoint)
        else if(manifest.connection['baseUrl']!=null)_info('Base URL',manifest.connection['baseUrl'].toString()),
        if(fields.isNotEmpty)...[
          const SizedBox(height:16),Text('Required configuration',style:Theme.of(context).textTheme.titleMedium),
          ...fields.map((f)=>_info(f['label']?.toString()??f['key'].toString(),f['required']==true?'Required':'Optional'))
        ],
        if(manifest.tools.isNotEmpty)...[
          const SizedBox(height:16),Text('Tools exposed',style:Theme.of(context).textTheme.titleMedium),
          ...manifest.tools.map((tool)=>Card(child:ListTile(leading:const Icon(Icons.build_circle_outlined),
            title:Text(tool['name']?.toString()??'Tool'),subtitle:Text(tool['description']?.toString()??''))))
        ],
        const SizedBox(height:24),
        if(installed==null)
          FilledButton.icon(onPressed:_working?null:_configureAndInstall,icon:const Icon(Icons.download_outlined),label:const Text('Install connector'))
        else ...[
          SwitchListTile(title:const Text('Enabled'),value:installed.enabled,onChanged:_working?null:_toggle),
          OutlinedButton.icon(onPressed:_working?null:_configureAndUpdate,icon:const Icon(Icons.sync),
            label:Text(installed.version!=manifest.version?'Update to v${manifest.version}':'Reconfigure credentials')),
          TextButton.icon(onPressed:_working?null:_uninstall,icon:const Icon(Icons.delete_outline),
            label:const Text('Uninstall connector'),style:TextButton.styleFrom(foregroundColor:Theme.of(context).colorScheme.error))
        ],
        if(_working)const Padding(padding:EdgeInsets.all(12),child:Center(child:CircularProgressIndicator()))
      ]);
    }),
  );
  Widget _info(String label,String value)=>ListTile(contentPadding:EdgeInsets.zero,title:Text(label),subtitle:SelectableText(value));
  Future<Map<String,String>?> _requestCredentials() async {
    final fields=widget.installService.credentialFields(widget.manifest);
    if(fields.isEmpty)return <String,String>{};
    return Navigator.of(context).push<Map<String,String>>(MaterialPageRoute(
      builder:(_)=>ConnectorConfigurationScreen(connectorName:widget.manifest.name,fields:fields)));
  }
  Future<void> _configureAndInstall() async {
    final values=await _requestCredentials();if(values==null||!mounted)return;
    setState(()=>_working=true);
    try{await widget.installService.install(widget.manifest,values);locator<ToolsBloc>().add(const ToolsRefreshed());if(mounted){setState(_reload);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Connector installed.')));}}
    catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Installation failed: $e')));}
    finally{if(mounted)setState(()=>_working=false);}
  }
  Future<void> _configureAndUpdate() async {
    final values=await _requestCredentials();if(values==null||!mounted)return;
    setState(()=>_working=true);
    try{await widget.installService.uninstall(widget.manifest.id);await widget.installService.install(widget.manifest,values);locator<ToolsBloc>().add(const ToolsRefreshed());
      if(mounted){setState(_reload);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Connector updated.')));}}
    catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Update failed: $e')));}
    finally{if(mounted)setState(()=>_working=false);}
  }
  Future<void> _toggle(bool enabled) async {
    setState(()=>_working=true);
    try{await widget.installService.setEnabled(widget.manifest.id,enabled);locator<ToolsBloc>().add(const ToolsRefreshed());if(mounted)setState(_reload);}
    catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Could not update connector: $e')));}
    finally{if(mounted)setState(()=>_working=false);}
  }
  Future<void> _uninstall() async {
    final confirmed=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
      title:const Text('Uninstall connector?'),content:Text('Remove ${widget.manifest.name} and its saved credentials?'),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),
        FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Uninstall'))]));
    if(confirmed!=true||!mounted)return;
    setState(()=>_working=true);
    try{await widget.installService.uninstall(widget.manifest.id);locator<ToolsBloc>().add(const ToolsRefreshed());if(mounted){setState(_reload);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Connector uninstalled.')));}}
    catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Uninstall failed: $e')));}
    finally{if(mounted)setState(()=>_working=false);}
  }
}
