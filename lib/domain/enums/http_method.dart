enum HttpMethod {
  get,
  post,
  patch,
  update,
  delete,
  options,
  head,
  connect,
  trace;

  static List<String> get methods => values.map((value) => value.toString()).toList();

  @override
  String toString() => name.toString().toUpperCase();
}
