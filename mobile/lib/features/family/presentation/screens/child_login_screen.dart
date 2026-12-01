import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/demo/demo_info_banner.dart';
import '../../../../core/demo/demo_providers.dart';
import '../../../../core/widgets/rpg_button.dart';
import '../../../../core/widgets/rpg_card.dart';
import '../../../../core/widgets/rpg_scaffold.dart';
import '../../../../core/widgets/rpg_text_field.dart';
import '../../domain/entities/child_profile_entity.dart';
import '../providers/family_providers.dart';

/// Login del hijo: seleccionar perfil + PIN.
class ChildLoginScreen extends ConsumerStatefulWidget {
  const ChildLoginScreen({super.key});

  @override
  ConsumerState<ChildLoginScreen> createState() => _ChildLoginScreenState();
}

class _ChildLoginScreenState extends ConsumerState<ChildLoginScreen> {
  ChildProfileEntity? _selectedProfile;
  final _pinController = TextEditingController();
  String? _pinError;
  bool _isLoading = false;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final l10n = AppLocalizations.of(context)!;
    final profile = _selectedProfile;

    if (profile == null) return;

    final pin = _pinController.text.trim();
    if (pin.length != AppConstants.pinLength) {
      setState(() => _pinError = l10n.pinRequired);
      return;
    }

    setState(() {
      _pinError = null;
      _isLoading = true;
    });

    final valid = await ref
        .read(childProfileRepositoryProvider)
        .verifyPin(profile.id, pin);

    if (!mounted) return;

    if (valid) {
      ref.read(activeChildSessionProvider.notifier).state = profile;
      context.go(AppRoutes.childHome);
    } else {
      setState(() {
        _pinError = l10n.wrongPin;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final childrenAsync = ref.watch(activeChildrenProvider);
    final demoAsync = ref.watch(demoLoadedProvider);

    return RpgScaffold(
      appBar: RpgAppBar(
        title: l10n.childLoginTitle,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.welcome),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.childLoginSubtitle, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 12),
            demoAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
              data: (loaded) => loaded
                  ? const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: DemoInfoBanner(),
                    )
                  : const SizedBox.shrink(),
            ),
            Text(l10n.selectProfile, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Expanded(
              child: childrenAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => Center(child: Text(l10n.errorGeneric)),
                data: (children) {
                  if (children.isEmpty) {
                    return Center(
                      child: Text(
                        l10n.noProfilesAvailable,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    );
                  }
                  return ListView.separated(
                    itemCount: children.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final child = children[index];
                      final selected = _selectedProfile?.id == child.id;
                      return RpgCard(
                        onTap: () => setState(() => _selectedProfile = child),
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Text(child.avatarEmoji, style: const TextStyle(fontSize: 32)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                child.name,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            if (selected)
                              const Icon(Icons.check_circle, color: Color(AppColors.gold)),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            if (_selectedProfile != null) ...[
              const SizedBox(height: 12),
              RpgTextField(
                controller: _pinController,
                label: l10n.enterPin,
                errorText: _pinError,
                keyboardType: TextInputType.number,
                maxLength: AppConstants.pinLength,
                obscureText: true,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _login(),
              ),
              const SizedBox(height: 16),
              RpgButton(
                label: l10n.continueButton,
                icon: Icons.login,
                isLoading: _isLoading,
                onPressed: _login,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
