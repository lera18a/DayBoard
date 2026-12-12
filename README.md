# Day Board

> **История общения в PDF:** [docs/ai-history/day-board-conversation.pdf](docs/ai-history/day-board-conversation.pdf)

Персональный веб-дашборд: профиль, календарь с событиями, ежедневные привычки,
новости и развлекательные карточки.

## Что уже работает

- Профиль: имя, дата рождения, возраст, западный зодиак, интересы.
- Календарь: месяц, выбор дня, события с цветом и временем, события дня.
- Привычки: ежедневные отметки, история за 30 дней, серия.
- Новости: реальные статьи Currents API, кэш, персонализация по интересам и
  оценкам, причины выбора и топ-20 с подгрузкой.
- Развлечения: гороскоп FreeHoroscopeAPI с переводом на русский, установка
  дня, 78 карт Таро и кубик — только на сегодня, с дисклеймером и правилами.
- Тёплая бежевая светлая тема и тёмная тема с переключателем в шапке.
- Переключение языка RU/EN в шапке с сохранением выбора.
- ru/en локализация и адаптивная вёрстка.

## Как устроен гороскоп

```text
Flutter web (порт 5173)
        |
        v
Java-бэкенд (порт 8082)  GET /api/horoscope?sign=leo&lang=ru
        |
        +--> FreeHoroscopeAPI (английский текст)
        |
        +--> LibreTranslate (английский -> русский)
        |
        v
JSON на русском + кэш
```

- FreeHoroscopeAPI не требует ключа и отдаёт только английский текст.
- Java-бэкенд переводит текст через локальный LibreTranslate и кэширует ответы
  по паре «знак + язык» на 6 часов.
- Если перевод недоступен, бэкенд возвращает английский текст с
  `"translated": false`. Приложение показывает пометку «Перевод недоступен —
  показан английский текст».
- В плитке гороскопа есть обязательная ссылка **Powered by FreeHoroscopeAPI**.

## Скриншоты

| Светлая тема · RU | Светлая тема · EN |
| --- | --- |
| ![Дашборд Day Board на русском](docs/screenshots/dashboard-light-ru.png) | ![Day Board dashboard in English](docs/screenshots/dashboard-light-en.png) |

**Тёмная тема · форма нового события**

![Новое событие в тёмной теме](docs/screenshots/new-event-dark.png)

## История работы

[История общения и решений в PDF](docs/ai-history/day-board-conversation.pdf)

## Требования

- Flutter 3.50+ (Dart 3.14+)
- Java 21+ (для бэкенда; подойдёт JDK 21 или новее)
- Python 3.10+ (для локального LibreTranslate)
- Chrome для веб-запуска
- Ключ Currents API (бесплатный тариф)
- Интернет при первом запуске LibreTranslate — скачиваются модели перевода

Ключ для гороскопа не нужен: FreeHoroscopeAPI работает без авторизации.

## Быстрый старт

### 1. Установите зависимости Flutter

```bash
flutter pub get
```

### 2. Получите ключ Currents API

1. Откройте <https://currentsapi.services/en>.
2. Нажмите **Sign up** и зарегистрируйтесь.
3. Подтвердите почту.
4. Откройте личный кабинет / Dashboard.
5. Скопируйте **API key**.

### 3. Создайте `keys.json`

В корне проекта лежит `keys.json` (он в `.gitignore`). Укажите ключ новостей и
адрес бэкенда:

```json
{
  "CURRENTS_API_KEY": "вставьте_ключ_Currents",
  "HOROSCOPE_BACKEND_URL": "http://localhost:8082"
}
```

`HOROSCOPE_BACKEND_URL` можно не указывать — по умолчанию используется
`http://localhost:8082`.

### 4. Запустите LibreTranslate

Откройте отдельный терминал:

```bash
cd server
./scripts/start-libretranslate.sh
```

Скрипт при первом запуске создаст виртуальное окружение
`server/.libretranslate-venv`, установит LibreTranslate и скачает модели
английский ↔ русский. Это занимает несколько минут и требует интернета.
Оставьте терминал открытым.

Проверка перевода:

```bash
curl -X POST http://localhost:5001/translate \
  -H 'Content-Type: application/json' \
  -d '{"q":"Hello","source":"en","target":"ru","format":"text"}'
```

Ожидаемый ответ: `{"translatedText":"Привет"}`.

> На macOS порт 5000 часто занят AirPlay Receiver, поэтому по умолчанию
> используется **5001**. Другой порт можно задать так:
> `LIBRETRANSLATE_PORT=5002 ./scripts/start-libretranslate.sh` и затем
> `LIBRETRANSLATE_URL=http://localhost:5002 java -jar ...`.

Ручной запуск без скрипта:

```bash
cd server
python3 -m venv .libretranslate-venv
.libretranslate-venv/bin/pip install --upgrade pip
.libretranslate-venv/bin/pip install "libretranslate>=1.9,<2"
.libretranslate-venv/bin/libretranslate \
  --host 127.0.0.1 --port 5001 --load-only en,ru
```

