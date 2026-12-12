# Day Board — быстрый старт

Эта страница открывается из состояния «Ключ новостного API не настроен».
Основная документация — `README.md` в корне репозитория.

## 1. Установите зависимости

```bash
cd day_board
flutter pub get
```

## 2. Получите ключ Currents API

1. Откройте <https://currentsapi.services/en>.
2. Зарегистрируйтесь через **Sign up**.
3. Подтвердите почту.
4. В Dashboard скопируйте **API key**.

Бесплатный тариф: 250 запросов в день, 20 статей за запрос.

## 3. Создайте `keys.json`

В корне проекта есть `keys.json` (он в `.gitignore`). Вставьте ключ:

```json
{
  "CURRENTS_API_KEY": "вставьте_ключ_Currents",
  "HOROSCOPE_BACKEND_URL": "http://localhost:8082"
}
```

Второй ключ необязателен: это адрес локального Java-бэкенда гороскопа.

## 4. Запустите гороскоп

Гороскоп собирается из FreeHoroscopeAPI и переводится локальным
LibreTranslate через Java-бэкенд.

Терминал 1 — LibreTranslate:

```bash
cd server
./scripts/start-libretranslate.sh
```

Первый запуск скачивает модели английский ↔ русский. Порт — **5001**, потому
что 5000 на macOS часто занят AirPlay.

Терминал 2 — Java-бэкенд:

```bash
cd server
./mvnw package
java -jar target/dayboard-server.jar
```

Бэкенд слушает **8082**. Проверка: `curl http://localhost:8082/health`.

## 5. Запустите проект

```bash
flutter run -d chrome --web-port=5173 \
  --dart-define-from-file=keys.json
```

`--dart-define-from-file` читается при запуске или сборке. Если вы открываете
готовый `build/web`, пересоберите его с ключами.

## 6. Соберите веб-версию

```bash
flutter build web --dart-define-from-file=keys.json
```

Ключи не коммитятся. В браузере ключ Currents виден в запросах — для тестового
приложения это ожидаемо.

## Если не работает

- **Нет новостей** — проверьте `CURRENTS_API_KEY` и дневной лимит.
- **Гороскоп: «Нет соединения»** — не запущен бэкенд на 8082.
- **Гороскоп на английском с пометкой** — не запущен LibreTranslate на 5001.
- **Первый перевод долгий** — скачивается модель перевода.

Подробные инструкции и переменные окружения — в `README.md`.
