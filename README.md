# Self-Hosted GSM PBX

![PBX](https://img.shields.io/badge/PBX-Asterisk-blue)
![GSM](https://img.shields.io/badge/GSM-chan__dongle-orange)
![OS](https://img.shields.io/badge/OS-Ubuntu%2024.04%20LTS-E95420)
![Monitoring](https://img.shields.io/badge/Monitoring-Prometheus%20%26%20Grafana-F46800)

IP-АТС на базе Asterisk под управлением Ubuntu 24.04 LTS с модулем `chan_dongle` для GSM-модема, двумя внутренними SIP-абонентами, приёмом вызовов из внешней сети и звонками во внешнюю сеть, записью и прослушиванию вызовов через FileBrowser и мониторингом в Prometheus и Grafana.

## Логика работы и мониторинг

Узел работает на базе **Asterisk** под управлением Ubuntu 24.04 LTS с подключённым по USB модемом **HUAWEI Mobile Broadband E171** оператора МТС через модуль `chan_dongle` и внутренними SIP-абонентами на базе `PJSIP`.

### Маршрутизация и запись вызовов

- **Входящие из GSM:** вызов поступает на модем `dongle0`, диалплан Asterisk маршрутизирует его на внутренних SIP-абонентов и запускает запись разговора.
- **Исходящие в GSM:** внутренний SIP-абонент звонит на внешний номер, Asterisk отправляет вызов через `dongle0` в сотовую сеть и также пишет аудиопоток.
- **Доступ к записям:** готовые файлы записей доступны для просмотра и прослушивания через веб-интерфейс **FileBrowser**.

### Что отслеживается в Grafana

Метрики собираются в **Prometheus** и визуализируются на дашборде:

1. **Сервер:** uptime, загрузка CPU, использование RAM и Swap, свободное место на корневом разделе, сетевой трафик по интерфейсам и дисковый ввод-вывод.
2. **GSM-модем:** состояние регистрации и оператор, уровень сигнала RSSI в dBm и качество сигнала CSQ по шкале от 0 до 31.
3. **Контейнеры:** число активных контейнеров, суммарная и поконтейнерная RAM, CPU и сетевой трафик сервисов мониторинга и FileBrowser.
4. **Asterisk IP PBX:** количество активных каналов и общее число звонков с момента запуска.

## Сетевая топология

![Схема сети](docs/topology.png)

## Мониторинг

![Мониторинг 1](docs/monitoring1.png)

![Мониторинг 2](docs/monitoring2.png)

## Структура

- `asterisk/` — шаблоны и конфиги Asterisk для SIP-абонентов, маршрутизации вызовов во внешнюю сеть и из внешней сети через GSM-шлюз и записи вызовов
- `filebrowser/` — конфигурация FileBrowser для просмотра и прослушивания аудиозаписей
- `monitoring/` — `docker-compose` и конфигурация Prometheus и Grafana
- `scripts/render.sh` — генерация рабочих конфигов из шаблонов и переменных окружения через `envsubst`
- `.env.example` — пример переменных окружения

## Развёртывание

### 1. Копирование репозитория и подготовка окружения

```bash
git clone [https://github.com/EgorLukonin/self-hosted-gsm-pbx.git](https://github.com/EgorLukonin/self-hosted-gsm-pbx.git)
cd self-hosted-gsm-pbx
cp .env.example .env
nano .env
```

### 2. Установка системных пакетов
```bash
sudo apt update
sudo apt install -y asterisk asterisk-dev build-essential autoconf automake libtool gettext-base prometheus-node-exporter
```

### 3. Настройка USB-модема
```bash
sudo tee /etc/udev/rules.d/99-huawei-dongle.rules > /dev/null <<'EOF'
ACTION=="add", ATTRS{idVendor}=="12d1", ATTRS{idProduct}=="1003", RUN+="/sbin/modprobe option", RUN+="/bin/sh -c 'echo 12d1 1003 > /sys/bus/usb-serial/drivers/option1/new_id'"
KERNEL=="ttyUSB*", SUBSYSTEM=="tty", MODE="0666", OWNER="asterisk", GROUP="dialout"
EOF

sudo udevadm control --reload-rules
sudo udevadm trigger
ls -l /dev/ttyUSB*
```

### 4. Сборка и установка модуля chan_dongle
```bash
cd ~
git clone [https://github.com/wdoekes/asterisk-chan-dongle.git](https://github.com/wdoekes/asterisk-chan-dongle.git)
cd asterisk-chan-dongle
./bootstrap
./configure --with-astversion=$(asterisk -V | awk '{print $2}')
make
sudo make install
```

### 5. Подготовка каталога записей звонков
```bash
sudo mkdir -p /var/lib/asterisk/sounds/calls
sudo chown -R asterisk:asterisk /var/lib/asterisk/sounds/calls
```

### 6. Генерация конфигураций Asterisk
```bash
cd ~/self-hosted-gsm-pbx
chmod +x scripts/render.sh
./scripts/render.sh

sudo cp asterisk/dongle.conf /etc/asterisk/dongle.conf
sudo cp asterisk/pjsip.conf /etc/asterisk/pjsip.conf
sudo cp asterisk/extensions.conf /etc/asterisk/extensions.conf
sudo chown asterisk:asterisk /etc/asterisk/dongle.conf /etc/asterisk/pjsip.conf /etc/asterisk/extensions.conf

sudo systemctl enable --now asterisk prometheus-node-exporter
sudo systemctl restart asterisk
```

### 7. Запуск мониторинга
```bash
cd ~/self-hosted-gsm-pbx/monitoring
docker compose up -d
```

### 8. Запуск FileBrowser
```bash
mkdir -p ~/filebrowser-quantum/data
cp ~/self-hosted-gsm-pbx/filebrowser/config.yaml ~/filebrowser-quantum/data/config.yaml

docker run -d \
  --name call-recordings-quantum \
  --restart unless-stopped \
  -p 8085:80 \
  -v ~/filebrowser-quantum/data:/home/filebrowser/data \
  -v /var/lib/asterisk/sounds/calls:/srv/calls \
  ghcr.io/gtsteffaniak/filebrowser:stable
```

### 9. Проверка работоспособности
```bash
systemctl status asterisk prometheus-node-exporter --no-pager
docker ps
sudo asterisk -rx "dongle show devices"
sudo asterisk -rx "pjsip show endpoints"
```