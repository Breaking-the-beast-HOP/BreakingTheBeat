#!/usr/bin/env bash
# Køres automatisk af postgres-imaget ved første opstart (tom volume).
# Opretter databaserne og kører baseline- og seed-filer.
# Konvention: baseline/NN_<Database>.sql køres mod databasen <Database>.
set -euo pipefail

DATABASES=(MusicCatalog PodcastCatalog UserManagement MusicQualityControl)

run_sql() {
  local db="$1" file="$2"
  echo ">> $file -> $db"
  psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$db" -f "$file"
}

for db in "${DATABASES[@]}"; do
  echo ">> CREATE DATABASE \"$db\""
  psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname postgres \
    -c "CREATE DATABASE \"$db\";"
done

# Roller er cluster-niveau og køres derfor mod postgres-databasen
if [[ -f /db/baseline/00_Roles.sql ]]; then
  run_sql postgres /db/baseline/00_Roles.sql

  # Login-rollernes password kommer fra miljøet, så det ikke ligger i repoet
  echo ">> Sætter password for app_gateway og app_outbox_worker"
  psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname postgres \
    -v pw="$APP_DB_PASSWORD" <<'SQL'
ALTER ROLE app_gateway PASSWORD :'pw';
ALTER ROLE app_outbox_worker PASSWORD :'pw';
SQL
fi

for dir in /db/baseline /db/seed; do
  for file in "$dir"/[0-9][0-9]_*.sql; do
    [[ -e "$file" ]] || continue
    name="$(basename "$file" .sql)"
    db="${name#*_}"
    [[ "$db" == "Roles" ]] && continue
    run_sql "$db" "$file"
  done
done

echo ">> Init færdig"
