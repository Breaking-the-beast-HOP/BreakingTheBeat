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
