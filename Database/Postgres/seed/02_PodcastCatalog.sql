-- Seed: PodcastCatalog
-- Fiktive testdata: 12 podcasts med 1-3 sæsoner og 4-8 afsnit pr. sæson (129 afsnit).
-- Værter (main cast) er contributors både på podcasten og på hvert afsnit; gæster kun på afsnit.
-- ID'er er deterministiske: md5('<type>:<nøgle>')::uuid.

BEGIN;

-- Referencedata -------------------------------------------------------------

INSERT INTO "Category" ("Id", "Name", "Description")
SELECT md5('category:' || name)::uuid, name, description
FROM (VALUES
    ('Samfund',    'Politik, debat og aktuelle emner'),
    ('Kultur',     'Film, litteratur, musik og kunst'),
    ('Sport',      'Analyser, interviews og kampoptakt'),
    ('Teknologi',  'Software, gadgets og digital udvikling'),
    ('Historie',   'Fortællinger fra fortiden'),
    ('Comedy',     'Humor og satire'),
    ('Sundhed',    'Krop, sind og trivsel'),
    ('Erhverv',    'Ledelse, iværksætteri og økonomi')
) AS c (name, description);

INSERT INTO "Language" ("Id", "Name", "ISO")
SELECT md5('language:' || iso)::uuid, name, iso
FROM (VALUES ('da', 'Dansk'), ('en', 'Engelsk'), ('sv', 'Svensk'), ('no', 'Norsk'), ('de', 'Tysk')) AS l (iso, name);

INSERT INTO "Tag" ("Id", "Name")
SELECT md5('tag:' || name)::uuid, name
FROM (VALUES ('Interview'), ('Debat'), ('Q&A'), ('Live'), ('Bonus'), ('Trailer'), ('Gæsteafsnit'), ('Dybdegående')) AS t (name);

INSERT INTO "ContributorRole" ("Id", "Name", "Description")
SELECT md5('role:' || name)::uuid, name, description
FROM (VALUES
    ('Host',     'Fast vært'),
    ('Co-host',  'Medvært'),
    ('Guest',    'Gæst i et afsnit'),
    ('Producer', 'Producer'),
    ('Editor',   'Klipper')
) AS r (name, description);

-- Contributors ---------------------------------------------------------------

INSERT INTO "Contributor" ("Id", "DisplayName", "FullName", "Title", "Biography", "Expertise")
SELECT md5('contributor:' || key)::uuid, display_name, full_name, title, NULL, expertise
FROM (VALUES
    -- værter og producere
    ('anna',    'Anna Bak',        'Anna Marie Bak',     'Journalist',        'Samfund og politik'),
    ('mikkel',  'Mikkel Ravn',     'Mikkel Ravn',        'Komiker',           'Satire'),
    ('laura',   'Laura Skov',      'Laura Skov Jensen',  'Tech-journalist',   'Software og AI'),
    ('peter_h', 'Peter Holt',      'Peter Holt',         'Historiker',        'Danmarkshistorie'),
    ('sara',    'Sara Winther',    'Sara Winther',       'Sportsjournalist',  'Fodbold'),
    ('david',   'David Moe',       'David Moe',          'Psykolog',          'Trivsel'),
    ('nina',    'Nina Lund',       'Nina Lund',          'Kulturredaktør',    'Litteratur og film'),
    ('tobias',  'Tobias Eng',      'Tobias Eng',         'Iværksætter',       'Startups'),
    ('julie',   'Julie Aagaard',   'Julie Aagaard',      'Vært',              'Samfund'),
    ('emma',    'Emma Hviid',      'Emma Hviid',         'Producer',          'Lyd og produktion'),
    ('frederik','Frederik Lau',    'Frederik Lau',       'Producer',          'Klipning'),
    -- gæster
    ('g01',     'Karen Brink',     'Karen Brink',        'Professor',         'Økonomi'),
    ('g02',     'Ali Hassan',      'Ali Hassan',         'Udvikler',          'Cloud'),
    ('g03',     'Signe Bloch',     'Signe Bloch',        'Forfatter',         'Romaner'),
    ('g04',     'Henrik Juul',     'Henrik Juul',        'Træner',            'Fodbold'),
    ('g05',     'Maria Ek',        'Maria Ek',           'Læge',              'Søvn'),
    ('g06',     'Jens Krog',       'Jens Krog',          'Arkæolog',          'Vikingetiden'),
    ('g07',     'Lea Thorsen',     'Lea Thorsen',        'CEO',               'Ledelse'),
    ('g08',     'Omar Said',       'Omar Said',          'Stand-up',          'Comedy')
) AS c (key, display_name, full_name, title, expertise);

