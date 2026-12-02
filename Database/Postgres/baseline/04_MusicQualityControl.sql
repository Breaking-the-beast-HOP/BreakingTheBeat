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

COMMIT;
