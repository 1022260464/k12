#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

run_sql() {
  local file="$1"
  echo "==> applying ${file}"
  docker compose exec -T mysql sh -lc \
    'mysql --default-character-set=utf8mb4 -uroot -p"$MYSQL_ROOT_PASSWORD"' \
    < "../../backend/sql/mysql/${file}"
}

run_sql k12_demo_accounts_seed.sql
run_sql k12_demo_agent_config_seed.sql
run_sql k12_business_courseware.sql
run_sql k12_business_learning_evidence.sql
run_sql k12_business_diagnostic.sql
run_sql k12_demo_courseware_seed.sql
run_sql k12_ai_literacy_representative_courses_seed.sql
echo "==> applying representative course knowledge bindings"
docker compose run --rm --no-deps neo4j-init
run_sql k12_ai_literacy_publish_representative_courses.sql
run_sql k12_business_course_media_seed.sql
run_sql k12_business_lower_primary_tutor.sql
run_sql k12_formal_demo_ai_literacy.sql
run_sql k12_business_text_encoding_repair.sql

echo "Demo accounts and representative-course data are ready."
