import 'dart:convert';
import 'dart:html' as html;
import 'dart:typed_data';

/// Abre evidencia en una pestaña nueva (web).
void openEvidenceBytes(Uint8List bytes, String mimeType, String fileName) {
  final blob = html.Blob([bytes], mimeType);
  final url = html.Url.createObjectUrlFromBlob(blob);
  html.window.open(url, '_blank');
  Future<void>.delayed(const Duration(seconds: 30), () {
    html.Url.revokeObjectUrl(url);
  });
}

String? createEvidenceBlobUrl(Uint8List bytes, String mimeType) {
  final blob = html.Blob([bytes], mimeType);
  return html.Url.createObjectUrlFromBlob(blob);
}

void revokeEvidenceBlobUrl(String url) => html.Url.revokeObjectUrl(url);

/// Atajo para datos base64 almacenados en SQLite.
void openEvidenceBase64(String base64, String mimeType, String fileName) {
  openEvidenceBytes(base64Decode(base64), mimeType, fileName);
}
