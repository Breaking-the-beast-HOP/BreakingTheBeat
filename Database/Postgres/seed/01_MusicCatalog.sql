-- Seed: MusicCatalog
-- Fiktive testdata: 15 contributors, 5 labels, 12 releases (én dobbelt-LP) med ca. 110 tracks.
-- ID'er er deterministiske: md5('<type>:<nøgle>')::uuid, så de er ens ved hver genopbygning.
-- Releases med status ReadyForQc får en ubehandlet OutboxMessage, som OutboxWorker sender videre til QC.

BEGIN;

-- Referencedata -------------------------------------------------------------

INSERT INTO "Country" ("Id", "Name", "ISO")
SELECT md5('country:' || iso)::uuid, name, iso
FROM (VALUES
    ('DK', 'Danmark'), ('SE', 'Sverige'), ('NO', 'Norge'), ('FI', 'Finland'), ('IS', 'Island'),
    ('DE', 'Tyskland'), ('NL', 'Holland'), ('FR', 'Frankrig'), ('GB', 'Storbritannien'), ('US', 'USA')
) AS c (iso, name);

INSERT INTO "Language" ("Id", "Name", "ISO")
SELECT md5('language:' || iso)::uuid, name, iso
FROM (VALUES
    ('da', 'Dansk'), ('en', 'Engelsk'), ('sv', 'Svensk'), ('no', 'Norsk'),
    ('de', 'Tysk'), ('fr', 'Fransk'), ('es', 'Spansk'), ('is', 'Islandsk')
) AS l (iso, name);

INSERT INTO "Genre" ("Id", "Name")
SELECT md5('genre:' || key)::uuid, name
FROM (VALUES
    ('pop', 'Pop'), ('rock', 'Rock'), ('hiphop', 'Hip-hop'), ('electronic', 'Elektronisk'),
    ('jazz', 'Jazz'), ('folk', 'Folk'), ('indie', 'Indie'), ('classical', 'Klassisk'),
    ('rnb', 'R&B'), ('metal', 'Metal')
) AS g (key, name);

INSERT INTO "ContributorRole" ("Id", "Name")
SELECT md5('role:' || name)::uuid, name
FROM (VALUES
    ('Main Artist'), ('Featured Artist'), ('Producer'), ('Composer'),
    ('Lyricist'), ('Mixing Engineer'), ('Mastering Engineer')
) AS r (name);

-- Contributors og labels -----------------------------------------------------

INSERT INTO "Contributor" ("Id", "LegalName", "DisplayName")
SELECT md5('contributor:' || key)::uuid, legal_name, display_name
FROM (VALUES
    ('freja',      'Freja Holm Andersen',       'Freja Holm'),
    ('kasper',     'Kasper Lind',               'KAS'),
    ('nordlys',    'Nordlys I/S',               'Nordlys'),
    ('mira',       'Mira Sørensen',             'Mira S'),
    ('jonas',      'Jonas Bech Nielsen',        'Jonas Bech'),
    ('aurora',     'Aurora Lindqvist',          'Aurora Lind'),
    ('harbor',     'The Harbor Collective ApS', 'The Harbor'),
    ('emil',       'Emil Dahl',                 'Dahl'),
    ('sofie',      'Sofie Krogh',               'Sofie Krogh'),
    ('noah',       'Noah Berg',                 'N.B.'),
    ('ida',        'Ida Vestergaard',           'Ida V'),
    ('lukas',      'Lukas Hansen',              'Lukas Hansen'),
    ('maja',       'Maja Friis',                'Maja Friis'),
    ('oliver',     'Oliver Kjær',               'OK Beats'),
    ('clara',      'Clara Møller',              'Clara Møller')
) AS c (key, legal_name, display_name);

INSERT INTO "Label" (
    "Id", "Name", "LabelCode", "Website", "CountryId", "PrimaryLanguageId",
    "ContactPerson_FullName", "ContactPerson_Email", "ContactPerson_PhoneNumber",
    "ContactPerson_Role", "ContactPerson_PreferredLanguageId")
SELECT md5('label:' || code)::uuid, name, code, website,
       md5('country:' || country)::uuid, md5('language:' || lang)::uuid,
       contact, email, phone, contact_role, md5('language:' || lang)::uuid
