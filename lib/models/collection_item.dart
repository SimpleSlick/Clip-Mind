class CollectionItem {
  final int? collectionId;
  final String collectionName;
  final String? description;
  final String? colorHex;
  final bool isPinned;
  final bool isArchived;
  final bool isInBin;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CollectionItem({
    this.collectionId,
    required this.collectionName,
    this.description,
    this.colorHex,
    this.isPinned = false,
    this.isInBin = false,
    this.isArchived = false,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, Object?> toMap() => {
    'collection_id': collectionId,
    'collection_name': collectionName,
    'description': description,
    'color_hex': colorHex,
    'isPinned': isPinned ? 1 : 0,
    'isArchived': isArchived ? 1 : 0,
    'isInBin': isInBin ? 1 : 0,
    'created_at': createdAt.millisecondsSinceEpoch,
    'updated_at': createdAt.millisecondsSinceEpoch,
  };

  factory CollectionItem.fromMap(Map<String, Object?> m) => CollectionItem(
    collectionId: m['collection_id'] as int?,
    collectionName: m['collection_name'] as String,
    description: m['description'] as String?,
    colorHex: m['color_hex'] as String?,
    isPinned: m['is_pinned'] == 1,
    isArchived: m['is_archived'] == 1,
    isInBin: m['is_in_bin'] == 1,
    createdAt: DateTime.fromMillisecondsSinceEpoch(m['created_at'] as int),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(m['updated_at'] as int),
  );
}
