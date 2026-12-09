import 'package:flutter/material.dart';

/// Full-area loading indicator used while a screen fetches its first data.
class AppLoadingView extends StatelessWidget {
  /// Creates the loading view.
  const AppLoadingView({super.key});

  @override
  Widget build(BuildContext context) => const Center(child: CircularProgressIndicator());
}
