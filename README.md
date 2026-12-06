# Docker 3proxy + Xray Reality

Локальный прокси-контейнер на базе Debian 13, который предоставляет HTTP прокси через 3proxy и направляет локальный трафик HTTP до внешнего сервера Xray с протоколом VLESS + REALITY.

## Возможности
- HTTP прокси на порту `3128`
- Аутентификация пользователей 3proxy
- Клиент Xray внутри контейнера
- Подключение к внешнему Xray Reality-серверу
- Вынос настроек Xray в отдельный файл `xray-config.json`
- Публикация прокси только на `127.0.0.1` для локального использования
- Простая сборка и перезапуск через Docker

## Как работает
```text
Браузер / FoxyProxy
        |
        | HTTP-прокси, порт 3128
        v
Контейнер Docker: 3proxy
        |
        | локальный SOCKS5, порт 10808
        v
Xray (VLESS + REALITY)
        |
        v
Внешний Xray-сервер
```

3proxy принимает запросы браузера на порту `3128`, передаёт их в локальный SOCKS5-интерфейс Xray на порту `10808`, а Xray устанавливает соединение с внешним сервером по VLESS + REALITY.
## Структура проекта

```text
my-3proxy/
├── Dockerfile
├── start.sh
├── 3proxy.cfg
└── xray-config.json
```

- `Dockerfile` — собирает образ с 3proxy и Xray на базе Debian 13.
- `start.sh` — запускает Xray и 3proxy в одном контейнере.
- `3proxy.cfg` — настройки локального HTTP-прокси и пользователей.
- `xray-config.json` — параметры подключения к внешнему Xray Reality-серверу.

## Быстрый старт

### 1. Собрать образ
```bash
sudo docker build --no-cache -t my-3proxy:debian13 .
```

### 2. Запустить контейнер
```bash
sudo docker run -d \
  --name 3proxy \
  --restart unless-stopped \
  -p 127.0.0.1:3128:3128 \
  -v "$PWD/xray-config.json:/etc/xray/config.json:ro" \
  my-3proxy:debian13
```

### 3. Проверить работу
```bash
curl -x http://user:ВАШ_ПАРОЛЬ@127.0.0.1:3128 [https://ifconfig.me](https://ifconfig.me)
```

Если команда вернёт IP внешнего Xray-сервера, трафик проходит через Reality.

## Настройка 3proxy
Пример `3proxy.cfg`:

```cfg
auth strong
users user:CL:ВАШ_ПАРОЛЬ

allow *
parent 500 socks5 127.0.0.1 10808

proxy -p3128
```

- `user` — логин для подключения к прокси.
- `ВАШ_ПАРОЛЬ` — пароль прокси.
- `3128` — порт HTTP/HTTPS-прокси.
- `10808` — локальный SOCKS5-порт Xray внутри контейнера.

## Настройка Xray Reality
В файле `xray-config.json` укажите параметры вашего внешнего сервера:

```json
{
  "address": "ИП АДРЕСС СЕРВЕРА",
  "port": 443,
  "id": "ВАШ_UUID",
  "serverName": "www.apple.com (адрес маскировки под сайт)",
  "publicKey": "ПУБЛИЧНЫЙ КЛЮЧ",
  "shortId": ""
}
```
## Использование в FoxyProxy
В FoxyProxy (или другом плагине клиенте http прокси) создайте:

| Параметр | Значение |
|---|---|
| Proxy Type | HTTP |
| Host | `127.0.0.1` |
| Port | `3128` |
| Username | `user` |
| Password | ваш пароль из `3proxy.cfg` |

Для работы через Xray выбирайте тип **HTTP**, а не SOCKS5: 3proxy принимает HTTP-прокси-подключения и уже направляет трафик в Xray.
## Полезные команды
Посмотреть логи:

```bash
sudo docker logs -f 3proxy
```

Проверить конфигурацию 3proxy:
```bash
sudo docker exec 3proxy cat /etc/3proxy/3proxy.cfg
```

Проверить конфигурацию Xray:
```bash
sudo docker exec 3proxy cat /etc/xray/config.json
```

Перезапустить после изменения `xray-config.json`:
```bash
sudo docker restart 3proxy
```

Полностью пересоздать контейнер:
```bash
sudo docker rm -f 3proxy
sudo docker run -d \
  --name 3proxy \
  --restart unless-stopped \
  -p 127.0.0.1:3128:3128 \
  -v "$PWD/xray-config.json:/etc/xray/config.json:ro" \
  my-3proxy:debian13
```

## Лицензия
Проект распространяется по лицензии [MIT](LICENSE).
