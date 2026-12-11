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

## 3. Запустите проект

```bash
flutter run -d chrome \
  --dart-define=CURRENTS_API_KEY=ВАШ_КЛЮЧ
```

## 4. Соберите веб-версию

```bash
flutter build web \
  --dart-define=CURRENTS_API_KEY=ВАШ_КЛЮЧ
```

Ключ не коммитится в репозиторий. В браузере он виден в запросах — для
тестового приложения это ожидаемо.

## Vedika (гороскоп)

1. Откройте <https://vedika.io/signup>.
2. Активируйте 14-дневный trial.
3. Скопируйте **API key** в Dashboard.
4. Запустите проект с ключом:

```bash
flutter run -d chrome \
  --dart-define=CURRENTS_API_KEY=КЛЮЧ_НОВОСТЕЙ \
  --dart-define=VEDIKA_API_KEY=КЛЮЧ_ГОРОСКОПА
```

Без ключа Vedika гороскоп показывает состояние настройки, а Таро, кубик и
установка работают.
