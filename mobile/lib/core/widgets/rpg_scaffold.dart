import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import 'gradient_background.dart';
import '../../features/family/presentation/widgets/parent_realm_panel.dart';

/// Scaffold base con fondo RPG y SafeArea.
class RpgScaffold extends StatelessWidget {
  const RpgScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.useParentBackground = false,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final bool useParentBackground;

  @override
  Widget build(BuildContext context) {
    final background = useParentBackground
        ? ParentRealmBackground(child: SafeArea(child: body))
        : GradientBackground(child: SafeArea(child: body));

    return Scaffold(
      extendBodyBehindAppBar: appBar != null,
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      body: background,
    );
  }
}

/// AppBar transparente con título dorado.
class RpgAppBar extends StatelessWidget implements PreferredSizeWidget {
  const RpgAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
  });

  final String title;
  final List<Widget>? actions;
  final Widget? leading;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: leading,
      title: Text(
        title,
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontSize: 20,
              color: const Color(AppColors.gold),
            ),
      ),
      actions: actions,
    );
  }
}
