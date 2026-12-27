enum ContentType {
  html(fileExtension: 'html'),
  json(fileExtension: 'json'),
  text(fileExtension: 'txt'),
  binary(fileExtension: 'bin'),
  unknown(fileExtension: 'bin');

  const ContentType({required this.fileExtension});

  final String fileExtension;
}
