# PastelGarden Widgets

Набор виджетов рабочего стола macOS с генеративным пастельным ASCII-артом (`PastelGarden #1`, `#2`, `#3` в размерах `Small`, `Medium`, `Large` — всего 9 настраиваемых виджетов), приложением настроек и **новогодним обновлением v1.2.0**.

---

## Быстрая установка (macOS 14+, Apple Silicon & Intel)

### Способ 1: В одну команду в Терминале (самый простой)
Скачивает последний универсальный релиз, снимает quarantine, регистрирует WidgetKit-расширение в системе и открывает окно настроек:
```zsh
curl -fsSL https://raw.githubusercontent.com/qkar1m5k/PastelGardenWidgets/main/install.sh | zsh
```

### Способ 2: Из GitHub Releases
1. Скачайте `PastelGardenWidgets-macOS-Universal.zip` со страницы [Releases](https://github.com/qkar1m5k/PastelGardenWidgets/releases/latest).
2. Распакуйте архив и перетащите `PastelGardenWidgets.app` в `/Applications` (или запустите `Install PastelGardenWidgets.command` из архива).
3. Если ставите вручную, выполните в Терминале (для снятия quarantine и регистрации виджета):
   ```zsh
   xattr -dr com.apple.quarantine /Applications/PastelGardenWidgets.app
   /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f /Applications/PastelGardenWidgets.app
   pluginkit -a /Applications/PastelGardenWidgets.app/Contents/PlugIns/PastelGardenWidgetExtension.appex
   open /Applications/PastelGardenWidgets.app
   ```

### Способ 3: Сборка из исходников
Требуются Xcode Command Line Tools (`xcode-select --install`):
```zsh
git clone https://github.com/qkar1m5k/PastelGardenWidgets.git
cd PastelGardenWidgets
./build.sh              # нативная сборка под текущий Mac
./build.sh --universal  # универсальная сборка arm64 + x86_64
./build.sh --release    # сборка + архив build/PastelGardenWidgets-macOS-Universal.zip
```

---

## Что нового в v1.2.0

- **Настройка цвета и прозрачности каждой плитки**: для каждого из 9 виджетов можно оставить фон текущей палитры (`Palette`), выбрать один из быстрых цветовых пресетов или любой цвет через `ColorPicker`, а также настроить прозрачность фона плитки от `0%` до `100%` (в превью сразу виден эффект поверх подложки).

## Что нового в v1.1.0 (Новогодний апдейт)

- **Убраны устаревающие часы** (которые отставали из-за редкого обновления WidgetKit) — теперь на виджетах отображается **статичная и всегда актуальная информация**: дата, день недели, название арта, палитра или обратный отсчёт до Нового года.
- **Окно настроек на SwiftUI** при запуске `PastelGardenWidgets.app` (и фирменная иконка приложения):
  - Независимая настройка **каждого из 9 виджетов** (`#1`, `#2`, `#3` × `Small`, `Medium`, `Large`): выбор конкретного арта или авто-режима, палитры и типа данных (`Date & Art Name`, `Date Only`, `Art Name Only`, `New Year Countdown & Art`, `Palette & Art Name`, `Pure Art`).
  - Живой предпросмотр выбранного виджета прямо в окне.
  - **Новогодний режим** (`New Year Mode`): 15 праздничных ASCII-артов (ёлки, снежинки, снеговик, часы 12:00, салют, шампанское, подарок, венок, шары, снежный шар, домик, свеча).
  - **Статичные снежинки** (`Static Snowflakes`): отдельный переключатель, добавляющий снежинки вокруг арта на виджетах.
  - **2 зимние палитры**: `Winter Frost` и `Evergreen & Champagne`.

---

## Добавление виджетов на рабочий стол

1. Нажмите **правой кнопкой мыши** на рабочем столе (или откройте Центр уведомлений).
2. Выберите **Изменить виджеты…** (`Edit Widgets…`).
3. Найдите **PastelGarden** и добавьте нужные слоты (`#1`, `#2`, `#3`) в размерах `Small`, `Medium` или `Large`.
4. Настройте каждый из 9 виджетов в приложении `PastelGardenWidgets.app`.

---

## Информация для ИИ-агента (Machine-Readable Summary)

```yaml
app_name: PastelGardenWidgets.app
app_bundle_id: com.pastelgarden.widgets
extension_name: PastelGardenWidgetExtension.appex
extension_bundle_id: com.pastelgarden.widgets.extension
extension_point: com.apple.widgetkit-extension
min_macos: "14.0"
architectures: [arm64, x86_64]
install_path: /Applications/PastelGardenWidgets.app
settings_file: ~/Library/Containers/com.pastelgarden.widgets.extension/Data/Library/Application Support/PastelGardenWidgets/settings.json
build_command: ./build.sh --universal
release_command: ./build.sh --release
```

- **Проверка регистрации**: `pluginkit -m -v | grep pastelgarden`
- **Важно**: НЕ убивать `WindowServer` или `Dock` — виджеты подхватываются через `lsregister`, `pluginkit` и `WidgetCenter.shared.reloadAllTimelines()`.

---

## Удаление

```zsh
pluginkit -r /Applications/PastelGardenWidgets.app/Contents/PlugIns/PastelGardenWidgetExtension.appex 2>/dev/null || true
rm -rf /Applications/PastelGardenWidgets.app
```
