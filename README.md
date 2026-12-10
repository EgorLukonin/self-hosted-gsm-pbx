# Self-Hosted GSM PBX

![PBX](https://img.shields.io/badge/PBX-Asterisk-blue)
![GSM](https://img.shields.io/badge/GSM-chan__dongle-orange)
![OS](https://img.shields.io/badge/OS-Ubuntu%2024.04%20LTS-E95420)
![Monitoring](https://img.shields.io/badge/Monitoring-Prometheus%20%26%20Grafana-F46800)

IP-АТС на базе Asterisk под управлением Ubuntu 24.04 LTS с модулем `chan_dongle` для GSM-модема, двумя внутренними SIP-абонентами, приёмом вызовов из внешней сети и звонками во внешнюю сеть, записью и прослушиванию вызовов через FileBrowser и мониторингом в Prometheus и Grafana.

## Сетевая топология

![Схема сети](docs/topology.png)

## Мониторинг

![Мониторинг 1](docs/monitoring1.png)

![Мониторинг 2](docs/monitoring2.png)

## Структура

* `asterisk/` — шаблоны и конфиги Asterisk для SIP-абонентов, маршрутизации вызовов во внешнюю сеть и из внешней сети через GSM-шлюз и записи вызовов
* `filebrowser/` — конфигурация FileBrowser для просмотра и прослушивания аудиозаписей
* `monitoring/` — `docker-compose` и конфигурация Prometheus и Grafana
* `scripts/render.sh` — генерация рабочих конфигов из шаблонов и переменных окружения через `envsubst`
* `.env.example` — пример переменных окружения

## Развёртывание

### 1. Подготовка окружения

```bash
git clone https://github.com/EgorLukonin/self-hosted-gsm-pbx.git
cd self-hosted-gsm-pbx
cp .env.example .env
nano .env
```

### 2. Генерация конфигов через `scripts/render.sh`

Скрипт `scripts/render.sh` подставляет значения переменных из `.env` в шаблоны через `envsubst` и формирует рабочие конфигурационные файлы. Готовые конфиги и файл `.env` не попадают в репозиторий согласно правилам `.gitignore`.

```bash
chmod +x scripts/render.sh
./scripts/render.sh
```

При изменении параметров в `.env` или в шаблонах запускайте `./scripts/render.sh` повторно.

### 3. Запуск и проверка

```bash
docker compose -f monitoring/docker-compose.yml up -d
sudo asterisk -rx "core reload"
sudo asterisk -rx "dongle show devices"
sudo asterisk -rx "pjsip show endpoints"
```

* GSM-модем виден в выводе `dongle show devices` и зарегистрирован в сотовой сети
* Оба внутренних SIP-абонента зарегистрированы, работают входящие вызовы из внешней сети и исходящие звонки во внешнюю сеть, вызовы записываются и открываются в FileBrowser
* Метрики поступают в Prometheus и отображаются в Grafana
