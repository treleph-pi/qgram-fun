# QGram Desktop (native)

![QGram native login](docs/native-login.png)

Нативный desktop-клиент QGram на базе **Telegram Desktop 7.5.3** (C++/Qt).
Это не веб-обёртка: приложение собирается из исходников `telegramdesktop/tdesktop`
с патчем QGram и подключается к MTProto-серверу QGram напрямую.

- **Сервер:** `178.236.248.60:5222` (DC 2)
- **Ключ:** QGram MTProto RSA public key
- **Вход:** e-mail + 6-значный код QGram; токен импортируется через
  `auth.importWebTokenAuthorization` в нативную MTProto-сессию.
- **Платформы:** Linux x86_64 (Arch pacman / AppImage / tar.gz). Windows x64
  installer is being rebuilt by GitHub Actions and will be listed after smoke checks.

## Скачать

Актуальные Linux загрузки опубликованы на https://qgram.fun/.

| Платформа | Файл |
|---|---|
| Linux AppImage | [QGram-Desktop-2.0.1-linux-x86_64.AppImage](https://qgram.fun/downloads/QGram-Desktop-2.0.1-linux-x86_64.AppImage) |
| Linux tar.gz | [QGram-Desktop-2.0.1-linux-x86_64.tar.gz](https://qgram.fun/downloads/QGram-Desktop-2.0.1-linux-x86_64.tar.gz) |
| Arch Linux | [qgram-desktop-2.0.1-1-x86_64.pkg.tar.zst](https://qgram.fun/downloads/qgram-desktop-2.0.1-1-x86_64.pkg.tar.zst) |

### Arch Linux

```bash
curl -LO https://qgram.fun/downloads/qgram-desktop-2.0.1-1-x86_64.pkg.tar.zst
sudo pacman -U qgram-desktop-2.0.1-1-x86_64.pkg.tar.zst
qgram-desktop
```

Пакет ставит `/opt/qgram-desktop/qgram-desktop`, симлинк `/usr/bin/qgram-desktop`,
`.desktop`-файл и иконку. Зависимости — GTK3/GLib/X11/audio, как у Telegram Desktop.

### AppImage / tar.gz

```bash
chmod +x QGram-Desktop-2.0.1-linux-x86_64.AppImage
./QGram-Desktop-2.0.1-linux-x86_64.AppImage
```

В tar.gz: `curl -LO https://qgram.fun/downloads/QGram-Desktop-2.0.1-linux-x86_64.tar.gz`, распаковать архив и запустить `./qgram-desktop`.

## Что изменено относительно Telegram Desktop

Патч `patches/0001-qgram-native.patch` (pinned upstream commit
`2ace1e894515be4cf8c9e9c69347346404effe42`, tdesktop 7.5.3):

1. **DC endpoint** — в `mtproto_dc_options.cpp` оставлен DC 2 →
   `178.236.248.60:5222`, IPv6-варианты отключены.
2. **RSA key** — встроенный Telegram-ключ заменён на QGram
   `qgram-mtproto.pub.pem`.
3. **QGram login** — новый экран `intro/intro_qgram.cpp`:
   e-mail → `POST https://qgram.fun/api/qgram/auth/email/send-code` →
   код → `email/verify-code` (или регистрация через `email/sign-up`) →
   для новой регистрации сначала показывает одноразовые recovery-коды, затем
   `mtproto_ticket` → нативный `auth.importWebTokenAuthorization`.
4. **Брендинг** — QGram Desktop, свои иконки, заголовок окна, версия 2.0.1.
5. **Совместимость сборки** — отключён AV1 в tgcalls (в образе нет SVD-AV1),
   `DESKTOP_APP_DISABLE_AUTOUPDATE=ON`.

## Сборка Linux

Требуется Docker, ~20 ГБ свободного места, API credentials QGram.

```bash
git clone https://github.com/treleph-pi/qgram-fun.git
cd qgram-fun
export QGRAM_API_ID=...      # QGram platform api_id
export QGRAM_API_HASH=...    # QGram platform api_hash
JOBS=4 scripts/build-linux.sh
scripts/package-linux.sh
```

`build-linux.sh` клонирует upstream tdesktop на закреплённый SHA, применяет патч,
собирает официальный образ `ghcr.io/telegramdesktop/tdesktop/centos_env:latest`
(с добавлением `ada`/`protobuf`) и запускает CMake/Ninja внутри него.

Готовый бинарник: `build/tdesktop/out/Release/Telegram`.

### Почему не полный fork в репозитории

Исходники tdesktop — сотни мегабайт с submodules. Здесь хранится воспроизводимый
патч и скрипты; upstream фиксируется по SHA. Это позволяет обновлять ядро
tdesktop без потери QGram-изменений.

## Windows

### Windows build

The Windows x64 installer and portable ZIP are not available yet. The workflow is
being checked at https://github.com/treleph-pi/qgram-fun/actions.

### Сборка на Windows

Windows-сборка выполняется на `windows-latest` в GitHub Actions
(`.github/workflows/windows-native.yml`): Visual Studio 2022, Python 3.10,
`Telegram\build\prepare\win.bat` (с `SKIP_DUMPSYMS=1` и кэшированием `../Libraries`),
`msbuild` и Inno Setup (`setup.iss`). Готовый `Telegram.exe` переименовывается в
`QGram Desktop.exe`, упаковывается в portable ZIP и компилируется в установщик EXE.

Локально на Windows:

```bat
git clone --recursive https://github.com/treleph-pi/qgram-fun.git
cd qgram-fun
git clone https://github.com/telegramdesktop/tdesktop.git ..\tdesktop
git -C ..\tdesktop checkout 2ace1e894515be4cf8c9e9c69347346404effe42
git -C ..\tdesktop submodule update --init --recursive
git -C ..\tdesktop apply ..\patches\0001-qgram-native.patch
git -C ..\tdesktop apply ..\patches\0002-qgram-email-totp.patch
cd ..\tdesktop
Telegram\build\prepare\win.bat
cd Telegram
configure.bat x64 -D TDESKTOP_API_ID=%QGRAM_API_ID% -D TDESKTOP_API_HASH=%QGRAM_API_HASH%
msbuild ..\out\Telegram.sln /m /p:Configuration=Release /p:Platform=x64
```

## Проверка

- Linux: приложение запускается, показывает нативный экран QGram, форму
  e-mail/код и подключается к `178.236.248.60:5222`.
- Arch: пакет установлен в чистом `archlinux:latest`, окно создаётся под Xvfb.
- AppImage: собран и запущен под Xvfb.
- Patch применяется к чистому upstream SHA (`git apply --check`).

## Лицензия

GPL-3.0-or-later, как у Telegram Desktop. См. `LICENSE` и
`THIRD_PARTY_NOTICES.md`.
