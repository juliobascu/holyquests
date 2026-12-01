/// Archivo adjunto para enviar como evidencia.
class EvidenceFileInput {
  const EvidenceFileInput({
    required this.base64,
    required this.fileName,
    required this.mimeType,
    required this.type,
  });

  final String base64;
  final String fileName;
  final String mimeType;
  final String type;
}
