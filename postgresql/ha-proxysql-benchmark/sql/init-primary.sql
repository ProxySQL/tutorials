CREATE EXTENSION IF NOT EXISTS pg_stat_statements;

-- WAL Replication
CREATE USER repluser WITH replication encrypted password 'replpass';
SELECT pg_create_physical_replication_slot('replication_slot_1');
SELECT pg_create_physical_replication_slot('replication_slot_2');

-- Monitor user for ProxySQL health checks
CREATE USER proxymon WITH PASSWORD 'proxymon';
GRANT pg_monitor TO proxymon;

CREATE DATABASE proxymondb;

-- App user
CREATE USER appuser WITH PASSWORD 'appuser';
GRANT ALL PRIVILEGES ON DATABASE demo TO appuser;

ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO appuser;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO appuser;