### 5. Запустите Java-бэкенд

Откройте ещё один терминал:

```bash
cd server
./mvnw package
java -jar target/dayboard-server.jar
```

Бэкенд слушает **порт 8082** (8080 и 8081 не используются, чтобы не
конфликтовать с другими сервисами). Проверка:

```bash
curl http://localhost:8082/health
curl 'http://localhost:8082/api/horoscope?sign=leo&lang=ru'
```

Ответ гороскопа:

```json
{
  "sign": "leo",
  "date": "2026-12-12",
  "period": "daily",
  "horoscope": "Сегодня Львы могут...",
  "sourceLanguage": "en",
  "translated": true,
  "attribution": {
    "text": "Powered by FreeHoroscopeAPI",
    "url": "https://freehoroscopeapi.com/"
  }
}
```

Настройки бэкенда через переменные окружения:

| Переменная | По умолчанию | Назначение |
| --- | --- | --- |
| `PORT` | `8082` | Порт Java-бэкенда |
| `FREE_HOROSCOPE_BASE` | `https://freehoroscopeapi.com` | Адрес источника |
| `LIBRETRANSLATE_URL` | `http://localhost:5001` | Адрес LibreTranslate |
| `LIBRETRANSLATE_API_KEY` | пусто | Ключ, если используется публичный LibreTranslate |
| `CACHE_TTL_SECONDS` | `21600` | Время жизни кэша (6 часов) |

Ключ для публичного `libretranslate.com` храните только в переменной окружения
или серверном `.env`, не в `keys.json` и не в git.

### 6. Запустите приложение

```bash
flutter run -d chrome --web-port=5173 \
  --dart-define-from-file=keys.json
```

Эквивалент без файла:

```bash
flutter run -d chrome --web-port=5173 \
  --dart-define=CURRENTS_API_KEY=ВАШ_КЛЮЧ \
  --dart-define=HOROSCOPE_BACKEND_URL=http://localhost:8082
```

Ключи читаются при запуске/сборке. Если вы открываете готовый `build/web`,
пересоберите его с ключами — старый бандл новые ключи не увидит.

### 7. Соберите веб-версию

```bash
flutter build web --dart-define-from-file=keys.json
```

Готовая сборка — в `build/web`.

## Почему новости могут не появиться

- **401** — ключ отсутствует или неверен. Проверьте `CURRENTS_API_KEY`.
- **429** — дневной лимит исчерпан. Приложение покажет сохранённый кэш.
- **Пусто** — по выбранному языку/категории нет статей за 7 дней.
- **Ключ виден в браузере** — это ожидаемо для клиентского тестового
  приложения. Для продакшена нужен серверный прокси, чтобы не раскрывать ключ.
- **Ключи не подхватились** — проверьте, что `--dart-define` передан при
  `flutter run` или при `flutter build web`; готовый старый билд нужно
  пересобрать.

## Если гороскоп не загружается

- **«Нет соединения»** — не запущен Java-бэкенд на порту 8082. Проверьте
  `curl http://localhost:8082/health`.
- **Показан английский текст с пометкой** — LibreTranslate не запущен или
  вернул ошибку. Проверьте `curl http://localhost:5001/languages` и лог
  бэкенда.
- **5001 занят** — задайте другой порт LibreTranslate и перезапустите бэкенд с
  `LIBRETRANSLATE_URL`.
- **8082 занят** — задайте `PORT=8083` для бэкенда и
  `HOROSCOPE_BACKEND_URL=http://localhost:8083` для приложения.
- **Первый перевод долгий** — LibreTranslate скачивает и загружает модель
  английский → русский. Последующие запросы быстрее; бэкенд кэширует ответы.
- **CORS** — Java-бэкенд отдаёт `Access-Control-Allow-Origin: *`, поэтому
  веб-приложение может работать на любом локальном порту.

## Проверки

Flutter:

```bash
flutter analyze --no-pub
flutter test --no-pub
flutter build web --dart-define-from-file=keys.json
```

Бэкенд:

```bash
cd server
./mvnw test
```

## Структура

```text
lib/
  core/        тема, локализация, сеть, хранилище, общие виджеты
  features/
    profile/   профиль и онбординг
    calendar/  месяц и события
    habits/    привычки, история, серии
    news/      Currents API, кэш и карточки
    entertainment/  гороскоп, установка, Таро, кубик
  l10n/        ARB ru/en
server/
  src/         Java-бэкенд гороскопа и перевод
  scripts/     запуск локального LibreTranslate
```

`server/target/`, `server/.libretranslate-venv/` и модели перевода не
коммитятся.

## Состояние проекта

Готовы группы 1–7. Дальше: адаптивная сетка дашборда, интеграционные тесты,
скриншоты и история работы с AI.
