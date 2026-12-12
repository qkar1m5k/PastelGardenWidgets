# PastelGarden Widgets

Набор виджетов рабочего стола macOS с генеративным пастельным ASCII-артом и часами (`PastelGarden #1`, `#2`, `#3` в размерах Small, Medium, Large).

---

## Информация для ИИ-агента (Machine-Readable Summary)

```yaml
app_name: PastelGardenWidgets.app
app_bundle_id: com.pastelgarden.widgets
extension_name: PastelGardenWidgetExtension.appex
extension_bundle_id: com.pastelgarden.widgets.extension
extension_point: com.apple.widgetkit-extension
min_macos: "14.0"
install_path: /Applications/PastelGardenWidgets.app
build_command: ./build.sh
dependencies: Xcode Command Line Tools (swiftc, codesign, pluginkit, lsregister)
widget_kinds:
  - com.pastelgarden.widgets.ascii.1
  - com.pastelgarden.widgets.ascii.2
  - com.pastelgarden.widgets.ascii.3
```

- **Установка готового `.app` из архива**:
  1. Скопировать `PastelGardenWidgets.app` в `/Applications/PastelGardenWidgets.app`.
  2. Снять quarantine: `xattr -dr com.apple.quarantine /Applications/PastelGardenWidgets.app`.
  3. Зарегистрировать приложение и WidgetKit-расширение:
     ```zsh
     /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f /Applications/PastelGardenWidgets.app
     pluginkit -a /Applications/PastelGardenWidgets.app/Contents/PlugIns/PastelGardenWidgetExtension.appex
     open -g /Applications/PastelGardenWidgets.app
     ```
- **Сборка из исходников** (предпочтительно на другом Mac / другой архитектуре):
  Запустить `./build.sh` — соберёт `.appex` и `.app`, подпишет inside-out с `WidgetExtension/Entitlements.plist`, установит в `/Applications/` и выполнит `lsregister` + `pluginkit`.
- **Проверка регистрации**: `pluginkit -m -v | grep pastelgarden`.
- **Важно**: НЕ убивать `WindowServer` или `Dock` — виджеты подхватываются через `lsregister`, `pluginkit` и разовый запуск `.app`.

---

## Установка (для человека)

### Требования
- macOS 14.0 (Sonoma) или новее.

### Способ 1: Готовое приложение (быстрый)
1. Распакуйте архив.
2. Перетащите `PastelGardenWidgets.app` в папку **Программы** (`/Applications`).
3. Откройте Терминал и выполните (нужно, чтобы macOS разрешила запуск и зарегистрировала виджеты):
   ```zsh
   xattr -dr com.apple.quarantine /Applications/PastelGardenWidgets.app
   /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f /Applications/PastelGardenWidgets.app
   pluginkit -a /Applications/PastelGardenWidgets.app/Contents/PlugIns/PastelGardenWidgetExtension.appex
   open /Applications/PastelGardenWidgets.app
   ```
   *(Само приложение фоновое — окна не появятся, это нормально.)*

### Способ 2: Сборка из исходников (рекомендуется для другого Mac / Intel)
Требуются Xcode Command Line Tools (`xcode-select --install`):
```zsh
cd PastelGardenWidgets
chmod +x build.sh
./build.sh
open /Applications/PastelGardenWidgets.app
```

---

## Добавление виджетов на рабочий стол

1. Нажмите **правой кнопкой мыши** на рабочем столе (или откройте Центр уведомлений).
2. Выберите **Изменить виджеты…** (Edit Widgets…).
3. Найдите **PastelGarden** в списке.
4. Доступны 3 независимых слота (`PastelGarden #1`, `PastelGarden #2`, `PastelGarden #3`) и 3 размера (`Small`, `Medium`, `Large`) — каждый слот генерирует свой узор и обновляется по таймлайну каждые 5 минут.

---

## Устранение неполадок и удаление

- **Виджеты не появляются в списке**:
  1. Убедитесь, что `PastelGardenWidgets.app` лежит именно в `/Applications/`, а не в «Загрузках».
  2. Проверьте регистрацию плагина:
     ```zsh
     pluginkit -m -v | grep pastelgarden
     ```
  3. Если пусто — пересоберите через `./build.sh` и запустите `open /Applications/PastelGardenWidgets.app`.

- **Удаление**:
  ```zsh
  pluginkit -r /Applications/PastelGardenWidgets.app/Contents/PlugIns/PastelGardenWidgetExtension.appex 2>/dev/null || true
  rm -rf /Applications/PastelGardenWidgets.app
  ```
