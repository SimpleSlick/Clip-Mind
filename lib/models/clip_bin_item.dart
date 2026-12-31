class ClipBinItem {
  final int? clipBinId;
  final int clipId;
  final int? collectionBinId;
  final String? deleteReason;
  final DateTime deletedAt;
  final DateTime? expiresAt;

  const ClipBinItem({
    this.clipBinId,
    required this.clipId,
    this.collectionBinId,
    this.deleteReason,
    required this.deletedAt,
    this.expiresAt,
  });

  Map<String, Object?> toMap() => {
    'clip_bin_id': clipBinId,
    'clip_id': clipId,
    'collection_bin_id': collectionBinId,
    'delete_reason': deleteReason,
    'deleted_at': deletedAt.millisecondsSinceEpoch,
    'expires_at': expiresAt?.millisecondsSinceEpoch,
  };

  factory ClipBinItem.fromMap(Map<String, Object?> m) => ClipBinItem(
    clipBinId: m['clip_bin_id'] as int?,
    clipId: m['clip_id'] as int,
    collectionBinId: m['collection_bin_id'] as int?,
    deleteReason: m['delete_reason'] as String?,
    deletedAt: DateTime.fromMillisecondsSinceEpoch(m['deleted_at'] as int),
    expiresAt: m['expires_at'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(m['expires_at'] as int),
  );
}
