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

В корне проекта есть `keys.json` с пустыми значениями. Вставьте ключи:

```json
{
  "CURRENTS_API_KEY": "вставьте_ключ_Currents",
  "VEDIKA_API_KEY": "вставьте_ключ_Vedika"
}
```

Файл в `.gitignore` и не попадёт в репозиторий.

## 4. Запустите проект

```bash
flutter run -d chrome --web-port=5173 \
  --dart-define-from-file=keys.json
```

`--dart-define-from-file` читается при запуске или сборке. Если вы открываете
готовый `build/web`, пересоберите его с ключами.

## 5. Соберите веб-версию

```bash
flutter build web --dart-define-from-file=keys.json
```

Для Vedika используйте порт 5173: CORS Vedika принимает не все локальные порты.

Ключи не коммитятся. В браузере они видны в запросах — для тестового
приложения это ожидаемо.

## Vedika (гороскоп)

1. Откройте <https://vedika.io/signup>.
2. Активируйте 14-дневный trial.
3. Скопируйте **API key** в Dashboard.
4. Запустите проект с `keys.json`:

```bash
flutter run -d chrome --web-port=5173 \
  --dart-define-from-file=keys.json
```

Без ключа Vedika гороскоп показывает состояние настройки, а Таро, кубик и
установка работают.

**402 от Vedika** — trial не активирован или пустой баланс. Проверьте Billing в
Dashboard, активируйте trial или пополните баланс.
