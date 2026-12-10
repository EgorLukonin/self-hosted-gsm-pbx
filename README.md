# Self-Hosted GSM PBX & Call Recording

Домашний проект IP-АТС на базе **Asterisk** (Ubuntu 24.04 LTS) с модулем **chan_dongle** для GSM-шлюза, двумя абонентами (аппаратный телефон и софтфон), записью разговоров с доступом через **FileBrowser** и **мониторингом** на базе Prometheus и Grafana.

## Сетевая топология

![Схема сети](docs/topology.pdf)

## Состав проекта

- `asterisk/` - шаблоны и конфиги Asterisk (`pjsip`, `extensions`, `dongle`) для двух внутренних абонентов, исходящих/входящих звонков через GSM-модем и записи разговоров.
- `filebrowser/` - конфигурация FileBrowser для просмотра и прослушивания аудиозаписей звонков.
- `monitoring/` - `docker-compose` и конфигурация Prometheus/Grafana
- `scripts/render.sh` - скрипт генерации конфигов из `.env` с помощью `envsubst`.
- `.env.example` - пример файла переменных окружения.
