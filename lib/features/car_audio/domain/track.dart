class Track {
  const Track({required this.path, required this.title});

  /// Absolute file path on the device (also used as the MediaItem id).
  final String path;
  final String title;

  Map<String, String> toJson() => {'path': path, 'title': title};

  static Track? fromJson(Object? json) {
    if (json is! Map) return null;
    final path = json['path'];
    final title = json['title'];
    if (path is! String || path.isEmpty) return null;
    return Track(path: path, title: title is String && title.isNotEmpty ? title : path);
  }

  @override
  bool operator ==(Object other) => other is Track && other.path == path;

  @override
  int get hashCode => path.hashCode;
}
