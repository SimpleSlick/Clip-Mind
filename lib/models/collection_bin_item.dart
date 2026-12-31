class CollectionBinItem {
  final int? collectionBinId;
  final int collectionId;
  final String? deleteReason;
  final DateTime deletedAt;
  final DateTime? expiresAt;

  const CollectionBinItem({
    this.collectionBinId,
    required this.collectionId,
    this.deleteReason,
    required this.deletedAt,
    this.expiresAt,
  });

  Map<String, Object?> toMap() => {
    'collection_bin_id': collectionBinId,
    'collection_id': collectionId,
    'delete_reason': deleteReason,
    'deleted_at': deletedAt.millisecondsSinceEpoch,
    'expires_at': expiresAt?.millisecondsSinceEpoch,
  };

  factory CollectionBinItem.fromMap(Map<String, Object?> m) =>
      CollectionBinItem(
        collectionBinId: m['collection_bin_id'] as int?,
        collectionId: m['collection_id'] as int,
        deleteReason: m['delete_reason'] as String?,
        deletedAt: DateTime.fromMillisecondsSinceEpoch(m['deleted_at'] as int),
        expiresAt: m['expires_at'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(m['expires_at'] as int),
      );
}