-- Podcasts, sæsoner og afsnit -----------------------------------------------

CREATE TEMP TABLE seed_podcast ON COMMIT DROP AS
SELECT * FROM (VALUES
    -- nøgle, titel,                    kategori,    sprog, vært,      medvært,  producer,   sæsoner, afsnit pr. sæson, første udgivelse
    ('p01', 'Ugens Debat',              'Samfund',   'da', 'anna',     'julie',  'emma',     3, 6, '2024-01-08'),
    ('p02', 'Sort Humor',               'Comedy',    'da', 'mikkel',   NULL,     'frederik', 2, 8, '2024-02-05'),
    ('p03', 'Kode & Kaffe',             'Teknologi', 'da', 'laura',    'tobias', 'emma',     3, 5, '2024-03-04'),
    ('p04', 'Danmark Før Os',           'Historie',  'da', 'peter_h',  NULL,     'frederik', 2, 6, '2024-04-01'),
    ('p05', 'Offside',                  'Sport',     'da', 'sara',     NULL,     'emma',     2, 8, '2024-08-12'),
    ('p06', 'Sindets Rum',              'Sundhed',   'da', 'david',    'nina',   'frederik', 1, 8, '2025-01-06'),
    ('p07', 'Bogklubben',               'Kultur',    'da', 'nina',     NULL,     'emma',     2, 5, '2025-02-03'),
    ('p08', 'Founders Talk',            'Erhverv',   'en', 'tobias',   NULL,     'frederik', 2, 6, '2025-03-03'),
    ('p09', 'Nordic Tech Weekly',       'Teknologi', 'en', 'laura',    NULL,     'emma',     1, 8, '2025-05-05'),
    ('p10', 'Vikingernes Verden',       'Historie',  'da', 'peter_h',  'nina',   'frederik', 1, 6, '2025-09-01'),
    ('p11', 'Efter Kampen',             'Sport',     'da', 'sara',     'mikkel', 'emma',     1, 4, '2026-08-17'),
    ('p12', 'Stille Stunder',           'Sundhed',   'sv', 'david',    NULL,     'frederik', 1, 4, '2026-10-05')
) AS p (key, title, category, lang, host, cohost, producer, seasons, episodes, first_release);

INSERT INTO "Podcast" ("Id", "Title", "Description", "CategoryId", "LanguageId")
SELECT md5('podcast:' || key)::uuid,
       title,
       'En podcast i kategorien ' || lower(category) || '.',
       md5('category:' || category)::uuid,
       md5('language:' || lang)::uuid
FROM seed_podcast;

-- Sæsoner udkommer med et halvt års mellemrum
INSERT INTO "Season" ("Id", "Title", "SeasonNumber", "ReleaseDate", "PodcastId")
SELECT md5('season:' || p.key || ':' || s)::uuid,
       'Sæson ' || s,
       s,
       (p.first_release::date + (s - 1) * interval '6 months')::date,
       md5('podcast:' || p.key)::uuid
FROM seed_podcast p
CROSS JOIN LATERAL generate_series(1, p.seasons) AS s;

