# Учебная практика Net — пример репозитория

> Это **пример**, как может выглядеть репозиторий проекта «Учебной практики Net» (3 курс): структура папок, шаблоны документов, CI, шаблоны Issues и PR.
>
> **Само задание** — в материалах на учебной платформе. Если что-то здесь расходится с ними, верны материалы на платформе.

## Как пользоваться

- **Посмотреть и взять нужное.** Создайте свой репозиторий по инструкции (файл `03-github.md` на платформе) и скопируйте отсюда файлы, которые пригодятся.
- **Или начать с копии.** Кнопка **Use this template** → **Create a new repository**: в новом репозитории окажутся все эти файлы. Защиту `main`, Issues и остальные настройки всё равно делаете сами — шаблон их не копирует.

## Что здесь лежит

```text
net-practice-template/
├── .github/
│   ├── workflows/ci.yml              ← сборка, тесты, покрытие, уязвимые пакеты на каждый PR
│   ├── ISSUE_TEMPLATE/
│   │   ├── user-story.yml            ← форма Issue «User Story»
│   │   ├── bug.yml                   ← форма Issue «Дефект»
│   │   └── config.yml
│   └── pull_request_template.md      ← шаблон описания PR с чеклистом
├── db/
│   └── schema.sql                    ← пример схемы БД (если БД требуется)
├── docs/
│   ├── PLAN.md                       ← роли, этапы, даты, риски (этап 3)
│   ├── ARCHITECTURE.md               ← архитектура и Mermaid-диаграммы (этап 4)
│   └── TESTING.md                    ← тест-план и итоговый отчёт (этапы 4 и 6)
├── .gitignore                        ← стандартный для .NET + локальные секреты
├── dotnet-tools.json                 ← ReportGenerator для отчёта о покрытии
└── README.md                         ← этот файл; в вашем проекте — описание продукта
```

Решение (`src/`, `tests/`) появляется в PR со скелетом на этапе 5:

```text
src/
├── [Project].Core/               ← бизнес-логика и интерфейсы. Без Console, UI, SQL и файлов
├── [Project].Data/               ← хранение: репозитории на SQL или файлах
└── [Project].App/                ← интерфейс: консоль, WPF, бот…
tests/
├── [Project].Tests/              ← модульные и сценарные тесты Core
└── [Project].IntegrationTests/   ← интеграционные тесты с БД (если есть БД)
```

## После создания своего репозитория

- [ ] **Settings** → **General** → **Pull Requests**: оставлен один способ слияния, включено **Automatically delete head branches**.
- [ ] **Settings** → **Rules** → **Rulesets**: ruleset для `main` (PR обязателен, удаление и force-push запрещены).
- [ ] **Settings** → **Advanced Security** (или **Code security**): включены Dependabot alerts и защита от push секретов.
- [ ] **Issues** → **Labels**: метки `story`, `task`, `test`, `must`, `should`, `could` (метки `bug` и `documentation` уже есть).
- [ ] **Issues** → **Milestones**: вехи этапов с датами.
- [ ] Пара: в `.github/workflows/ci.yml` значение `COVERAGE_TARGET` заменено на `80`.

## Полезные ссылки

- GitHub Docs на русском: <https://docs.github.com/ru>
- Conventional Commits: <https://www.conventionalcommits.org/ru/v1.0.0/>
- Книга Pro Git на русском: <https://git-scm.com/book/ru/v2>
- Mermaid — проверка диаграмм: <https://mermaid.live>
- Документация .NET: <https://learn.microsoft.com/ru-ru/dotnet/>
