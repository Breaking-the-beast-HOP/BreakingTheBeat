-- Baseline: MusicQualityControl
-- Read model, der fyldes af OutboxWorker, når MusicCatalog sender en release til QC.
-- Køres mod en tom MusicQualityControl-database.

BEGIN;

CREATE TABLE "ReleaseQcQueueItem" (
    "Id" uuid NOT NULL,
    "ReleaseId" uuid NOT NULL,
    "Title" text NOT NULL,
    "Version" text,
    "EAN" text,
    "ReceivedAtUtc" timestamp with time zone NOT NULL,
    CONSTRAINT "PK_ReleaseQcQueueItem" PRIMARY KEY ("Id")
);

-- Opslag sker på ReleaseId (ReleaseQcQueueItemRepository).
-- Bevidst IKKE unik: outboxen leverer "mindst én gang", og SubmitReleaseToQcHandler er ikke idempotent.
-- Et unikt index ville få en gensendt besked til at fejle i det uendelige. Se README.
CREATE INDEX "IX_ReleaseQcQueueItem_ReleaseId" ON "ReleaseQcQueueItem" ("ReleaseId");

-- Rettigheder (roller fra 00_Roles.sql)
-- Køen læses af Admin og Quality controller (QcReleaseController GET)
GRANT SELECT ON "ReleaseQcQueueItem" TO app_admin, app_quality_controller;

-- Outbox-kald med X-Worker-Key tilføjer (submit) og fjerner (withdraw) elementer
GRANT SELECT, INSERT, DELETE ON "ReleaseQcQueueItem" TO app_background_worker;

COMMIT;
