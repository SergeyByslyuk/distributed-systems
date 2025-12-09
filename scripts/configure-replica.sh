#!/bin/bash
set -e

echo ">>> Настройка реплики..."

# Ждем пока мастер будет полностью готов
until pg_isready -h postgres-master -U master_user; do
  sleep 2
  echo "Ждем запуска мастера..."
done

# Очищаем директорию данных (на случай перезапуска)
rm -rf /var/lib/postgresql/data/*

# Выполняем базовый бэкап с мастера
echo ">>> Копируем данные с мастера..."
PGPASSWORD=replica_password pg_basebackup -h postgres-master -U replica_user -p 5432 -D /var/lib/postgresql/data -Fp -Xs -P -R

# Создаем файл standby.signal для активации режима реплики
touch /var/lib/postgresql/data/standby.signal

echo ">>> Реплика сконфигурирована и запущена!"