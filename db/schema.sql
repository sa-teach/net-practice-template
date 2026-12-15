-- Схема базы данных проекта.
-- Нужна, если преподаватель требует БД. Нет БД — удалите папку db/.
--
-- Правила:
--   • скрипт можно запускать повторно (IF NOT EXISTS);
--   • в коде только параметризованные запросы: WHERE reader_id = @readerId,
--     никакой склейки строк с пользовательским вводом;
--   • тестовые данные — в отдельном файле db/seed.sql.
--
-- Пример для учебной темы «Библиотека» (синтаксис SQLite). Замените своей схемой.

CREATE TABLE IF NOT EXISTS books (
    isbn             TEXT    PRIMARY KEY,
    title            TEXT    NOT NULL,
    copies_available INTEGER NOT NULL CHECK (copies_available >= 0)
);

CREATE TABLE IF NOT EXISTS readers (
    id   TEXT PRIMARY KEY,
    name TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS loans (
    id        TEXT PRIMARY KEY,
    isbn      TEXT NOT NULL REFERENCES books (isbn),
    reader_id TEXT NOT NULL REFERENCES readers (id),
    issued_at TEXT NOT NULL,
    due_at    TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS ix_loans_reader ON loans (reader_id);
