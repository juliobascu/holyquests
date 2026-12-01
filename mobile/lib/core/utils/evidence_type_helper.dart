/// Clasifica archivos de evidencia por MIME o extensión.
abstract final class EvidenceTypeHelper {
  /// 50 MB — suficiente para videos cortos desde el móvil.
  static const maxFileBytes = 50 * 1024 * 1024;
  static const maxFileSizeLabel = '50 MB';

  static String resolveType(String? mimeType, String fileName) {
    final mime = (mimeType ?? '').toLowerCase();
    if (mime.startsWith('image/')) return 'photo';
    if (mime.startsWith('video/')) return 'video';

    final ext = fileName.contains('.')
        ? fileName.split('.').last.toLowerCase()
        : '';
    const imageExt = {'jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp', 'heic'};
    const videoExt = {'mp4', 'mov', 'avi', 'mkv', 'webm', '3gp'};
    if (imageExt.contains(ext)) return 'photo';
    if (videoExt.contains(ext)) return 'video';
    return 'file';
  }

  static String displayMime(String? mimeType, String fileName) {
    if (mimeType != null && mimeType.isNotEmpty) return mimeType;
    return mimeFromExtension(
      fileName.contains('.') ? fileName.split('.').last : null,
    );
  }

  static String mimeFromExtension(String? extension) {
    if (extension == null || extension.isEmpty) {
      return 'application/octet-stream';
    }
    return switch (extension.toLowerCase()) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'gif' => 'image/gif',
      'webp' => 'image/webp',
      'bmp' => 'image/bmp',
      'heic' => 'image/heic',
      'mp4' => 'video/mp4',
      'mov' => 'video/quicktime',
      'avi' => 'video/x-msvideo',
      'mkv' => 'video/x-matroska',
      'webm' => 'video/webm',
      'pdf' => 'application/pdf',
      'txt' => 'text/plain',
      'doc' || 'docx' => 'application/msword',
      _ => 'application/octet-stream',
    };
  }
}
