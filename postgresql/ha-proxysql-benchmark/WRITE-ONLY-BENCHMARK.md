# Simulating Application Load (With Proxy)

### Cleanup
If you have been running other tests, you may need to cleanup database connections. See [CLEANUP.md](CLEANUP.md) before commencing benchmark.

## Run Benchmark

To emulate some random load from the three application servers to the primary DB run the benchmark.  ProxySQL is already pre-configured via [proxysql.cnf](cnf/proxysql.cnf) to have defined the primary server in hostgroup `10`.

```
$ ./run-proxysql-benchmark.sh
```

This command will launch three benchmarks running for 10 minutes, with a random number of threads (5-15) and a random rate (50 - 250 in 50 increments). This will give feedback such as:

```
App Server 1: PID=7203 RATE=200 THREADS=10
App Server 2: PID=7204 RATE=50 THREADS=8
App Server 3: PID=7205 RATE=200 THREADS=10
```


Using the `summary.sh` script to review the host connections per database you will find connections to the primary database `.1` originating from the Proxy `.222`.   There will be no new connections from `.20`, `.21`, `.22`.

Any connections remaining from a prior tests application servers `.20`, `.21`, `.22` will show up. See [CLEANUP.md](CLEANUP.md)

```
$ scripts/summary.sh hosts-per-db

##### For DB 'primary' #####

 client_addr | count
-------------+-------
 10.0.0.222  |     9
 10.0.0.3    |     1
 10.0.0.2    |     1
(3 rows)
```

You will find no connections to the replicas.

```
##### For DB 'replica1' #####

 client_addr | count
-------------+-------
(0 rows)


##### For DB 'replica2' #####

 client_addr | count
-------------+-------
(0 rows)
```

You can also look at SQL queries in PostgreSQL with the `scripts/summary.sh` command. See [SQL.md](SQL.md) for example ProxySQL statements, demonstrated in more detail in following tests.
