class Contact {
  const Contact({
    required this.id,
    required this.name,
    required this.handle,
    required this.colorIndex,
  });

  final String id;
  final String name;
  final String handle;
  final int colorIndex;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}
