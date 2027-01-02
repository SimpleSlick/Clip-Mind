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
    final expiredAt = now.add(const Duration(days: 3));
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
        whereArgs: [existing.first['clip_id']],   // retrieves clip_id from the table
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
      lastCopiedAt: now,
      expiredAt: expiredAt
    );

    final id = await db.insert('clips', item.toMap());
    return ClipItem.fromMap({...item.toMap(), 'clip_id': id});
  }

  Future<ClipItem> updateClip({
    required int clipId,
    required String content,
    required ClipType type,
    String? title
  }) async {
    final db = await AppDatabase.instance.db;
    final now = DateTime.now();
    final hash = sha256.convert(utf8.encode(content)).toString();

    // edited content might be a match for another content present
    final clash = await db.query(
      'clips',
      where: 'content_hash = ? AND clip_id != ?',
      whereArgs: [hash, clipId],
      limit: 1
    );
    if(clash.isNotEmpty){
      throw StateError('Another clip already has this exact content');
    }

    await db.update(
      'clips',
      {
        'title': title,
        'content': content,
        'content_type': type.name,
        'content_hash': hash,
        'char_count': content.length,
        'word_count': content.trim().isEmpty
          ? 0
          : content.trim().split(RegExp(r'\s+')).length,
        'updated_at': now.microsecondsSinceEpoch
      },
      where: 'clip_id = ?',
      whereArgs: [clipId],
    );

    final rows = await db.query(
      'clips',
      where: 'clip_id = ?',
      whereArgs: [clipId],
      limit: 1
    );
    return ClipItem.fromMap(rows.first);
  }
}