FROM (VALUES
    ('NPR', 'Nordic Pulse Records', 'https://nordicpulse.example', 'DK', 'da', 'Anne Kirk',     'anne@nordicpulse.example', '+45 00 00 00 01', 'A&R'),
    ('HSD', 'Harbor Sound',         'https://harborsound.example', 'DK', 'en', 'Mads Vang',     'mads@harborsound.example', '+45 00 00 00 02', 'Label Manager'),
    ('FJM', 'Fjeld Music',          'https://fjeldmusic.example',  'NO', 'no', 'Ingrid Haug',   'ingrid@fjeldmusic.example', '+47 00 00 00 03', 'A&R'),
    ('SKY', 'Skyline Audio',        'https://skyline.example',     'GB', 'en', 'Tom Ashby',     'tom@skyline.example',       '+44 0000 000004', 'Product Manager'),
    ('VVG', 'Vinyl Vägen',          'https://vinylvagen.example',  'SE', 'sv', 'Elin Ström',    'elin@vinylvagen.example',   '+46 00 000 05',   'Label Manager')
) AS l (code, name, website, country, lang, contact, email, phone, contact_role);

-- Releases -------------------------------------------------------------------

CREATE TEMP TABLE seed_release ON COMMIT DROP AS
SELECT * FROM (VALUES
    -- nøgle, titel,                 kunstner, producer, featured, genre,        sprog, udgivelse,     status,        volumes, tracks pr. volume
    ('r01', 'Midnatssol',            'freja',  'lukas',  'kasper', 'pop',        'da', '2024-03-15', 'Approved',    1, 10),
    ('r02', 'Neon Harbor',           'harbor', 'oliver', NULL,     'electronic', 'en', '2024-05-03', 'Distributed', 1,  8),
    ('r03', 'Byens Lys',             'kasper', 'oliver', 'mira',   'hiphop',     'da', '2024-09-20', 'Approved',    1, 12),
    ('r04', 'Northern Lines',        'aurora', 'maja',   NULL,     'indie',      'en', '2025-01-17', 'Approved',    1,  9),
    ('r05', 'Stille Vand',           'nordlys','lukas',  NULL,     'folk',       'da', '2025-04-11', 'Rejected',    1,  7),
    ('r06', 'Gold & Gravel',         'jonas',  'maja',   'sofie',  'rock',       'en', '2025-06-06', 'ReadyForQc',  2,  8),
    ('r07', 'Efterår',               'mira',   'lukas',  NULL,     'pop',        'da', '2025-10-03', 'ReadyForQc',  1, 10),
    ('r08', 'Signal',                'noah',   'oliver', 'ida',    'electronic', 'en', '2025-11-14', 'ReadyForQc',  1,  6),
    ('r09', 'Fjorden',               'sofie',  'maja',   NULL,     'jazz',       'da', '2026-02-20', 'Draft',       1,  8),
    ('r10', 'Concrete Dreams',       'emil',   'oliver', 'noah',   'hiphop',     'en', '2026-03-27', 'Draft',       1, 11),
    ('r11', 'Vinterhjerte',          'ida',    'lukas',  'freja',  'pop',        'da', '2026-11-20', 'Draft',       1,  9),
    ('r12', 'Blue Hour Sessions',    'aurora', 'maja',   NULL,     'jazz',       'en', NULL,         'Draft',       1,  6)
) AS r (key, title, artist, producer, featured, genre, lang, release_date, status, volumes, tracks);

INSERT INTO "Release" ("Id", "Title", "Version", "EAN", "ReleaseDate", "Status", "GenreId", "MetadataLanguageId")
SELECT md5('release:' || key)::uuid,
       title,
       NULL,
       '57' || lpad(substring(key from 2), 11, '0'),
       release_date::timestamp,
       status,
       md5('genre:' || genre)::uuid,
       md5('language:' || lang)::uuid
FROM seed_release;

INSERT INTO "ReleaseVolume" ("Id", "ReleaseId", "VolumeNumber")
SELECT md5('volume:' || r.key || ':' || v)::uuid, md5('release:' || r.key)::uuid, v
FROM seed_release r
CROSS JOIN LATERAL generate_series(1, r.volumes) AS v;

