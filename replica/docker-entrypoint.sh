#!/bin/bash
set -e

echo "[ЗАПУСК РЕПЛИКИ] Ожидание готовности мастера (postgres-master)..."
# Ожидаем, пока мастер начнет принимать подключения
until pg_isready -h postgres-master -p 5432 -U replicator; do
  echo "Мастер еще не готов. Повторная попытка через 2 секунды..."
  sleep 2
done

echo "[ЗАПУСК РЕПЛИКИ] Мастер готов. Проверяем, инициализированы ли уже данные реплики..."
# Если директория данных реплики пуста, выполняем базовую копию с мастера
if [ ! -f "$PGDATA/PG_VERSION" ]; then
    echo "[ЗАПУСК РЕПЛИКИ] Данные не найдены. Выполняем pg_basebackup с мастера..."
    # Ключевая команда:
    # -h, -U: подключение к мастеру
    # -D: целевая директория
    # -Fp: формат plain (простая файловая копия)
    # -Xs: потоковая передача WAL во время копирования[citation:3]
    # -R: автоматическое создание standby.signal и настройка primary_conninfo в postgresql.auto.conf[citation:3]
    # -S: указание слота репликации, созданного на мастере[citation:6]
    pg_basebackup -h postgres-master -U replicator -D "$PGDATA" -Fp -Xs -R -S pg_replica_slot
    echo "[ЗАПУСК РЕПЛИКИ] Базовая копия успешно создана."
else
    echo "[ЗАПУСК РЕПЛИКИ] Данные уже существуют. Пропускаем pg_basebackup."
fi

# После pg_basebackup с флагом -R в postgresql.auto.conf уже будет записано примерно следующее:
# primary_conninfo = 'user=replicator password=replicator123 host=postgres-master port=5432 application_name=pg_replica_slot'
# Это настраивает реплику на подключение к мастеру и использование синхронного слота.

echo "[ЗАПУСК РЕПЛИКИ] Запуск PostgreSQL в режиме standby..."
# Стандартная команда запуска PostgreSQL.
# Поскольку в директории данных есть файл standby.signal (созданный флагом -R),
# сервер автоматически запустится в режиме реплики.
exec postgres