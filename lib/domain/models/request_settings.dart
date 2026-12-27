class RequestSettings {
  final bool followRedirects;
  final int maxRedirects;
  final Duration? timeout;

  const RequestSettings({
    this.followRedirects = true,
    this.maxRedirects = 5,
    this.timeout,
  });
}
