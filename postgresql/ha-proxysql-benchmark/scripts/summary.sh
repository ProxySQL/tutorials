#!/usr/bin/env bash
set -euo pipefail
[[ -n "${TRACE:-}" ]] && set -x

DBS=${DBS:-primary replica1 replica2}

usage() {
    echo "Usage: $0 {hosts-per-db | queries-per-db}"
    exit 1
}

hosts-per-db() {
  for DB in ${DBS}; do
    echo ""
    echo "##### For DB '${DB}' #####"
    echo ""
    docker exec -it ${DB} psql -U ${DB_USER} -d ${DB_NAME} -P pager=off -c "SELECT client_addr, COUNT(*) FROM pg_stat_activity WHERE pid <> pg_backend_pid() AND client_addr IS NOT NULL GROUP BY client_addr ORDER BY 2 DESC"
  done
}

queries-per-db() {
  for DB in ${DBS}; do
    echo ""
    echo "##### For DB '${DB}' #####"
    echo ""
    docker exec -it ${DB} psql -U ${DB_USER} -d ${DB_NAME} -P pager=off -c "SELECT calls, round(total_exec_time::numeric, 2)          AS total_ms, round(mean_exec_time::numeric, 2)           AS avg_ms, round(stddev_exec_time::numeric, 2)         AS stddev_ms, rows, query FROM pg_stat_statements ORDER BY total_exec_time DESC LIMIT 10;"
    #docker exec -it ${DB} psql -U ${DB_USER} -d ${DB_NAME} -c "SELECT pid, now() - query_start     AS duration, state, wait_event_type, wait_event, left(query, 120)        AS query FROM pg_stat_activity WHERE state != 'idle' AND query_start IS NOT NULL ORDER BY query_start ASC;"
  done
}

main() {
  if [[ $# -lt 1 ]]; then
    usage
  fi

  case "$1" in
    hosts-per-db)
        hosts-per-db
        ;;
    queries-per-db)
        queries-per-db
        ;;
    *)
        echo "Unknown command: $1"
        usage
        ;;
esac
}

main $*
