import 'package:flutter/material.dart';
import 'package:imrabo/routes.dart';

class HelpAppBarAction extends StatelessWidget {
  const HelpAppBarAction({super.key});
  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Help',
    icon: const Icon(Icons.help_outline),
    onPressed: () => Navigator.of(context).pushNamed(AppRoutes.helpFeedback),
  );
}
