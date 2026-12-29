-- Typical queries for the music listening tracker

-- LISTING THE NAMES OF ALL ALBUMS BY CHOSEN ARTIST - EXAMPLE
SELECT "album_name" FROM "albums"
WHERE "artist_id" = (
    SELECT "id" FROM "artists"
    WHERE "name" = 'Queen'
);

-- LISTING THE TRACKS FROM ALBUM CHOSEN FOR LISTENING - EXAMPLE
SELECT "id", "title", "rank" FROM "tracks"
WHERE "album_id" = (
    SELECT "id" FROM "albums"
    WHERE "album_name" = 'INNUENDO'
);

-- RANKING TRACKS - EXAMPLE
UPDATE "tracks"
SET "rank" = 5
WHERE "title" = 'Delilah';

-- SEARCHING FOR ALBUM WITH UNRANKED TRACKS
SELECT * FROM "album_stats"
WHERE "unranked" > 0
LIMIT 5;

-- GETTING THE LIST OF ALBUMS NOT FULLY LISTENED TO
SELECT "album_name" FROM "albums"
WHERE "fully_listened" = 0
AND "artist_id" = (
    SELECT "id" FROM "artists"
    WHERE "name" = 'Queen'
);

-- USING VIEWS
SELECT * FROM "albums_rank";
SELECT * FROM "album_stats";
