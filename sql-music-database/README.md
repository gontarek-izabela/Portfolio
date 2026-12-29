# Music listening tracker (SQL)

A SQLite database that helps a music fan listen to whole albums again: it shows which albums and tracks are still waiting, lets you rank each track and turns those ranks into album ratings.

This is my final project for [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) (HarvardX, 2025). I came up with the idea, designed the schema and wrote the queries.

## Why

Streaming gives access to all the music in the world at once, and listening to complete albums is getting rare. I wanted a simple way to know which albums by my favourite artists I have really heard, and which songs on them I love.

## Database design

```mermaid
erDiagram
    ARTISTS ||--o{ ALBUMS : records
    ARTISTS ||--o{ TRACKS : creates
    ALBUMS ||--o{ TRACKS : contains
    ARTISTS {
        INTEGER id PK
        TEXT name "unique"
    }
    ALBUMS {
        INTEGER id PK
        TEXT album_name
        INTEGER artist_id FK
        INTEGER fully_listened "0 or 1"
    }
    TRACKS {
        INTEGER id PK
        TEXT title
        INTEGER album_id FK
        INTEGER artist_id FK
        INTEGER rank "empty until listened"
    }
```

| Element | What it does |
|---|---|
| `album_stats` (view) | Shows how many tracks on each album are ranked and how many are left |
| `albums_rank` (view) | Calculates an album rating as the average rank of its tracks |
| `update_fully_listened` (trigger) | Marks an album as fully listened once all its tracks are ranked |
| `tracks_index` (index) | Speeds up searching for a track by title |

Ranks: 1 = listened, no emotions, 5 = liked, 9 = loved, 10 = genius.

The sample data covers 3 artists (Kate Bush, Queen and Billie Eilish), 59 albums and 1,138 track entries.

## Example

Which albums have I made the most progress on?

```sql
SELECT * FROM "album_stats" LIMIT 3;
```

| album_name | artist | ranked | tracks_nr | unranked |
|---|---|---|---|---|
| INNUENDO | Queen | 17 | 17 | 0 |
| A NIGHT AT THE OPERA | Queen | 12 | 15 | 3 |
| CLASSIC QUEEN | Queen | 5 | 17 | 12 |

More examples are in [queries.sql](queries.sql).

## How to run it

You need [SQLite](https://sqlite.org/download.html). To explore the ready database with my ranks:

```
sqlite3 my_music.db
```

To build an empty tracker from scratch, without any ranks:

```
sqlite3 new_music.db ".read schema.sql" ".read import.sql"
```

## Files

- [schema.sql](schema.sql): tables, index, views and trigger
- [import.sql](import.sql): loads and cleans the CSV data
- [queries.sql](queries.sql): typical queries
- `my_music.db`: ready database with my ranks
- `albums.csv`, `tracks.csv`: source data

## Limitations and next steps

- The same song on several albums is stored as several rows. Ranking by title updates all of them, which is handy for compilations, but a separate table linking albums and tracks would be a cleaner design.
- Versions with a different title, such as remixes, are ranked separately.
- If a rank is removed, the album stays marked as fully listened.
- Planned: artist ratings based on album ratings.
