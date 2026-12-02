# Database (Postgres)

Skemaet ejes af SQL-filerne her, ikke af EF Core-migrations.

| Mappe | Indhold |
|---|---|
| `baseline/` | Fuldt skema pr. database: `NN_<Database>.sql`. `00_Roles.sql` er cluster-niveau |
| `seed/` | Testdata pr. database, samme navnekonvention som baseline |
| `migrations/` | Ændringer til en eksisterende database, efter baseline |
| `experiments/` | Afprøvning, køres aldrig automatisk |
| `init/` | Init-script som Postgres-containeren kører ved første opstart |

Filnavnet bestemmer målet: `02_PodcastCatalog.sql` køres mod databasen `PodcastCatalog`. Tallet bestemmer rækkefølgen.

## Lokal database med Docker

```sh
cd Database/Postgres
cp .env.example .env          # sæt POSTGRES_PASSWORD
docker compose up -d
docker compose logs -f postgres   # følg init, stop med Ctrl+C
```

Init kører kun, når volumen er tom. Når baseline eller seed er ændret, skal databasen genskabes:

```sh
docker compose down -v && docker compose up -d
```

Fejler en SQL-fil, stopper init (`ON_ERROR_STOP`). Fejlen står i loggen.

## Overvejelser (ikke implementeret)

- **Unik ISRC og EAN (MusicCatalog).** I praksis er ISRC unik pr. optagelse og EAN unik pr. udgivelse. Domænet håndhæver det ikke i dag, så det ville være en ny regel og ikke en spejling af eksisterende kode. Kandidat til en migration.
- **Idempotent QC-modtagelse.** `SubmitReleaseToQcHandler` opretter altid en ny række. Outboxen leverer "mindst én gang", så en gensendt besked giver en dublet i QC-køen. Derfor er indexet på `ReleaseQcQueueItem.ReleaseId` ikke unikt. Løsningen hører til i handleren (idempotent consumer) og ikke i databasen alene.
- **`Label.CountryId` er påkrævet.** Baseline har `NOT NULL`, men entiteten har stadig `Guid?`, så domænet tillader et label uden land. Entiteten bør rettes, så den stemmer overens.
