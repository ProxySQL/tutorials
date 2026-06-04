## Simulating Application Load (No Proxy)

To emulate some random load from the three application servers to the primary DB run the benchmark.  ProxySQL is already pre-configured via [proxysql.cnf](cnf/proxysql.cnf) to have defined the primary server in hostgroup `1`.

```
$ ./run-benchmark.sh
```

This command will launch three benchmarks running for 10 minutes, with a random number of threads (5-15) and a random rate (50 - 250 in 50 increments). This will give feedback such as:

```
App Server 1: PID=7203 RATE=200 THREADS=10
App Server 2: PID=7204 RATE=50 THREADS=8
App Server 3: PID=7205 RATE=200 THREADS=10
```


Using the `summary.sh` script to review the host connections per database you will find connections to the primary database `.1` originating from application servers `.20`, `.21`, `.22`.

```
$ scripts/summary.sh hosts-per-db

##### For DB 'primary' #####

 client_addr | count
-------------+-------
 10.0.0.20   |    11
 10.0.0.21   |    10
 10.0.0.222  |     9
 10.0.0.22   |     7
 10.0.0.3    |     1
 10.0.0.2    |     1
(6 rows)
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

You can view SQL traffic using where for a benchmark you will find primary benchmark traffic, but no replica benchmark traffic.

```
scripts/summary.sh queries-per-db

##### For DB 'primary' #####

 calls | total_ms | avg_ms | stddev_ms | rows  |                                 query
-------+----------+--------+-----------+-------+-----------------------------------------------------------------------
   227 |    43.82 |   0.19 |      0.09 | 22700 | SELECT DISTINCT c FROM sbtest5 WHERE id BETWEEN $1 AND $2 ORDER BY c
   215 |    41.95 |   0.20 |      0.08 | 21500 | SELECT DISTINCT c FROM sbtest4 WHERE id BETWEEN $1 AND $2 ORDER BY c
   207 |    37.27 |   0.18 |      0.07 | 20700 | SELECT DISTINCT c FROM sbtest3 WHERE id BETWEEN $1 AND $2 ORDER BY c
   210 |    36.33 |   0.17 |      0.07 | 21000 | SELECT c FROM sbtest8 WHERE id BETWEEN $1 AND $2 ORDER BY c
   195 |    36.02 |   0.18 |      0.08 | 19500 | SELECT DISTINCT c FROM sbtest9 WHERE id BETWEEN $1 AND $2 ORDER BY c
   193 |    36.02 |   0.19 |      0.06 | 19300 | SELECT DISTINCT c FROM sbtest7 WHERE id BETWEEN $1 AND $2 ORDER BY c
   219 |    35.40 |   0.16 |      0.05 | 21900 | SELECT c FROM sbtest10 WHERE id BETWEEN $1 AND $2 ORDER BY c
   191 |    35.29 |   0.18 |      0.07 | 19100 | SELECT DISTINCT c FROM sbtest8 WHERE id BETWEEN $1 AND $2 ORDER BY c
   192 |    35.21 |   0.18 |      0.08 | 19200 | SELECT DISTINCT c FROM sbtest10 WHERE id BETWEEN $1 AND $2 ORDER BY c
   188 |    34.94 |   0.19 |      0.07 | 18800 | SELECT DISTINCT c FROM sbtest1 WHERE id BETWEEN $1 AND $2 ORDER BY c

```

Next, checkout the [Simulating Application Load (With Proxy)](WRITE-ONLY-BENCHMARK.md) benchmark.
