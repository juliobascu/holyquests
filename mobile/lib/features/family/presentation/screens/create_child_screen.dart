import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/rpg_button.dart';
import '../../../../core/widgets/rpg_scaffold.dart';
import '../../../../core/widgets/rpg_text_field.dart';
import '../providers/family_providers.dart';

/// Formulario para crear un nuevo perfil de hijo.
class CreateChildScreen extends ConsumerStatefulWidget {
  const CreateChildScreen({super.key});

  @override
  ConsumerState<CreateChildScreen> createState() => _CreateChildScreenState();
}

class _CreateChildScreenState extends ConsumerState<CreateChildScreen> {
  final _nameController = TextEditingController();
  final _pinController = TextEditingController();
  String _selectedAvatar = AppConstants.avatarEmojis.first;
  String? _nameError;
  String? _pinError;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  bool _validate(AppLocalizations l10n) {
    var valid = true;
    setState(() {
      _nameError = null;
      _pinError = null;

      if (_nameController.text.trim().isEmpty) {
        _nameError = l10n.nameRequired;
        valid = false;
      }
      final pin = _pinController.text.trim();
      if (pin.length != AppConstants.pinLength) {
        _pinError = l10n.pinRequired;
        valid = false;
      } else if (!RegExp(r'^\d+$').hasMatch(pin)) {
        _pinError = l10n.pinMustBeDigits;
        valid = false;
      }
    });
    return valid;
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_validate(l10n)) return;

    setState(() => _isLoading = true);
    try {
      await ref.read(childProfileRepositoryProvider).create(
            name: _nameController.text,
            pin: _pinController.text.trim(),
            avatarEmoji: _selectedAvatar,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.childCreated)),
      );
      context.pop();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric)),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return RpgScaffold(
      appBar: RpgAppBar(
        title: l10n.createChildTitle,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.createChildSubtitle, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 24),
            RpgTextField(
              controller: _nameController,
              label: l10n.childName,
              hint: l10n.childNameHint,
              errorText: _nameError,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 20),
            RpgTextField(
              controller: _pinController,
              label: l10n.childPin,
              hint: l10n.childPinHint,
              errorText: _pinError,
              keyboardType: TextInputType.number,
              maxLength: AppConstants.pinLength,
              obscureText: true,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            const SizedBox(height: 24),
            Text(
              l10n.chooseAvatar,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: const Color(AppColors.goldLight),
                  ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: AppConstants.avatarEmojis.map((emoji) {
                final selected = emoji == _selectedAvatar;
                return GestureDetector(
                  onTap: () => setState(() => _selectedAvatar = emoji),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(AppColors.gold).withValues(alpha: 0.2)
                          : const Color(AppColors.surface),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected
                            ? const Color(AppColors.gold)
                            : const Color(AppColors.surfaceLight),
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Text(emoji, style: const TextStyle(fontSize: 28)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            RpgButton(
              label: l10n.create,
              icon: Icons.check,
              isLoading: _isLoading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
