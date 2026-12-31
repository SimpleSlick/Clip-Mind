class TagItem {
  final int? tagId;
  final String tagName;
  final String? color_hex;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TagItem({
    this.tagId,
    required this.tagName,
    this.color_hex,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, Object?> toMap() => {
    'tag_id': tagId,
    'tag_name': tagName,
    'color_hex': color_hex,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };

  factory TagItem.fromMap(Map<String, Object?> m) => TagItem(
    tagId: m['tag_id'] as int?,
    tagName: m['tag_name'] as String,
    color_hex: m['color_hex'] as String?,
    createdAt: DateTime.fromMillisecondsSinceEpoch(m['created_at'] as int),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(m['updated_at'] as int),
  );
}
