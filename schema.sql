-- Column names match the old Appwrite attributes.
CREATE TABLE IF NOT EXISTS meme (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  originalImageUrl TEXT NOT NULL,
  detailUrl TEXT NOT NULL UNIQUE,
  source TEXT,
  imageWidth INTEGER,
  imageHeight INTEGER,
  needRotate INTEGER, -- 0 or 1
  crawledAt TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS trending_meme (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  originalImageUrl TEXT NOT NULL,
  detailUrl TEXT NOT NULL UNIQUE,
  source TEXT,
  imageWidth INTEGER,
  imageHeight INTEGER,
  needRotate INTEGER, -- 0 or 1
  crawledAt TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS trending_meme_crawledAt ON trending_meme (crawledAt);
