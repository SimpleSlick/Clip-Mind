import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../db/app_database.dart';
import '../models/clip_item.dart';

class ClipRepository {
  ClipRepository._();
  static final instance = ClipRepository._();

  Future<ClipItem> insertCapture({
    required String content,
    required ClipType type,
    String? sourceApp,
    String? sourceTitle
  }) async {
    final db = await AppDatabase.instance.db;
    final now = DateTime.now();
    final hash = sha256.convert(utf8.encode(content)).toString();

    final existing = await db.query(
      'clips',
      where: 'content_hash = ?',
      /*
       helpful in finding the content via hash
       instead of comparing entire content hash works more faster
       query -> select * from clips where content_hash = "a2hb1" limit 1
       */
      whereArgs: [hash],
      limit: 1
    );

    if (existing.isNotEmpty) {
      await db.update(
        'clips',
        {'last_copied_at': now.millisecondsSinceEpoch, 'is_in_bin': 0},
        where: 'clip_id = ?',
        whereArgs: [existing.first['clip_id']],
      );
      return ClipItem.fromMap({
        ...existing.first,
        'last_copied_at': now.millisecondsSinceEpoch,
        'is_in_bin': 0,
      });
    }

    final item = ClipItem(
      content: content,
      type: type,
      contentHash: hash,
      sourceApp: sourceApp,
      sourceTitle: sourceTitle,
      charCount: content.length,
      wordCount: content.trim().isEmpty ? 0 : content.trim().split(RegExp(r'\s+')).length,
      createdAt: now,
      updatedAt: now,
      lastCopiedAt: now
    );

    final id = await db.insert('clips', item.toMap());
    return ClipItem.fromMap({...item.toMap(), 'clip_id': id});
  }
}