-- Tracks: titler sammensættes af to ordlister ud fra en hash af nøglen, så de er stabile
CREATE TEMP TABLE seed_track ON COMMIT DROP AS
SELECT r.key AS release_key, v, t,
       r.key || ':' || v || ':' || t AS track_key,
       row_number() OVER (ORDER BY r.key, v, t) AS n,
       r.artist, r.producer, r.featured, r.genre, r.lang
FROM seed_release r
CROSS JOIN LATERAL generate_series(1, r.volumes) AS v
CROSS JOIN LATERAL generate_series(1, r.tracks) AS t;

INSERT INTO "Track" ("Id", "Title", "Version", "ISRC", "DurationSeconds", "GenreId", "MetadataLanguageId", "AudioLanguageId")
SELECT md5('track:' || track_key)::uuid,
       (ARRAY['Midnight', 'Golden', 'Electric', 'Silent', 'Wild', 'Broken', 'Northern', 'Summer',
              'Paper', 'Velvet', 'Hollow', 'Neon', 'Distant', 'Burning', 'Quiet', 'Crystal'])
           [1 + get_byte(decode(md5(track_key), 'hex'), 0) % 16]
       || ' ' ||
       (ARRAY['Harbor', 'Echoes', 'Skyline', 'Rain', 'Hearts', 'Roads', 'Lights', 'Waves',
              'Fields', 'Mirrors', 'Fire', 'Ghosts', 'Rivers', 'Stars', 'Streets', 'Dreams'])
           [1 + get_byte(decode(md5(track_key), 'hex'), 1) % 16],
       NULL,
       'DKBTB' || '26' || lpad(n::text, 5, '0'),
       150 + get_byte(decode(md5(track_key), 'hex'), 2) % 180,
       md5('genre:' || genre)::uuid,
       md5('language:' || lang)::uuid,
       md5('language:' || lang)::uuid
FROM seed_track;

INSERT INTO "VolumeTrack" ("Id", "ReleaseVolumeId", "TrackId", "TrackNumber")
SELECT md5('volumetrack:' || track_key)::uuid,
       md5('volume:' || release_key || ':' || v)::uuid,
       md5('track:' || track_key)::uuid,
       t
FROM seed_track;

-- Contributions --------------------------------------------------------------

-- Release-niveau: hovedkunstner
INSERT INTO "Contribution" ("Id", "ContributorId", "ContributorRoleId", "ReleaseId")
SELECT md5('contribution:release:' || key)::uuid,
       md5('contributor:' || artist)::uuid,
       md5('role:Main Artist')::uuid,
       md5('release:' || key)::uuid
FROM seed_release;

-- Track-niveau: hovedkunstner, komponist (= kunstneren), producer og evt. featured artist på track 2
INSERT INTO "Contribution" ("Id", "ContributorId", "ContributorRoleId", "TrackId")
SELECT md5('contribution:track:' || track_key || ':' || role)::uuid,
       md5('contributor:' || contributor)::uuid,
       md5('role:' || role)::uuid,
       md5('track:' || track_key)::uuid
FROM (
    SELECT track_key, artist AS contributor, 'Main Artist' AS role FROM seed_track
    UNION ALL
    SELECT track_key, artist, 'Composer' FROM seed_track
    UNION ALL
    SELECT track_key, producer, 'Producer' FROM seed_track
    UNION ALL
    SELECT track_key, featured, 'Featured Artist' FROM seed_track WHERE featured IS NOT NULL AND v = 1 AND t = 2
) AS c;

-- Outbox ---------------------------------------------------------------------

-- Samme payload som CreateReleaseHandler skriver, så OutboxWorker sender dem til QC
INSERT INTO "OutboxMessage" ("Id", "OccurredOnUtc", "Type", "Payload", "ProcessedOnUtc", "Error")
SELECT md5('outbox:' || key)::uuid,
       now(),
       'ReleaseSubmittedToQc',
       jsonb_build_object(
           'ReleaseId', md5('release:' || key)::uuid,
           'Title', title,
           'Version', NULL,
           'EAN', '57' || lpad(substring(key from 2), 11, '0')),
       NULL,
       NULL
FROM seed_release
WHERE status = 'ReadyForQc';

COMMIT;
