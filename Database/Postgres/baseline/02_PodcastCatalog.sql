-- Baseline: PodcastCatalog
-- Kilde: genereret fra den nuværende EF-model (dotnet ef dbcontext script), ikke fra de forældede migrations.
-- Køres mod en tom PodcastCatalog-database.

BEGIN;

CREATE TABLE "Category" (
    "Id" uuid NOT NULL,
    "Name" character varying(150) NOT NULL,
    "Description" text,
    CONSTRAINT "PK_Category" PRIMARY KEY ("Id")
);

CREATE TABLE "Contributor" (
    "Id" uuid NOT NULL,
    "DisplayName" character varying(250) NOT NULL,
    "FullName" character varying(250),
    "Title" character varying(150),
    "Biography" text,
    "Expertise" character varying(500),
    "ProfileUrl" character varying(500),
    CONSTRAINT "PK_Contributor" PRIMARY KEY ("Id")
);

CREATE TABLE "ContributorRole" (
    "Id" uuid NOT NULL,
    "Name" character varying(150) NOT NULL,
    "Description" text,
    CONSTRAINT "PK_ContributorRole" PRIMARY KEY ("Id")
);

CREATE TABLE "Language" (
    "Id" uuid NOT NULL,
    "Name" character varying(150) NOT NULL,
    "ISO" character varying(10) NOT NULL,
    CONSTRAINT "PK_Language" PRIMARY KEY ("Id")
);

CREATE TABLE "Tag" (
    "Id" uuid NOT NULL,
    "Name" character varying(150) NOT NULL,
    CONSTRAINT "PK_Tag" PRIMARY KEY ("Id")
);

CREATE TABLE "Podcast" (
    "Id" uuid NOT NULL,
    "Title" character varying(250) NOT NULL,
    "Description" text,
    "CategoryId" uuid NOT NULL,
    "LanguageId" uuid NOT NULL,
    CONSTRAINT "PK_Podcast" PRIMARY KEY ("Id"),
    CONSTRAINT "FK_Podcast_Category_CategoryId" FOREIGN KEY ("CategoryId") REFERENCES "Category" ("Id"),
    CONSTRAINT "FK_Podcast_Language_LanguageId" FOREIGN KEY ("LanguageId") REFERENCES "Language" ("Id")
);

CREATE TABLE "Season" (
    "Id" uuid NOT NULL,
    "Title" text,
    "SeasonNumber" integer NOT NULL,
    "ReleaseDate" date,
    "PodcastId" uuid NOT NULL,
    CONSTRAINT "PK_Season" PRIMARY KEY ("Id"),
    CONSTRAINT "FK_Season_Podcast_PodcastId" FOREIGN KEY ("PodcastId") REFERENCES "Podcast" ("Id") ON DELETE CASCADE
);

CREATE TABLE "Episode" (
    "Id" uuid NOT NULL,
    "Title" character varying(250),
    "Description" text,
    "Duration" interval,
    "AiringDate" timestamp with time zone,
    "EpisodeNumber" integer NOT NULL,
    "Status" character varying(50) NOT NULL,
    "TagId" uuid,
    "SeasonId" uuid NOT NULL,
    CONSTRAINT "PK_Episode" PRIMARY KEY ("Id"),
    CONSTRAINT "FK_Episode_Season_SeasonId" FOREIGN KEY ("SeasonId") REFERENCES "Season" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_Episode_Tag_TagId" FOREIGN KEY ("TagId") REFERENCES "Tag" ("Id")
);

CREATE TABLE "Contribution" (
    "Id" uuid NOT NULL,
    "ContributorId" uuid NOT NULL,
    "ContributorRoleId" uuid NOT NULL,
    "PodcastId" uuid,
    "EpisodeId" uuid,
    CONSTRAINT "PK_Contribution" PRIMARY KEY ("Id"),
    CONSTRAINT "FK_Contribution_ContributorRole_ContributorRoleId" FOREIGN KEY ("ContributorRoleId") REFERENCES "ContributorRole" ("Id"),
    CONSTRAINT "FK_Contribution_Contributor_ContributorId" FOREIGN KEY ("ContributorId") REFERENCES "Contributor" ("Id") ON DELETE RESTRICT,
    CONSTRAINT "FK_Contribution_Episode_EpisodeId" FOREIGN KEY ("EpisodeId") REFERENCES "Episode" ("Id"),
    CONSTRAINT "FK_Contribution_Podcast_PodcastId" FOREIGN KEY ("PodcastId") REFERENCES "Podcast" ("Id") ON DELETE CASCADE
);

CREATE INDEX "IX_Contribution_ContributorId" ON "Contribution" ("ContributorId");

CREATE INDEX "IX_Contribution_ContributorRoleId" ON "Contribution" ("ContributorRoleId");

CREATE UNIQUE INDEX "IX_Contribution_PodcastId_ContributorId_ContributorRoleId" ON "Contribution" ("PodcastId", "ContributorId", "ContributorRoleId");

CREATE UNIQUE INDEX "IX_Episode_SeasonId_EpisodeNumber" ON "Episode" ("SeasonId", "EpisodeNumber");

CREATE INDEX "IX_Episode_TagId" ON "Episode" ("TagId");

CREATE INDEX "IX_Podcast_CategoryId" ON "Podcast" ("CategoryId");

CREATE INDEX "IX_Podcast_LanguageId" ON "Podcast" ("LanguageId");

CREATE UNIQUE INDEX "IX_Season_PodcastId_SeasonNumber" ON "Season" ("PodcastId", "SeasonNumber");

-- Domæneregler håndhævet i databasen (spejler Contribution- og Episode-entiteterne)
ALTER TABLE "Contribution" ADD CONSTRAINT "CK_Contribution_PodcastXorEpisode"
    CHECK (("PodcastId" IS NULL) <> ("EpisodeId" IS NULL));

CREATE UNIQUE INDEX "IX_Contribution_EpisodeId_ContributorId_ContributorRoleId"
    ON "Contribution" ("EpisodeId", "ContributorId", "ContributorRoleId");

ALTER TABLE "Episode" ADD CONSTRAINT "CK_Episode_Status"
    CHECK ("Status" IN ('Draft', 'ReadyForQc'));

-- Rettigheder (roller fra 00_Roles.sql)
GRANT SELECT ON ALL TABLES IN SCHEMA public
    TO app_admin, app_content_creator, app_quality_controller;
GRANT INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public
    TO app_admin, app_content_creator;

-- Podcast/ContributorController tillader også "Quality controller" at oprette contributors
GRANT INSERT ON "Contributor" TO app_quality_controller;

COMMIT;
