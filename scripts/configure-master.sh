#!/bin/bash
set -e

echo ">>> Master configuration..."

until pg_isready -U $POSTGRES_USER; do
  sleep 1
done

psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" <<-EOSQL
    CREATE USER replica_user WITH LOGIN REPLICATION PASSWORD 'replica_password';
EOSQL



echo "wal_level = replica" >> /var/lib/postgresql/data/postgresql.conf
echo "max_wal_senders = 10" >> /var/lib/postgresql/data/postgresql.conf
echo "max_replication_slots = 10" >> /var/lib/postgresql/data/postgresql.conf
echo "hot_standby = on" >> /var/lib/postgresql/data/postgresql.conf

echo "host replication replica_user 0.0.0.0/0 md5" >> /var/lib/postgresql/data/pg_hba.conf

echo ">>> Master is configured and and ready for replication!"