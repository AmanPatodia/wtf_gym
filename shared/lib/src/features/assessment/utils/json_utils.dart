List<T> decodeList<T>(
  Object? value,
  T Function(Map<String, Object?> json) fromJson,
) => (value as List? ?? const [])
    .map((item) => fromJson((item as Map).cast<String, Object?>()))
    .toList();
