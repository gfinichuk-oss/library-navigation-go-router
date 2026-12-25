# Бібліотека коледжу - роутинг і навігація (go_router)

Практична робота 7 «Роутинг і навігація в Flutter».
**Варіант 1: Бібліотека коледжу.** Студент: Фінічук Григорій, група АЛК-43.

Застосунок: каталог із 18 книг, фільтр за жанром, картка книги, бронювання
(лише для користувача, що увійшов), вибір дати повернення на окремому екрані,
форма профілю (ім'я + номер читацького квитка).

Стек: Flutter, `go_router ^17`, власний стан без сторонніх пакетів
(`ChangeNotifier` + `InheritedNotifier`), тестові дані в пам'яті.

## Структура проєкту

```
lib/
  main.dart, app.dart        запуск, MaterialApp.router
  router.dart                усі маршрути, guard (redirect), errorBuilder
  models/                    Book, Reader, Reservation, дані каталогу
  state/app_state.dart       AppState (ChangeNotifier) + AppScope
  screens/                   екрани
  widgets/                   спільні віджети
test/                        widget-тести (маршрути, guard, результат, PopScope, deep link)
tool/patch_platforms.py      додає deep link в AndroidManifest.xml та Info.plist
docs/screenshots/            скріншоти до пунктів «Що показати»
```

## Карта маршрутів

| Шлях | Name | Екран | Примітки |
|---|---|---|---|
| `/` | - | - | redirect на `/catalog` |
| `/login?from=<адреса>` | `login` | `LoginScreen` | `from` - адреса, на яку повернути після входу |
| **StatefulShellRoute.indexedStack** (нижня панель, 3 гілки) | | `ScaffoldWithNavBar` | стан кожної вкладки зберігається |
| `/catalog?genre=<жанр>` | `catalog` | `CatalogScreen` | **query-параметр** `genre` |
| `/catalog/book/:bookId` | `book` | `BookScreen` | **path-параметр** `bookId`; книга шукається за id, `extra` не потрібен |
| `/catalog/book/:bookId/reserve` | `reserve` | `ReserveScreen` | **захищений** (guard); поверх нижньої панелі (`parentNavigatorKey`) |
| `/catalog/book/:bookId/reserve/return-date` | `return-date` | `ReturnDateScreen` | повертає `DateTime` через `context.pop(date)` |
| `/my-books` | `my-books` | `MyBooksScreen` | |
| `/profile` | `profile` | `ProfileScreen` | |
| `/profile/edit` | `profile-edit` | `ProfileEditScreen` | форма з `PopScope`; поверх панелі |
| будь-що інше | - | `NotFoundScreen` | `errorBuilder` |

## Як реалізовано вимоги

- **Вся навігація через GoRouter**: `context.go`, `context.push`, `context.pop`.
  `Navigator` використано лише для закриття діалогу підтвердження
  (`widgets/confirm_discard.dart`) - це дозволений виняток.
- **StatefulShellRoute.indexedStack** - три вкладки «Каталог», «Мої книги»,
  «Профіль». Відкриту книгу видно після переходу в «Профіль» і назад
  (тест `відкрита книга не зникає...`). Повторний тап по активній вкладці
  повертає її на початок (`goBranch(initialLocation: true)`).
- **Параметри**: path - `:bookId`, query - `?genre=`.
- **Guard**: `redirect` + `refreshListenable: appState`
  (`router.dart`, функція `guard`). Гість на `/catalog/book/:id/reserve`
  потрапляє на `/login?from=<повна адреса>`; після входу повертається на цю адресу.
  Вхід змінює `AppState`, `refreshListenable` перезапускає `redirect`;
  вихід із системи на захищеному екрані знову веде на вхід.
- **`context.push<T>` -> `context.pop(value)`**: екран бронювання робить
  `await context.push<DateTime>('.../return-date')`, екран вибору дати закриває себе
  через `context.pop(date)`, і картка бронювання показує обрану дату.
- **PopScope** на формі профілю (незбережені зміни) і на екрані бронювання
  (обрана, але не підтверджена дата): вихід лише після підтвердження в діалозі.
- **errorBuilder** - екран «Сторінку не знайдено» з кнопкою на каталог.
- **Deep link** зі схемою `library://app/...` - налаштовано в
  `android/app/src/main/AndroidManifest.xml` (intent-filter) та
  `ios/Runner/Info.plist` (`CFBundleURLTypes`).

## Перевірка deep link

Android (емулятор або пристрій):

```bash
adb shell am start -a android.intent.action.VIEW -d "library://app/catalog/book/3"
```

iOS Simulator:

```bash
xcrun simctl openurl booted "library://app/catalog/book/3"
```

Очікувано: відкривається картка книги з id 3, кнопка «Назад» веде в каталог.
Захищений deep link `library://app/catalog/book/3/reserve` спершу веде на вхід,
а після входу - на бронювання.

Запуск застосунку: `flutter pub get && flutter run`.
Перевірка: `flutter analyze` (без зауважень) і `flutter test`.

## Що показати (скріншоти)

| Пункт | Скріншоти |
|---|---|
| Відкрити книгу -> «Профіль» -> повернутись: книга на місці | ![](docs/screenshots/2-book-open.png) ![](docs/screenshots/3-profile-tab.png) ![](docs/screenshots/4-book-restored.png) |
| Бронювання без входу -> вхід -> автоматичне повернення | ![](docs/screenshots/5-login-redirect.png) ![](docs/screenshots/6-reserve-after-login.png) |
| Вибір дати повертає значення на картку | ![](docs/screenshots/7-date-screen.png) ![](docs/screenshots/8-date-returned.png) ![](docs/screenshots/9-my-books.png) |
| Deep link відкриває книгу, «Назад» веде в каталог | ![](docs/screenshots/10-deeplink-book.png) ![](docs/screenshots/11-deeplink-back-to-catalog.png) |
| PopScope: діалог при виході з форми | ![](docs/screenshots/12-popscope-dialog.png) |
| errorBuilder | ![](docs/screenshots/13-not-found.png) |
| Фільтр за жанром (query-параметр) | ![](docs/screenshots/1-catalog-filter.png) |

Скріншоти генерує CI з тих самих widget-тестів (`test/screenshots`).
Deep link у тестах перевіряється відкриттям застосунку одразу з адреси
`/catalog/book/<id>` - це той самий маршрут, на який веде `library://app/...`.

## Труднощі та рішення

1. **Повернення після входу, коли вхід відкрито поверх стеку.** Гостя перенаправляє
   `redirect` під час `push` бронювання, тож `/login` лежить поверх уже відкритих
   екранів. `refreshListenable` перезапускав `redirect`, але екран входу
   залишався. Рішення: після входу екран перевіряє після кадру, чи він ще живий,
   і якщо так - явно переходить на збережену адресу `from`.
2. **PopScope і `context.pop()`.** `canPop` оновлюється лише після перебудови
   віджета, тому `pop()` у тому ж кадрі після збереження не виходив із форми.
   Рішення: вихід після кадру (`addPostFrameCallback`).
3. **Адреса в тестах.** Після `push` `currentConfiguration.uri` показує базову
   адресу, а не верхній екран. У тестах адресу береться через
   `GoRouterState.of(context)` верхнього `Scaffold`.
4. **Стан без пакетів.** `AppScope.of` підписується на зміни (для `build`),
   `AppScope.read` - ні (для `initState` і колбеків, де `dependOn...` заборонено).
5. **Платформні папки.** `flutter create` створює `android/`, `ios/`, `web/`,
   а `tool/patch_platforms.py` ідемпотентно додає deep link. CI виконує обидва кроки
   і комітить результат, щоб `AndroidManifest.xml` та `Info.plist` були в репозиторії.
6. **Версія Flutter.** Найновіший stable позначає `material.dart` як застарілий
   (`deprecated_member_use`), тому CI зафіксовано на Flutter 3.35.x.
