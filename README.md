
Скачать пакет
```
brew install cdrtools
```

Туннель если вы применяете манифест с хоста

```
ssh -N -L 16509:/var/run/libvirt/libvirt-sock -J jump@168.113.195.7 student@10.10.0.17
```

Открыть туннель до nginx
```
ssh -N -L 8080:192.168.122.146:8080 -J jump@168.113.195.7 student@10.10.0.17
```