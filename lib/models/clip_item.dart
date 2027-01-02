enum ClipType { text, link, code, image, email, path, number, file }

class ClipItem {
  final int? clipId;
  final int? collectionId;
  final String? title;
  final String content;
  final ClipType type;
  final String contentHash;
  final String? sourceApp;
  final String? sourceTitle;
  final int charCount;
  final int wordCount;
  final bool isPinned;
  final bool isSensitive;
  final bool isArchived;
  final bool isFavorite;
  final bool isLocked;
  final bool isInBin;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastCopiedAt;
  final DateTime? expiredAt;

  const ClipItem({
    this.clipId,
    this.collectionId,
    this.title,
    required this.content,
    required this.type,
    required this.contentHash,
    this.sourceApp,
    this.sourceTitle,
    required this.charCount,
    required this.wordCount,
    this.isPinned = false,
    this.isSensitive = false,
    this.isArchived = false,
    this.isFavorite = false,
    this.isLocked = false,
    this.isInBin = false,
    required this.createdAt,
    required this.updatedAt,
    this.lastCopiedAt,
    this.expiredAt,
  });

  Map<String, Object?> toMap() => {
    'clip_id': clipId,
    'collection_id': collectionId,
    'title': title,
    'content': content,
    'content_type': type.name,
    'content_hash': contentHash,
    'source_app': sourceApp,
    'source_title': sourceTitle,
    'char_count': charCount,
    'word_count': wordCount,
    'is_pinned': isPinned ? 1 : 0,
    'is_sensitive': isSensitive ? 1 : 0,
    'is_archived': isArchived ? 1 : 0,
    'is_favorite': isFavorite ? 1 : 0,
    'is_locked': isLocked ? 1 : 0,
    'is_in_bin': isInBin ? 1 : 0,
    'created_at': createdAt.millisecondsSinceEpoch,
    'updated_at': updatedAt.millisecondsSinceEpoch,
    'last_copied_at': lastCopiedAt?.millisecondsSinceEpoch,
    'expired_at': expiredAt?.millisecondsSinceEpoch,
  };

  factory ClipItem.fromMap(Map<String, Object?> m) => ClipItem(
    clipId: m['clip_id'] as int?,
    collectionId: m['collection_id'] as int?,
    title: m['title'] as String?,
    content: m['content'] as String,
    type: ClipType.values.firstWhere(
          (e) => e.name == m['content_type'],
      orElse: () => ClipType.text,
    ),
    contentHash: m['content_hash'] as String,
    sourceApp: m['source_app'] as String?,
    sourceTitle: m['source_title'] as String?,
    charCount: m['char_count'] as int,
    wordCount: m['word_count'] as int,
    isPinned: m['is_pinned'] == 1,
    isSensitive: m['is_sensitive'] == 1,
    isArchived: m['is_archived'] == 1,
    isFavorite: m['is_favorite'] == 1,
    isLocked: m['is_locked'] == 1,
    isInBin: m['is_in_bin'] == 1,
    createdAt: DateTime.fromMillisecondsSinceEpoch(m['created_at'] as int),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(m['updated_at'] as int),
    lastCopiedAt: m['last_copied_at'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(m['last_copied_at'] as int),
    expiredAt: m['expired_at'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(m['expired_at'] as int),
  );
}