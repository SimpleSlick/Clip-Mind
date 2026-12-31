class ClipTagItem {
  final int clipId;
  final int tagId;
  final DateTime createdAt;

  const ClipTagItem({
    required this.clipId,
    required this.tagId,
    required this.createdAt,
  });

  Map<String, Object> toMap() => {
    'clip_id': clipId,
    'tag_id': tagId,
    'created_at': createdAt.millisecondsSinceEpoch,
  };

  factory ClipTagItem.fromMap(Map<String, Object?> m) => ClipTagItem(
    clipId: m['clip_id'] as int,
    tagId: m['tag_id'] as int,
    createdAt: DateTime.fromMillisecondsSinceEpoch(m['created_at'] as int),
  );
}
