import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_quest/core/utils/evidence_blob.dart';
import 'package:kingdom_quest/core/utils/evidence_type_helper.dart';
import 'package:kingdom_quest/features/quests/domain/entities/evidence_file_input.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/widgets/rpg_button.dart';
import '../../../../core/widgets/rpg_card.dart';
import '../../../../core/widgets/rpg_scaffold.dart';
import '../../../../core/widgets/rpg_text_field.dart';
import '../providers/quest_providers.dart';
import '../widgets/evidence_attachment_preview.dart';

/// Hijo envía evidencia (texto + archivos opcionales).
class SubmitEvidenceScreen extends ConsumerStatefulWidget {
  const SubmitEvidenceScreen({super.key, required this.assignmentId});

  final String assignmentId;

  @override
  ConsumerState<SubmitEvidenceScreen> createState() =>
      _SubmitEvidenceScreenState();
}

class _SubmitEvidenceScreenState extends ConsumerState<SubmitEvidenceScreen> {
  final _textController = TextEditingController();
  final _files = <PickedEvidenceFile>[];
  bool _isLoading = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final l10n = AppLocalizations.of(context)!;
    final result = await FilePicker.platform.pickFiles(
      withData: true,
      allowMultiple: true,
      type: FileType.any,
    );
    if (result == null) return;

    final added = <PickedEvidenceFile>[];
    for (final file in result.files) {
      final bytes = file.bytes;
      if (bytes == null) continue;
      if (bytes.length > EvidenceTypeHelper.maxFileBytes) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.evidenceFileTooLarge)),
          );
        }
        continue;
      }
      final name = file.name;
      final mime = EvidenceTypeHelper.displayMime(
        file.extension != null
            ? EvidenceTypeHelper.mimeFromExtension(file.extension)
            : null,
        name,
      );
      added.add(PickedEvidenceFile(
        base64: base64Encode(bytes),
        fileName: name,
        mimeType: mime,
        type: EvidenceTypeHelper.resolveType(mime, name),
        bytesLength: bytes.length,
      ));
    }

    if (added.isEmpty) return;
    setState(() => _files.addAll(added));
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final text = _textController.text.trim();
    if (text.isEmpty && _files.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.evidenceRequired)),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref.read(questRepositoryProvider).submitEvidence(
            assignmentId: widget.assignmentId,
            text: text.isEmpty ? null : text,
            files: _files
                .map(
                  (f) => EvidenceFileInput(
                    base64: f.base64,
                    fileName: f.fileName,
                    mimeType: f.mimeType,
                    type: f.type,
                  ),
                )
                .toList(),
          );
      refreshData(ref);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.evidenceSubmitted)),
      );
      context.go(AppRoutes.childQuests);
    } catch (_) {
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
    final questAsync = ref.watch(questAssignmentProvider(widget.assignmentId));

    return RpgScaffold(
      appBar: RpgAppBar(
        title: l10n.submitEvidenceTitle,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: questAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l10n.errorGeneric)),
        data: (quest) {
          if (quest == null) return Center(child: Text(l10n.errorGeneric));
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RpgCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${quest.icon} ${quest.title}',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(quest.description),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                RpgTextField(
                  controller: _textController,
                  label: l10n.evidenceText,
                  hint: l10n.evidenceTextHint,
                ),
                const SizedBox(height: 16),
                RpgButton(
                  label: l10n.addAttachment,
                  icon: Icons.attach_file,
                  isSecondary: true,
                  onPressed: _pickFile,
                ),
                if (_files.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ..._files.map(
                        (file) => EvidenceAttachmentPreview(
                          file: file,
                          l10n: l10n,
                          onRemove: () =>
                              setState(() => _files.remove(file)),
                        ),
                      ),
                ],
                const SizedBox(height: 24),
                RpgButton(
                  label: l10n.sendEvidence,
                  icon: Icons.send,
                  isLoading: _isLoading,
                  onPressed: _submit,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
