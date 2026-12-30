enum ClipType { text, link, code, image }

class ClipItem {
  final String id;
  final String content;
  final ClipType type;
  final DateTime createdAt;

  ClipItem({
    required this.id,
    required this.content,
    required this.type,
    required this.createdAt,
  });
}
