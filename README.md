# Все делается учебных целях, ответственность несете вы сами

# Генератор конфигов Cloudflare WARP для AmneziaVPN/AmneziaWG
Не стоит выполнять скрипты локально, так как РКН заблокировал запросы для получения конфигурации, но скрипт дает возможность попробовать это сделать. Вместо этого лучше запускать их на удалённых серверах. 

### Вариант 1: GitHub Codespaces
1. Перейдите по ссылке: https://github.com/kotikme/awgcfgs/codespaces
2. Войдите в GitHub.
3. Нажмите **`Create codespace on main`**
4. Дождитесь, пока среда загрузится. Это может занять 10-30 секунд.
5. Если внизу экрана не появился терминал, нажмите в верхнем меню Терминал -> Создать терминал. Затем вставьте в терминал команду (Shift + Insert):
```bash
bash awgwarpgen.sh
```
6. После того как конфиг сгенерируется, он будет сохранён в `warp.conf`. В левом меню с файлами нажмите правой кнопкой мыши на `warp.conf` и выберите "Скачивание".
Также вы можете скопировать конфиг из терминала и вставить его в новый текстовый файл. Либо, чтобы скачать его файлом, выделите ссылку и нажмите Ctrl + Shift + C, затем вставьте её в адресную строку браузера.

### Вариант 2: Локально
### Для Linux (Debian/Ubuntu, Arch, Fedora, openSUSE, Alpine)

1. Откройте терминал.

