import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

/// Archivo seleccionado antes de enviar evidencia.
class PickedEvidenceFile {
  PickedEvidenceFile({
    required this.base64,
    required this.fileName,
    required this.mimeType,
    required this.type,
    required this.bytesLength,
  });

  final String base64;
  final String fileName;
  final String mimeType;
  final String type;
  final int bytesLength;
}

class EvidenceAttachmentPreview extends StatelessWidget {
  const EvidenceAttachmentPreview({
    super.key,
    required this.file,
    required this.l10n,
    required this.onRemove,
  });

  final PickedEvidenceFile file;
  final AppLocalizations l10n;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: _buildLeading(),
        title: Text(file.fileName, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(_typeLabel(l10n)),
        trailing: IconButton(
          icon: const Icon(Icons.close),
          onPressed: onRemove,
        ),
      ),
    );
  }

  Widget _buildLeading() {
    if (file.type == 'photo') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.memory(
          base64Decode(file.base64),
          width: 48,
          height: 48,
          fit: BoxFit.cover,
        ),
      );
    }
    final icon = file.type == 'video' ? Icons.videocam : Icons.insert_drive_file;
    return Icon(icon, size: 32);
  }

  String _typeLabel(AppLocalizations l10n) {
    return switch (file.type) {
      'photo' => l10n.evidencePhoto,
      'video' => l10n.evidenceVideo,
      _ => l10n.evidenceFile,
    };
  }
}
