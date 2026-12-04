-- Baseline: MusicCatalog
-- Kilde: genereret fra den nuværende EF-model (dotnet ef dbcontext script). Databasen var database-first,
-- så den oprindelige DB kan have haft regler, som ikke fremgår af modellen.
-- Køres mod en tom MusicCatalog-database.

BEGIN;

CREATE TABLE "Contributor" (
    "Id" uuid NOT NULL,
    "LegalName" character varying(100) NOT NULL,
    "DisplayName" character varying(100) NOT NULL,
    "IPI" text,
    "ISNI" text,
    CONSTRAINT "PK_Contributor" PRIMARY KEY ("Id")
);

CREATE TABLE "ContributorRole" (
    "Id" uuid NOT NULL,
    "Name" character varying(100) NOT NULL,
    CONSTRAINT "PK_ContributorRole" PRIMARY KEY ("Id")
);

CREATE TABLE "Country" (
    "Id" uuid NOT NULL,
    "Name" character varying(100) NOT NULL,
    "ISO" character varying(10) NOT NULL,
    CONSTRAINT "PK_Country" PRIMARY KEY ("Id")
);

CREATE TABLE "Genre" (
    "Id" uuid NOT NULL,
    "Name" character varying(100) NOT NULL,
    CONSTRAINT "PK_Genre" PRIMARY KEY ("Id")
);

CREATE TABLE "Language" (
    "Id" uuid NOT NULL,
    "Name" character varying(100) NOT NULL,
    "ISO" character varying(10) NOT NULL,
    CONSTRAINT "PK_Language" PRIMARY KEY ("Id")
);

CREATE TABLE "OutboxMessage" (
    "Id" uuid NOT NULL,
    "OccurredOnUtc" timestamp with time zone NOT NULL,
    "Type" character varying(200) NOT NULL,
    "Payload" jsonb NOT NULL,
    "ProcessedOnUtc" timestamp with time zone,
    "Error" character varying(4000),
    CONSTRAINT "PK_OutboxMessage" PRIMARY KEY ("Id")
);

CREATE TABLE "Label" (
    "Id" uuid NOT NULL,
    "Name" character varying(200) NOT NULL,
    "LabelCode" character varying(100) NOT NULL,
    "Website" text,
    "InstagramUrl" text,
    "TikTokUrl" text,
    "YouTubeUrl" text,
    "FacebookUrl" text,
    "CountryId" uuid NOT NULL,
    "PrimaryLanguageId" uuid,
    "LogoUrl" text,
    "ContactPerson_FullName" character varying(200),
    "ContactPerson_Email" character varying(200),
    "ContactPerson_PhoneNumber" character varying(50),
    "ContactPerson_Role" character varying(200),
    "ContactPerson_PreferredLanguageId" uuid,
    CONSTRAINT "PK_Label" PRIMARY KEY ("Id"),
    CONSTRAINT "FK_Label_Country_CountryId" FOREIGN KEY ("CountryId") REFERENCES "Country" ("Id") ON DELETE RESTRICT,
    CONSTRAINT "FK_Label_Language_ContactPerson_PreferredLanguageId" FOREIGN KEY ("ContactPerson_PreferredLanguageId") REFERENCES "Language" ("Id") ON DELETE RESTRICT,
    CONSTRAINT "FK_Label_Language_PrimaryLanguageId" FOREIGN KEY ("PrimaryLanguageId") REFERENCES "Language" ("Id") ON DELETE RESTRICT
);

CREATE TABLE "Release" (
    "Id" uuid NOT NULL,
    "Title" character varying(200) NOT NULL,
    "Version" character varying(100),
    "EAN" character varying(50),
    "ReleaseDate" timestamp without time zone,
    "Status" character varying(50) NOT NULL,
    "GenreId" uuid NOT NULL,
    "MetadataLanguageId" uuid NOT NULL,
    CONSTRAINT "PK_Release" PRIMARY KEY ("Id"),
    CONSTRAINT "FK_Release_Genre_GenreId" FOREIGN KEY ("GenreId") REFERENCES "Genre" ("Id") ON DELETE RESTRICT,
    CONSTRAINT "FK_Release_Language_MetadataLanguageId" FOREIGN KEY ("MetadataLanguageId") REFERENCES "Language" ("Id") ON DELETE RESTRICT
);

CREATE TABLE "Track" (
    "Id" uuid NOT NULL,
    "Title" character varying(200) NOT NULL,
    "Version" character varying(200),
    "ISRC" character varying(50) NOT NULL,
    "DurationSeconds" integer NOT NULL,
    "GenreId" uuid NOT NULL,
    "MetadataLanguageId" uuid NOT NULL,
    "AudioLanguageId" uuid NOT NULL,
    CONSTRAINT "PK_Track" PRIMARY KEY ("Id"),
    CONSTRAINT "FK_Track_Genre_GenreId" FOREIGN KEY ("GenreId") REFERENCES "Genre" ("Id") ON DELETE RESTRICT,
    CONSTRAINT "FK_Track_Language_AudioLanguageId" FOREIGN KEY ("AudioLanguageId") REFERENCES "Language" ("Id") ON DELETE RESTRICT,
    CONSTRAINT "FK_Track_Language_MetadataLanguageId" FOREIGN KEY ("MetadataLanguageId") REFERENCES "Language" ("Id") ON DELETE RESTRICT
);

CREATE TABLE "ReleaseVolume" (
    "Id" uuid NOT NULL,
    "ReleaseId" uuid NOT NULL,
    "VolumeNumber" integer NOT NULL,
    CONSTRAINT "PK_ReleaseVolume" PRIMARY KEY ("Id"),
    CONSTRAINT "FK_ReleaseVolume_Release_ReleaseId" FOREIGN KEY ("ReleaseId") REFERENCES "Release" ("Id") ON DELETE CASCADE
);

