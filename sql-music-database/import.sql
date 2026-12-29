-- Loads the sample data. Run after schema.sql, from this folder, in the sqlite3 shell.

INSERT INTO "artists" ("name")
VALUES ('Kate Bush'), ('Queen'), ('Billie Eilish');

-- LOADING CSV FILES INTO TEMPORARY TABLES
.mode csv
.import albums.csv albums_import
.import tracks.csv tracks_import

-- COPYING DATA, removing extra spaces and changing album names to upper case
INSERT INTO "albums" ("id", "album_name", "artist_id")
SELECT "album_id", upper(trim("album_name")), "artist_id" FROM "albums_import";

INSERT INTO "tracks" ("id", "title", "album_id", "artist_id")
SELECT "track_id", trim("title"), "album_id", "artist_id" FROM "tracks_import";

DROP TABLE "albums_import";
DROP TABLE "tracks_import";
