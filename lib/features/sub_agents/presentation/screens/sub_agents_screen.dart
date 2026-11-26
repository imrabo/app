import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:imrabo/core/di/locator.dart';
import '../bloc/sub_agents_bloc.dart';
import '../widgets/sub_agent_editor_sheet.dart';
import '../../domain/entities/sub_agent_definition.dart';

class SubAgentsScreen extends StatelessWidget {
  const SubAgentsScreen({super.key});
  @override Widget build(BuildContext context)=>BlocProvider(create:(_)=>locator<SubAgentsBloc>()..add(const LoadSubAgents()),child:const _SubAgentsView());
}
class _SubAgentsView extends StatelessWidget {
  const _SubAgentsView();
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Sub-Agents')),
    floatingActionButton:FloatingActionButton.extended(onPressed:()=>showModalBottomSheet<void>(context:context,isScrollControlled:true,useSafeArea:true,builder:(_)=>BlocProvider.value(value:context.read<SubAgentsBloc>(),child:const SubAgentEditorSheet())),icon:const Icon(Icons.add),label:const Text('Create agent')),
    body:BlocBuilder<SubAgentsBloc,SubAgentsState>(builder:(context,state){
      if(state.loading&&state.agents.isEmpty)return const Center(child:CircularProgressIndicator());
      if(state.agents.isEmpty)return Center(child:Padding(padding:const EdgeInsets.all(32),child:Column(mainAxisSize:MainAxisSize.min,children:[
        if(state.error!=null) Text(state.error!,style:TextStyle(color:Theme.of(context).colorScheme.error),textAlign:TextAlign.center),
        const Icon(Icons.smart_toy_outlined,size:48),const SizedBox(height:12),const Text('No sub-agents configured'),
        const SizedBox(height:6),const Text('Create a specialist or import a JSON manifest.',textAlign:TextAlign.center),
        const SizedBox(height:16),OutlinedButton.icon(onPressed:()=>_import(context),icon:const Icon(Icons.code),label:const Text('Import JSON'))])));
      return ListView(padding:const EdgeInsets.fromLTRB(16,16,16,96),children:[
        if(state.error!=null) Padding(padding:const EdgeInsets.only(bottom:8),child:Text(state.error!,style:TextStyle(color:Theme.of(context).colorScheme.error))),
        Text('${state.agents.length} configured agents',style:Theme.of(context).textTheme.bodySmall),
        ...state.agents.map((a)=>Card(child:ListTile(leading:const CircleAvatar(child:Icon(Icons.smart_toy_outlined)),
          title:Text(a.name),subtitle:Text(a.description,maxLines:2,overflow:TextOverflow.ellipsis),
          trailing:Row(mainAxisSize:MainAxisSize.min,children:[IconButton(tooltip:'Export JSON',icon:const Icon(Icons.ios_share),onPressed:()=>_export(context,a)),Switch(value:a.enabled,onChanged:(v)=>context.read<SubAgentsBloc>().add(ToggleSubAgent(a.id,v)))]),
          onTap:()=>showModalBottomSheet<void>(context:context,isScrollControlled:true,useSafeArea:true,builder:(_)=>BlocProvider.value(value:context.read<SubAgentsBloc>(),child:SubAgentEditorSheet(existing:a)))))),
        OutlinedButton.icon(onPressed:()=>_import(context),icon:const Icon(Icons.file_download_outlined),label:const Text('Import JSON'))]);
    }),
  );
  Future<void> _export(BuildContext context,SubAgentDefinition agent) async {
    final value=agent.exportJson();
    await showDialog<void>(context:context,builder:(ctx)=>AlertDialog(title:Text('Export ${agent.name}'),content:SizedBox(width:520,child:SingleChildScrollView(child:SelectableText(value))),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Close')),FilledButton.icon(onPressed:() async {await Clipboard.setData(ClipboardData(text:value));if(ctx.mounted)Navigator.pop(ctx);},icon:const Icon(Icons.copy),label:const Text('Copy JSON'))]));
  }
  Future<void> _import(BuildContext context) async {
    final controller=TextEditingController();
    final value=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Import agent JSON'),
      content:SizedBox(width:520,child:TextField(controller:controller,minLines:8,maxLines:16,decoration:const InputDecoration(hintText:'Paste agent manifest',border:OutlineInputBorder()))),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,controller.text),child:const Text('Import'))]));
    controller.dispose();if(value==null||!context.mounted)return;context.read<SubAgentsBloc>().add(ImportSubAgent(value));
  }
}