CREATE TABLE "Contribution" (
    "Id" uuid NOT NULL,
    "ContributorId" uuid NOT NULL,
    "ContributorRoleId" uuid NOT NULL,
    "TrackId" uuid,
    "ReleaseId" uuid,
    CONSTRAINT "PK_Contribution" PRIMARY KEY ("Id"),
    CONSTRAINT "FK_Contribution_ContributorRole_ContributorRoleId" FOREIGN KEY ("ContributorRoleId") REFERENCES "ContributorRole" ("Id") ON DELETE RESTRICT,
    CONSTRAINT "FK_Contribution_Contributor_ContributorId" FOREIGN KEY ("ContributorId") REFERENCES "Contributor" ("Id") ON DELETE RESTRICT,
    CONSTRAINT "FK_Contribution_Release_ReleaseId" FOREIGN KEY ("ReleaseId") REFERENCES "Release" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_Contribution_Track_TrackId" FOREIGN KEY ("TrackId") REFERENCES "Track" ("Id") ON DELETE CASCADE
);

CREATE TABLE "VolumeTrack" (
    "Id" uuid NOT NULL,
    "ReleaseVolumeId" uuid NOT NULL,
    "TrackId" uuid NOT NULL,
    "TrackNumber" integer NOT NULL,
    CONSTRAINT "PK_VolumeTrack" PRIMARY KEY ("Id"),
    CONSTRAINT "FK_VolumeTrack_ReleaseVolume_ReleaseVolumeId" FOREIGN KEY ("ReleaseVolumeId") REFERENCES "ReleaseVolume" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_VolumeTrack_Track_TrackId" FOREIGN KEY ("TrackId") REFERENCES "Track" ("Id") ON DELETE RESTRICT
);

CREATE INDEX "IX_Contribution_ContributorId" ON "Contribution" ("ContributorId");

CREATE INDEX "IX_Contribution_ContributorRoleId" ON "Contribution" ("ContributorRoleId");

CREATE UNIQUE INDEX "IX_Contribution_ReleaseId_ContributorId_ContributorRoleId" ON "Contribution" ("ReleaseId", "ContributorId", "ContributorRoleId");

CREATE UNIQUE INDEX "IX_Contribution_TrackId_ContributorId_ContributorRoleId" ON "Contribution" ("TrackId", "ContributorId", "ContributorRoleId");

CREATE INDEX "IX_Label_ContactPerson_PreferredLanguageId" ON "Label" ("ContactPerson_PreferredLanguageId");

CREATE INDEX "IX_Label_CountryId" ON "Label" ("CountryId");

CREATE INDEX "IX_Label_PrimaryLanguageId" ON "Label" ("PrimaryLanguageId");

CREATE INDEX "IX_Release_GenreId" ON "Release" ("GenreId");

CREATE INDEX "IX_Release_MetadataLanguageId" ON "Release" ("MetadataLanguageId");

CREATE INDEX "IX_Track_AudioLanguageId" ON "Track" ("AudioLanguageId");

CREATE INDEX "IX_Track_GenreId" ON "Track" ("GenreId");

CREATE INDEX "IX_Track_MetadataLanguageId" ON "Track" ("MetadataLanguageId");

CREATE INDEX "IX_VolumeTrack_TrackId" ON "VolumeTrack" ("TrackId");

-- Domæneregler håndhævet i databasen (spejler entiteterne i MusicCatalog/Domain)

-- Contribution.cs: hører til præcis én af track eller release
ALTER TABLE "Contribution" ADD CONSTRAINT "CK_Contribution_TrackXorRelease"
    CHECK (("TrackId" IS NULL) <> ("ReleaseId" IS NULL));

-- ReleaseStatus-enum, gemt som tekst (HasConversion<string>)
ALTER TABLE "Release" ADD CONSTRAINT "CK_Release_Status"
    CHECK ("Status" IN ('Draft', 'ReadyForQc', 'InQc', 'Approved', 'Rejected', 'Distributed'));

-- Release.cs / ReleaseVolume.cs: volumenummer > 0 og unikt pr. release
ALTER TABLE "ReleaseVolume" ADD CONSTRAINT "CK_ReleaseVolume_VolumeNumber"
    CHECK ("VolumeNumber" > 0);

CREATE UNIQUE INDEX "IX_ReleaseVolume_ReleaseId_VolumeNumber"
    ON "ReleaseVolume" ("ReleaseId", "VolumeNumber");

-- ReleaseVolume.cs: tracknummer > 0, unikt pr. volume, og samme track kun én gang pr. volume
ALTER TABLE "VolumeTrack" ADD CONSTRAINT "CK_VolumeTrack_TrackNumber"
    CHECK ("TrackNumber" > 0);

CREATE UNIQUE INDEX "IX_VolumeTrack_ReleaseVolumeId_TrackNumber"
    ON "VolumeTrack" ("ReleaseVolumeId", "TrackNumber");

CREATE UNIQUE INDEX "IX_VolumeTrack_ReleaseVolumeId_TrackId"
    ON "VolumeTrack" ("ReleaseVolumeId", "TrackId");

-- Rettigheder (roller fra 00_Roles.sql), udledt af [Authorize]-attributterne i Gateway-controllerne
GRANT SELECT ON ALL TABLES IN SCHEMA public
    TO app_admin, app_content_creator, app_quality_controller;
GRANT INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public
    TO app_admin, app_content_creator;

-- OutboxWorker læser ubehandlede beskeder og markerer dem som behandlet
GRANT SELECT, UPDATE ON "OutboxMessage" TO app_background_worker;

COMMIT;
