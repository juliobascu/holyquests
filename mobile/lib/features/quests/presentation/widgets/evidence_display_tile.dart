import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:kingdom_quest/core/utils/evidence_blob.dart';
import 'package:kingdom_quest/features/quests/domain/entities/quest_entities.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';
import 'package:video_player/video_player.dart';

import 'evidence_fullscreen_photo.dart';

/// Muestra evidencia multimedia con reproducción y apertura de archivos.
class EvidenceDisplayTile extends StatelessWidget {
  const EvidenceDisplayTile({
    super.key,
    required this.evidence,
    required this.l10n,
  });

  final EvidenceEntity evidence;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    if (evidence.isText) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(evidence.textContent ?? ''),
          ),
        ),
      );
    }

    if (!evidence.hasBinary) return const SizedBox.shrink();

    if (evidence.isPhoto) {
      return _PhotoEvidence(evidence: evidence, l10n: l10n);
    }

    if (evidence.isVideo) {
      return _VideoEvidence(evidence: evidence, l10n: l10n);
    }

    return _FileEvidence(evidence: evidence, l10n: l10n);
  }
}

class _PhotoEvidence extends StatelessWidget {
  const _PhotoEvidence({required this.evidence, required this.l10n});

  final EvidenceEntity evidence;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final bytes = base64Decode(evidence.photoBase64!);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GestureDetector(
              onTap: () => showEvidencePhotoFullscreen(context, bytes),
              child: Image.memory(bytes, fit: BoxFit.cover),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: TextButton.icon(
                onPressed: () => showEvidencePhotoFullscreen(context, bytes),
                icon: const Icon(Icons.fullscreen),
                label: Text(l10n.viewEvidence),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VideoEvidence extends StatelessWidget {
  const _VideoEvidence({required this.evidence, required this.l10n});

  final EvidenceEntity evidence;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) {
      return _FileEvidence(evidence: evidence, l10n: l10n);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                evidence.fileName ?? l10n.evidenceVideo,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              EvidenceVideoPlayer(
                base64: evidence.photoBase64!,
                mimeType: evidence.mimeType ?? 'video/mp4',
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => openEvidenceBase64(
                    evidence.photoBase64!,
                    evidence.mimeType ?? 'video/mp4',
                    evidence.fileName ?? 'video',
                  ),
                  icon: const Icon(Icons.open_in_new),
                  label: Text(l10n.viewEvidence),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FileEvidence extends StatelessWidget {
  const _FileEvidence({required this.evidence, required this.l10n});

  final EvidenceEntity evidence;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final name = evidence.fileName ?? l10n.evidenceAttachment;
    final mime = evidence.mimeType ?? 'application/octet-stream';
    final isPdf = mime.contains('pdf') || name.toLowerCase().endsWith('.pdf');

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: ListTile(
          leading: Icon(isPdf ? Icons.picture_as_pdf : Icons.insert_drive_file,
              size: 32),
          title: Text(name),
          subtitle: Text(isPdf ? l10n.evidencePdf : l10n.evidenceFile),
          trailing: IconButton(
            icon: const Icon(Icons.open_in_new),
            tooltip: l10n.viewEvidence,
            onPressed: () {
              openEvidenceBase64(evidence.photoBase64!, mime, name);
            },
          ),
        ),
      ),
    );
  }
}

/// Reproductor de video desde base64 (web con blob URL).
class EvidenceVideoPlayer extends StatefulWidget {
  const EvidenceVideoPlayer({
    super.key,
    required this.base64,
    required this.mimeType,
  });

  final String base64;
  final String mimeType;

  @override
  State<EvidenceVideoPlayer> createState() => _EvidenceVideoPlayerState();
}

class _EvidenceVideoPlayerState extends State<EvidenceVideoPlayer> {
  VideoPlayerController? _controller;
  String? _blobUrl;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    if (!kIsWeb) {
      setState(() => _failed = true);
      return;
    }
    try {
      final bytes = base64Decode(widget.base64);
      _blobUrl = createEvidenceBlobUrl(bytes, widget.mimeType);
      if (_blobUrl == null) {
        setState(() => _failed = true);
        return;
      }
      final controller = VideoPlayerController.networkUrl(Uri.parse(_blobUrl!));
      await controller.initialize();
      if (!mounted) return;
      setState(() => _controller = controller);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    if (_blobUrl != null) revokeEvidenceBlobUrl(_blobUrl!);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return Text(AppLocalizations.of(context)!.evidenceVideoUnavailable);
    }
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const SizedBox(
        height: 180,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return Column(
      children: [
        AspectRatio(
          aspectRatio: controller.value.aspectRatio,
          child: VideoPlayer(controller),
        ),
        VideoProgressIndicator(controller, allowScrubbing: true),
        IconButton(
          icon: Icon(
            controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
          ),
          onPressed: () {
            setState(() {
              controller.value.isPlaying
                  ? controller.pause()
                  : controller.play();
            });
          },
        ),
      ],
    );
  }
}
