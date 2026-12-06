Собрать образ 
```
sudo docker build --no-cache -t my-3proxy:debian13 .
```
Запустить контейнер
```
sudo docker run -d \
  --name 3proxy \
  --restart unless-stopped \
  -p 127.0.0.1:3128:3128 \
  -v "$PWD/xray-config.json:/etc/xray/config.json:ro" \
  my-3proxy:debian13
```

Проверить свой внешний IP
```
curl -x http://user:StrongPassword123@127.0.0.1:3128 https://ifconfig.me
```
