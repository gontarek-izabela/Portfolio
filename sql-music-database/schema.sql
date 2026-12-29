-- Music listening tracker: tables, index, views and trigger (SQLite)

-- TABLE FOR ARTISTS
CREATE TABLE "artists" (
    "id" INTEGER,
    "name" TEXT NOT NULL UNIQUE,
    PRIMARY KEY("id")
);

-- TABLE FOR ALBUMS
-- "fully_listened" is set to 1 by a trigger when all tracks on the album are ranked
CREATE TABLE "albums" (
    "id" INTEGER,
    "album_name" TEXT NOT NULL,
    "artist_id" INTEGER,
    "fully_listened" INTEGER DEFAULT 0,
    FOREIGN KEY("artist_id") REFERENCES "artists"("id"),
    PRIMARY KEY("id")
);

-- TABLE FOR TRACKS
-- "rank" is NULL until the track has been listened to
CREATE TABLE "tracks" (
    "id" INTEGER,
    "title" TEXT NOT NULL,
    "album_id" INTEGER,
    "artist_id" INTEGER,
    "rank" INTEGER,
    FOREIGN KEY("album_id") REFERENCES "albums"("id"),
    FOREIGN KEY("artist_id") REFERENCES "artists"("id"),
    PRIMARY KEY("id")
);

-- INDEX ON TRACKS, because users search for tracks by title
CREATE INDEX "tracks_index" ON "tracks" ("title", "rank");

-- VIEW WITH LISTENING PROGRESS FOR EACH ALBUM
CREATE VIEW "album_stats" AS
SELECT "album_name", "artists"."name" AS "artist", COUNT("rank") AS "ranked", COUNT("title") AS "tracks_nr", COUNT("title") - COUNT("rank") AS "unranked" FROM "tracks"
JOIN "albums" ON "albums"."id" = "album_id"
JOIN "artists" ON "artists"."id" = "albums"."artist_id"
GROUP BY "tracks"."album_id"
ORDER BY "ranked" DESC;

-- VIEW WITH ALBUM RATINGS, based on the average rank of their tracks
CREATE VIEW "albums_rank" AS
SELECT ROUND(AVG("rank"), 2) AS "album_rank", "album_name", "artists"."name", "fully_listened" FROM "tracks"
JOIN "albums" ON "albums"."id" = "album_id"
JOIN "artists" ON "artists"."id" = "albums"."artist_id"
GROUP BY "tracks"."album_id"
ORDER BY "fully_listened" DESC, "album_rank" DESC;

-- TRIGGER THAT SETS "fully_listened" TO 1 WHEN ALL TRACKS ON THE ALBUM ARE RANKED
CREATE TRIGGER "update_fully_listened"
AFTER UPDATE OF "rank" ON "tracks"
BEGIN
    UPDATE "albums"
    SET "fully_listened" = 1
    WHERE "id" = NEW."album_id"
    AND (SELECT COUNT(*) FROM "tracks" WHERE "album_id" = NEW."album_id" AND "rank" IS NULL) = 0;
END;
