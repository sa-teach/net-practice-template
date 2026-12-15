# Архитектура: [Название проекта]

<!--
  КАК ЗАПОЛНЯТЬ
  1. Коротко: 1–2 страницы текста плюс диаграммы. Раздел — несколько предложений или таблица.
  2. Диаграммы Mermaid (соло ≥ 2, пара ≥ 3) должны соответствовать РЕАЛЬНОМУ коду.
     Изменили классы — обновите диаграмму в том же PR. Проверить синтаксис: https://mermaid.live
  3. Примеры ниже — для учебной темы «Библиотека». Замените их своими.
  4. Нет базы данных — в разделе 5 опишите формат файлов, а ER-диаграмму удалите.
  5. На защите вы объясняете каждый класс и каждую стрелку. ИИ помогает, отвечаете вы.
-->

## 1. Обзор

<!-- 2–4 предложения: что делает приложение и как устроено в целом. -->

[описание]

## 2. Структура решения

| Проект | Тип | Ответственность | Зависит от |
|---|---|---|---|
| `[Project].Core` | classlib | Бизнес-логика: модели, правила, сервисы, интерфейсы репозиториев | — |
| `[Project].Data` | classlib | Хранение: реализации репозиториев на SQL или файлах | `Core` |
| `[Project].App` | console / wpf / … | Ввод-вывод, меню; создаёт объекты и связывает слои | `Core`, `Data` |
| `[Project].Tests` | xunit / nunit | Модульные и сценарные тесты `Core` | `Core` |
| `[Project].IntegrationTests` | xunit / nunit | Интеграционные тесты репозиториев с БД | `Data` |

**Правило зависимостей:** `Core` ни от чего не зависит и не использует `Console`, UI, SQL и файлы напрямую — только интерфейсы. Реализации интерфейсов живут в `Data`, а `App` их создаёт и передаёт в сервисы.

```mermaid
flowchart LR
    User(["Пользователь"]) --> App
    subgraph App["Library.App — интерфейс"]
        Menu["ConsoleMenu"]
    end
    subgraph Core["Library.Core — бизнес-логика"]
        Service["LoanService"]
        Domain["Domain: Book, Reader, Loan"]
        Ports["Интерфейсы: ILoanRepository"]
    end
    subgraph Data["Library.Data — хранение"]
        Repo["SqlLoanRepository"]
    end
    DB[("База данных")]
    Menu --> Service
    Service --> Domain
    Service --> Ports
    Repo -. реализует .-> Ports
    Repo --> DB
    App -. создаёт .-> Repo
```

## 3. Модель предметной области

```mermaid
classDiagram
    class Book {
        +string Isbn
        +string Title
        +int CopiesAvailable
    }
    class Loan {
        <<record>>
        +Guid Id
        +string Isbn
        +string ReaderId
        +DateTimeOffset DueAt
        +IsOverdue(DateTimeOffset now) bool
    }
    class ILoanRepository {
        <<interface>>
        +Add(Loan loan)
        +FindByReader(string readerId) IReadOnlyList~Loan~
    }
    class LoanService {
        -ILoanRepository repository
        -TimeProvider clock
        +Issue(string isbn, string readerId) Loan
    }
    class LoanLimitExceededException
    LoanService --> ILoanRepository : хранит выдачи
    LoanService ..> Loan : создаёт
    LoanService ..> LoanLimitExceededException : бросает
    Book "1" --> "*" Loan
```

## 4. Ключевой сценарий

<!-- Диаграмма последовательности для самой важной истории: «счастливый путь» и ошибка. -->

```mermaid
sequenceDiagram
    actor U as Читатель
    participant M as ConsoleMenu
    participant S as LoanService
    participant R as ILoanRepository
    U->>M: «Взять книгу»
    M->>S: Issue(isbn, readerId)
    S->>R: FindByReader(readerId)
    R-->>S: активные выдачи
    alt меньше 3 книг
        S->>R: Add(loan)
        S-->>M: Loan
        M-->>U: «Вернуть до 15.09»
    else лимит исчерпан
        S-->>M: LoanLimitExceededException
        M-->>U: «Лимит — 3 книги»
    end
```

## 5. Данные

<!-- С БД: ER-диаграмма и ссылка на db/schema.sql. Без БД: формат файлов и пример. -->

```mermaid
erDiagram
    READER ||--o{ LOAN : "берёт"
    BOOK ||--o{ LOAN : "выдаётся"
    READER {
        text id PK
        text name
    }
    BOOK {
        text isbn PK
        text title
        int copies_available
    }
    LOAN {
        text id PK
        text isbn FK
        text reader_id FK
        text due_at
    }
```

- **СУБД:** [SQLite / MS SQL Server / PostgreSQL], доступ через [ADO.NET / Dapper].
- **Схема:** `db/schema.sql`, тестовые данные — `db/seed.sql`.
- **Строка подключения:** [откуда берётся: переменная окружения / user-secrets]. В репозитории её нет.

## 6. Состояния

<!-- Для тем с состояниями (заказы, игры, автоматы). Нет состояний — удалите раздел. -->

```mermaid
stateDiagram-v2
    [*] --> Available
    Available --> Loaned: Issue
    Loaned --> Available: Return
    Loaned --> Overdue: срок истёк
    Overdue --> Available: Return + штраф
```

## 7. Решения: структуры данных, паттерны, компромиссы

| Решение | Альтернативы | Почему так |
|---|---|---|
| [`Dictionary<string, List<Loan>>` для поиска выдач] | [список и LINQ-поиск] | [O(1) по читателю] |
| Repository: `ILoanRepository` | Сервис сам пишет SQL | Подменить хранилище в тестах фейком |
| [Strategy: `IFinePolicy`] | [`switch` по типу] | [Новые правила без правки сервиса] |
| | | |

## 8. Ошибки и валидация

| Ситуация | Исключение или результат | Что видит пользователь |
|---|---|---|
| [Превышен лимит] | `[LoanLimitExceededException]` | [«Лимит — 3 книги»] |
| [Нет связи с БД] | `[StorageException]` | [«Не удалось сохранить, попробуйте позже»] |
| | | |

## 9. Безопасность

<!-- 3–5 угроз именно для вашего приложения и как вы от них защищаетесь. -->

| Угроза | Где | Защита |
|---|---|---|
| SQL-инъекция | Запросы в `Data` | Только параметризованные запросы, без склейки строк |
| Утечка пароля от БД | Строка подключения | Переменная окружения или user-secrets; в репозитории только пример без пароля |
| Некорректный ввод | `App` и сервисы `Core` | Проверка границ и форматов, собственные исключения |
| Уязвимые пакеты | NuGet-зависимости | Dependabot alerts, проверка уязвимых пакетов в CI |
| [ваша угроза] | | |

## 10. Тестируемость

| Внешняя зависимость | Абстракция | В тестах |
|---|---|---|
| Время | `TimeProvider` | `FakeTimeProvider` |
| Случайность | [`Random` с seed через конструктор] | [фиксированный seed] |
| Хранилище | [`ILoanRepository`] | [фейк в памяти; в интеграционных тестах — настоящая БД] |

## 11. Кто за что отвечает

<!-- Для пары. Соло: удалите раздел. -->

| Модуль или класс | Ответственный |
|---|---|
| | @[логин] |
