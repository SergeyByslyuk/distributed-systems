@echo off
echo === POSTGRESQL REPLICATION TEST ===

echo.
echo 1. Checking replication status on master:
docker exec postgres-master psql -U master_user -d test_db -c "SELECT application_name, state, sync_state, client_addr, write_lag, flush_lag, replay_lag FROM pg_stat_replication;"

echo.
echo 2. Creating test data on master:
set PGPASSWORD=master_password

docker exec postgres-master psql -U master_user -d test_db -c "CREATE TABLE IF NOT EXISTS test_replication (id SERIAL PRIMARY KEY, data TEXT, created_at TIMESTAMP DEFAULT NOW());"
docker exec postgres-master psql -U master_user -d test_db -c "INSERT INTO test_replication (data) VALUES ('Replication test12345: ' || NOW());"
docker exec postgres-master psql -U master_user -d test_db -c "SELECT * FROM test_replication;"



echo.
echo 3. Checking data on replica:
set PGPASSWORD=replica_password
docker exec postgres-replica psql -U replica_user -d test_db -c "SELECT * FROM test_replication;"

echo.
echo 4. Trying to write to replica (should fail):
psql -h localhost -p 5433 -U replica_user -d test_db -c "INSERT INTO test_replication (data) VALUES ('This should not work');" 2>nul
if %errorlevel% neq 0 (
    echo Expected write error on replica!
)

echo.
echo 5. Checking replication lag:
set PGPASSWORD=master_password
psql -h localhost -p 5432 -U master_user -d test_db -c "SELECT now() - pg_last_xact_replay_timestamp() as replication_lag;"

set PGPASSWORD=
echo.
echo  === TEST COMPLETED ===
pause