2. Установите git (если ещё нет):
```bash
Debian/Ubuntu:
sudo apt install git

Arch:
sudo pacman -S git

Fedora:
sudo dnf install git
```
Склонируйте репозиторий:
```bash
git clone https://github.com/kotikme/awgcfgs
cd awgcfgs
```
4. Запустите скрипт:
```bash
chmod +x awgwarpgen.sh
./awgwarpgen.sh
```
5. Скрипт сам определит ваш пакетный менеджер и предложит установить нужные утилиты (wireguard-tools, jq, curl). После установки ответьте на вопросы в меню. Готовый конфиг появится в файле warp.conf в текущей папке.
### Для Windows
1. Установите [WSL](https://learn.microsoft.com/ru-ru/windows/wsl/install) (если ещё не установлен) для простоты выбрав Ubuntu и перезагрузите пк.
2. Следуйте инструкции для Linux

Импортируйте файл в [AmneziaVPN](https://github.com/amnezia-vpn/amnezia-client) или AmneziaWG:

Облегчённые клиенты и компоненты только для модифицированного протокола WireGuard (импорт готовых `.conf`-файлов, подходят для старых ОС):

[amneziawg-windows-client](https://github.com/amnezia-vpn/amneziawg-windows-client) — клиент для Windows.

[amneziawg-android](https://github.com/amnezia-vpn/amneziawg-android) — клиент для Android (APK в разделе *Releases*).

[amneziawg-apple](https://github.com/amnezia-vpn/amneziawg-apple) — клиент для iOS и macOS.

[amneziawg-go](https://github.com/amnezia-vpn/amneziawg-go) — userspace-реализация на Go (Linux, macOS, Windows).

[amneziawg-linux-kernel-module](https://github.com/amnezia-vpn/amneziawg-linux-kernel-module) — модуль ядра Linux.

Так же можно воспользоваться [сайтом](https://amnezia.org), [зеркалом](https://storage.googleapis.com/amnezia/amnezia.org) или установить при помощи пакетного менеджера (для Linux), название пакета может отличаться в зависимости от дистрибутива.

# Частые ошибки в приложениях AmneziaWG

## Две запятые подряд: ","

По какой-то причине конфиг сгенерировался неверно. Удалите его, попробуйте сгенерировать заново другим способом или скачайте уже рабочий.

## Название туннеля недействительно: "WARP (1)"

Переименуйте файл .conf: в его имени не должно быть пробелов и скобок.

## Неверный ключ для секции [Interface]: "s1"

Импортировать конфиг WARP нужно не в WireGuard, а в AmneziaWG или AmneziaVPN!

## Неправильное имя

В мобильном приложении AmneziaWG название конфига должно быть не длиннее 15 символов.

## Включить обфускацию WireGuard

Если в конфиге отсутствуют значения S1 и S2, AmneziaVPN не даст подключиться к нему и предложит включить обфускацию. Приложение AmneziaWG умеет читать такие сломанные конфиги, но использовать их всё равно не рекомендуется.

## На Linux пропадает интернет при подключении

Попробуйте установить и запустить системную службу управления DNS

На примере Arch Linux на котором чаще всего встречается проблема
```bash
sudo pacman -S systemd-resolvconf
sudo systemctl enable --now systemd-resolved
```

В Ubuntu и Fedora служба systemd-resolved уже работает из коробки, но если все же вылетела `resolvconf: command not found` на Ubuntu попробуйте:
```bash
sudo apt install -y openresolv
```

## Unable to create Wintun interface

### Решение 1: Удаление записи в реестре
1.  Откройте "Редактор реестра" в Windows. Его можно найти в поиске, либо выполнить команду `regedit` через командную строку.
2.  Перейдите в **HKEY_CLASSES_ROOT** -> **CLSID**. Найдите и удалите раздел `{3d09c1ca-2bcc-40b7-b9bb-3f3ec143a87b}`.
3.  Перезапустите приложение AmneziaWG.

### Решение 2: Переустановка AmneziaWG от имени администратора:

1.  Удалите AmneziaWG в "Программах и компонентах".
2.  Скопируйте полный путь к .msi файлу установщика AmneziaWG. Для этого, **удерживая Shift**, нажмите правой кнопкой мыши по нему -> Копировать как путь.
3.  Откройте командную строку от имени администратора.
4.  Вставьте в командную строку скопированный путь, нажав по ней правой кнопкой мыши, и нажмите Enter.

Таким образом, MSI-файл будет открыт от имени администратора. Возможно, это решит проблему.

### Решение 3: Удаление драйвера wintun:

1.  Удалите AmneziaWG в "Программах и компонентах".
2.  Откройте командную строку от имени администратора.
3.  Выполните команды:
    ```bat
    dism /online /get-drivers /format:table > drivers.txt
    notepad drivers.txt
    ```
4.  Найдите `wintun.inf`. Нужен соответствующий ему oem-номер. В моём случае это `oem7.inf`:
    <img width="499" height="453" alt="изображение" src="https://github.com/user-attachments/assets/7bdf6537-0705-419a-8413-7d6c1afc1e01" />
5.  Выполните команду для его удаления:
    ```bat
    pnputil.exe /d oem7.inf
    ```
    Вместо 7 подставьте номер, который соответствует wintun.inf в вашем блокноте!
6.  Скопируйте полный путь к .msi файлу установщика AmneziaWG. Для этого, **удерживая Shift**, нажмите правой кнопкой мыши по нему -> Копировать как путь.
7.  Вставьте в командную строку скопированный путь, просто нажав по ней правой кнопкой мыши, нажмите Enter. Установите AmneziaWG.

### Решение 4: AmneziaVPN вместо AmneziaWG

Приложение AmneziaVPN полностью поддерживает конфиги протокола AmneziaWG.

## Не работают соединения к локальной сети

Откройте конфигурационный файл для редактирования:

<img width="503" height="264" alt="изображение" src="https://github.com/user-attachments/assets/f6d40d6e-7148-4e44-978c-c636ec0260bc" />

Снимите галочку "Блокировать нетуннелированный трафик".

## Failed to set IPv4: error: Destination address required на macOS

Удалите IPv6-адрес из файла конфигурации.

# Спасибо [ImMALWARE](https://github.com/ImMALWARE) за оригинальный репозиторий что был источником вдохновения.

Генерить конфиги в его версии можно [тут](https://github.com/ImMALWARE/bash-warp-generator), если моя версия скрипта не хочет работать.
