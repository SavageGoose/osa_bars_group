#!/bin/bash

# bash -c 'curl -s https://raw.githubusercontent.com/SavageGoose/osa_bars_group/refs/heads/main/sync-time.sh | sudo bash'

# Скрипт автоматической синхронизации времени
echo "=== Настройка синхронизации времени ==="

# Определяем дистрибутив
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$ID
else
    echo "Не удалось определить дистрибутив"
    exit 1
fi

# Установка NTP-утилит в зависимости от дистрибутива
echo "Установка необходимых утилит..."
case $OS in
    ubuntu|debian)
        apt update
        apt install -y chrony
        SERVICE="chrony"  # Исправлено: на Ubuntu служба называется chrony, а не chronyd
        ;;
    centos|rhel|fedora|rocky|almalinux)
        yum install -y chrony
        SERVICE="chronyd"
        ;;
    opensuse*|sles)
        zypper install -y chrony
        SERVICE="chronyd"
        ;;
    *)
        echo "Неподдерживаемый дистрибутив: $OS"
        exit 1
        ;;
esac

# Останавливаем службу, если она уже запущена
echo "Останавливаем службу для настройки..."
systemctl stop $SERVICE 2>/dev/null

# Настройка Chrony
echo "Настройка Chrony..."
cat > /etc/chrony/chrony.conf << EOF
server pool.ntp.org iburst
server ntp1.stratum1.ru iburst
server ntp2.stratum1.ru iburst

# Логирование
logdir /var/log/chrony
log measurements statistics tracking

# Разрешения
allow 0.0.0.0/0
EOF

# Включение и запуск службы
echo "Запуск службы синхронизации времени..."
systemctl daemon-reload
systemctl enable $SERVICE
systemctl restart $SERVICE

# Даем службе время запуститься
sleep 2

# Принудительная синхронизация
echo "Принудительная синхронизация времени..."
systemctl stop $SERVICE
chronyd -q 2>/dev/null || chrony -q 2>/dev/null
systemctl start $SERVICE

# Включение автоматической синхронизации через systemd
echo "Включение автоматической синхронизации..."
timedatectl set-ntp true

# Ждем синхронизации
sleep 3

# Проверка статуса
echo "=== Проверка статуса ==="
echo "Текущее время: $(date)"
echo "Статус синхронизации:"
timedatectl status

echo "Источники времени:"
chronyc sources 2>/dev/null || echo "chronyc не доступен"

echo "Точность синхронизации:"
chronyc tracking 2>/dev/null || echo "chronyc tracking не доступен"

echo "=== Синхронизация времени завершена ==="
echo "Время успешно синхронизировано и настроено для автоматического обновления"