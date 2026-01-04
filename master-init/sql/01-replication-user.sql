CREATE USER repl_user WITH REPLICATION ENCRYPTED PASSWORD 'repl_pass';
SELECT pg_create_physical_replication_slot('replication_slot_slave');