CREATE TEMP TABLE seed_episode ON COMMIT DROP AS
SELECT p.key AS podcast_key, s, e,
       p.key || ':' || s || ':' || e AS episode_key,
       p.lang, p.host, p.cohost, p.seasons,
       (p.first_release::date + (s - 1) * interval '6 months' + (e - 1) * interval '7 days') AS airing
FROM seed_podcast p
CROSS JOIN LATERAL generate_series(1, p.seasons) AS s
CROSS JOIN LATERAL generate_series(1, p.episodes) AS e;

-- Afsnit: emne vælges ud fra en hash af nøglen. De to sidste afsnit i nyeste sæson er kladder.
INSERT INTO "Episode" ("Id", "Title", "Description", "Duration", "AiringDate", "EpisodeNumber", "Status", "TagId", "SeasonId")
SELECT md5('episode:' || episode_key)::uuid,
       CASE WHEN lang = 'en' THEN 'Episode ' ELSE 'Afsnit ' END || e || ': ' ||
       (ARRAY['Begyndelsen', 'Vendepunktet', 'Bag kulisserne', 'Store spørgsmål', 'Lytternes valg',
              'Et nyt perspektiv', 'Krisen', 'Fremtiden', 'Myter og fakta', 'Sæsonfinale'])
           [1 + get_byte(decode(md5(episode_key), 'hex'), 0) % 10],
       NULL,
       make_interval(mins => 25 + get_byte(decode(md5(episode_key), 'hex'), 1) % 50),
       airing AT TIME ZONE 'Europe/Copenhagen',
       e,
       CASE WHEN s = seasons AND e > (SELECT max(e2.e) FROM seed_episode e2
                                      WHERE e2.podcast_key = seed_episode.podcast_key AND e2.s = seed_episode.s) - 2
            THEN 'Draft' ELSE 'ReadyForQc' END,
       CASE WHEN get_byte(decode(md5(episode_key), 'hex'), 2) % 3 = 0 THEN NULL
            ELSE md5('tag:' || (ARRAY['Interview', 'Debat', 'Q&A', 'Live', 'Bonus', 'Gæsteafsnit', 'Dybdegående'])
                     [1 + get_byte(decode(md5(episode_key), 'hex'), 3) % 7])::uuid END,
       md5('season:' || podcast_key || ':' || s)::uuid
FROM seed_episode;

-- Contributions --------------------------------------------------------------

-- Podcast-niveau: vært, evt. medvært og producer (main cast)
INSERT INTO "Contribution" ("Id", "ContributorId", "ContributorRoleId", "PodcastId")
SELECT md5('contribution:podcast:' || key || ':' || role)::uuid,
       md5('contributor:' || contributor)::uuid,
       md5('role:' || role)::uuid,
       md5('podcast:' || key)::uuid
FROM (
    SELECT key, host AS contributor, 'Host' AS role FROM seed_podcast
    UNION ALL
    SELECT key, cohost, 'Co-host' FROM seed_podcast WHERE cohost IS NOT NULL
    UNION ALL
    SELECT key, producer, 'Producer' FROM seed_podcast
) AS c;

-- Afsnits-niveau: værterne igen, plus en gæst i to ud af tre afsnit
INSERT INTO "Contribution" ("Id", "ContributorId", "ContributorRoleId", "EpisodeId")
SELECT md5('contribution:episode:' || episode_key || ':' || role)::uuid,
       md5('contributor:' || contributor)::uuid,
       md5('role:' || role)::uuid,
       md5('episode:' || episode_key)::uuid
FROM (
    SELECT episode_key, host AS contributor, 'Host' AS role FROM seed_episode
    UNION ALL
    SELECT episode_key, cohost, 'Co-host' FROM seed_episode WHERE cohost IS NOT NULL
    UNION ALL
    SELECT episode_key,
           'g0' || (1 + get_byte(decode(md5(episode_key), 'hex'), 4) % 8),
           'Guest'
    FROM seed_episode
    WHERE e % 3 <> 0
) AS c;

COMMIT;
