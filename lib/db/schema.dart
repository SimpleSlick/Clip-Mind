/// ClipMind local SQLite schema v1.
/// BOOLEAN = INTEGER 0/1, TIMESTAMP = INTEGER epoch ms.
const scehma = <String>[
  '''
  CREATE TABLE collections (
    collection_id   INTEGER PRIMARY KEY AUTOINCREMENT,
    collection_name TEXT NOT NULL,
    description     TEXT,
    color_hex       TEXT,
    is_pinned       INTEGER NOT NULL DEFAULT 0,
    is_archived     INTEGER NOT NULL DEFAULT 0,
    is_in_bin       INTEGER NOT NULL DEFAULT 0,
    created_at      INTEGER NOT NULL,
    updated_at      INTEGER NOT NULL
  )
  ''',
  '''
  CREATE TABLE clips (
    clip_id       INTEGER PRIMARY KEY AUTOINCREMENT,
    collection_id INTEGER REFERENCES collections(collection_id)
                    ON DELETE SET NULL,
    title         TEXT,
    content       TEXT NOT NULL,
    content_type  TEXT NOT NULL DEFAULT 'text',
    content_hash  TEXT NOT NULL UNIQUE,
    source_app    TEXT,
    source_title  TEXT,
    char_count    INTEGER NOT NULL DEFAULT 0,
    word_count    INTEGER NOT NULL DEFAULT 0,
    is_pinned     INTEGER NOT NULL DEFAULT 0,
    is_sensitive  INTEGER NOT NULL DEFAULT 0,
    is_archived   INTEGER NOT NULL DEFAULT 0,
    is_favorite   INTEGER NOT NULL DEFAULT 0,
    is_locked     INTEGER NOT NULL DEFAULT 0,
    is_in_bin     INTEGER NOT NULL DEFAULT 0,
    created_at    INTEGER NOT NULL,
    updated_at    INTEGER NOT NULL,
    last_copied_at INTEGER,
    expired_at    INTEGER
  )
  ''',
  '''
  CREATE TABLE tags (
    tag_id     INTEGER PRIMARY KEY AUTOINCREMENT,
    tag_name   TEXT NOT NULL UNIQUE,
    color_hex  TEXT,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
  )
  ''',
  '''
  CREATE TABLE clip_tags (
    clip_id    INTEGER NOT NULL REFERENCES clips(clip_id)
                 ON DELETE CASCADE,
    tag_id     INTEGER NOT NULL REFERENCES tags(tag_id)
                 ON DELETE CASCADE,
    created_at INTEGER NOT NULL,
    PRIMARY KEY (clip_id, tag_id)
  )
  ''',
  '''
  CREATE TABLE collection_bin (
    collection_bin_id INTEGER PRIMARY KEY AUTOINCREMENT,
    collection_id     INTEGER NOT NULL UNIQUE
                        REFERENCES collections(collection_id)
                        ON DELETE CASCADE,
    delete_reason     TEXT,
    deleted_at        INTEGER NOT NULL,
    expires_at        INTEGER
  )
  ''',
  '''
  CREATE TABLE clip_bin (
    clip_bin_id       INTEGER PRIMARY KEY AUTOINCREMENT,
    clip_id           INTEGER NOT NULL UNIQUE
                        REFERENCES clips(clip_id)
                        ON DELETE CASCADE,
    collection_bin_id INTEGER REFERENCES collection_bin(collection_bin_id)
                        ON DELETE SET NULL,
    delete_reason     TEXT,
    deleted_at        INTEGER NOT NULL,
    expires_at        INTEGER
  )
  ''',
  // indexes: home screen queries filter/sort by these constantly
  'CREATE INDEX idx_clips_created ON clips(created_at DESC)',
  'CREATE INDEX idx_clips_collection ON clips(collection_id)',
  'CREATE INDEX idx_clips_bin ON clips(is_in_bin, is_archived)',
  'CREATE INDEX idx_clip_tags_tag ON clip_tags(tag_id)',
];