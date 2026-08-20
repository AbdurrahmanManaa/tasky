class PreparedAttachment {
  final String localFilePath;
  final String fileName;
  final int fileSizeBytes;
  final String mimeType;

  PreparedAttachment({
    required this.localFilePath,
    required this.fileName,
    required this.fileSizeBytes,
    required this.mimeType,
  });
}
