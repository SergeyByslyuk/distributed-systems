#!/bin/bash
set -e

sleep 10

echo "Removing..."
rm -rf /var/lib/postgresql/data/*

echo "Replication"
pg_basebackup -h master -p 5432 -U repl_user -D /var/lib/postgresql/data -P -R --wal-method=stream --slot=replication_slot_slave