#!/bin/bash
set -e

sleep 7

rm -rf /var/lib/postgresql/data/*

pg_basebackup -h master -p 5432 -U repl_user -D /var/lib/postgresql/data -R --slot=replication_slot_slave --no-password