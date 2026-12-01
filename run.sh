#!/usr/bin/env bash
set -euo pipefail
WORK="${WORK:-/home/student/pm07_v12_work}"
DB="${DB:-pm07_v12}"
STAMP="${STAMP:-$(date +%Y%m%d_%H%M%S)}"
AS_OF="${AS_OF:-$(date +%F)}"

mkdir -p "$WORK/backups" "$WORK/out" "$WORK/logs"
LOG="$WORK/logs/run.log"
log() { local lvl="$1"; shift; echo "$(date -Iseconds) [$lvl] $*" | tee -a "$LOG" >&2; }

# Убрали -u root -p, теперь пароль берется из ~/.my.cnf
db_query() { mysql --batch --raw -N -D "$DB" -e "$1"; }
dump_db()  { mysqldump --single-transaction --routines --triggers "$DB" > "$1"; }

run_task() {
file="$WORK/backups/${DB}_before_cleanup_${STAMP}.sql"
dump_db "$file"
test -s "$file"
sha256sum "$file" > "$file.sha256"
db_query "DELETE FROM tickets WHERE event_at < DATE_SUB('$AS_OF',INTERVAL 30 DAY);"
db_query 'SELECT COUNT(*) FROM tickets;' > "$WORK/out/tickets-after.txt"
log INFO "cleanup completed; backup=$file"
}
run_task
