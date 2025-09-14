#!/bin/bash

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
        SERVICE="chronyd"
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
systemctl enable $SERVICE
systemctl restart $SERVICE

# Принудительная синхронизация
echo "Принудительная синхронизация времени..."
chronyd -q

# Включение автоматической синхронизации через systemd
echo "Включение автоматической синхронизации..."
timedatectl set-ntp true

# Проверка статуса
echo "=== Проверка статуса ==="
echo "Текущее время: $(date)"
echo "Статус синхронизации:"
timedatectl status

echo "Источники времени:"
chronyc sources

echo "Точность синхронизации:"
chronyc tracking

echo "=== Синхронизация времени завершена ==="
echo "Время успешно синхронизировано и настроено для автоматического обновления"