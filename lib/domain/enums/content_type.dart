enum ContentType {
  html(fileExtension: 'html'),
  json(fileExtension: 'json'),
  unknown(fileExtension: 'bin');

  const ContentType({required this.fileExtension});

  final String fileExtension;
}
