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

### 1. Подготовка окружения

```bash
git clone [https://github.com/EgorLukonin/self-hosted-gsm-pbx.git](https://github.com/EgorLukonin/self-hosted-gsm-pbx.git)
cd self-hosted-gsm-pbx
cp .env.example .env
nano .env