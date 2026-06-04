#!/usr/bin/env bash

. .envrc

if [ -n "${REBUILD:-}" ]; then
  BUILD_ARGS="--no-cache"
  COMPOSE_ARGS="--force-recreate"
  echo "Hard rebuild with ${BUILD_ARGS} and compose with ${COMPOSE_ARGS}"
fi

echo "Building docker container"
docker compose build ${BUILD_ARGS}

echo "Launching docker container(s)"
docker compose up -d ${COMPOSE_ARGS}

echo "Verifying docker processes"
sleep 5
docker compose ps

echo "Configuring ProxySQL post-start settings"
./scripts/proxysql-post-start.sh

echo "Validating PostgreSQL access"
docker exec primary psql "postgresql://${DB_USER}:${DB_PASSWD}@localhost:" -c "SELECT version();"

echo "Prepare Benchmark"
docker exec -e DB_PORT=${DB_PORT} ${SYSBENCH_CONTAINER_NAME} /usr/local/bin/benchmark.sh cleanup 
docker exec -e DB_PORT=${DB_PORT} ${SYSBENCH_CONTAINER_NAME} /usr/local/bin/benchmark.sh prepare

echo "Run Benchmark Test"
docker exec -e TIME=20 -e THREADS=5 -e RATE=100 -e DB_PORT=${DB_PORT} ${SYSBENCH_CONTAINER_NAME} /usr/local/bin/benchmark.sh run

echo "To test using the container run"
echo "$ docker exec -it ${PROXYSQL_CONTAINER_NAME} bash"

echo "To exit the containers run"
echo "$ docker compose down -v"
