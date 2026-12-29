-- Студент: Емельянова Марья Ивановна
-- Вариант №10

-- Выберите все книги (все поля таблицы), 
-- у которых контрольная цифра ISBN не более 5. 
-- Выберите год издания книги и список всех названий книг, 
-- написанных в этот год, соединенных через запятую без повторений.

BEGIN;

-- Удаление в обратном порядке зависимостей
DROP TABLE IF EXISTS book_shelves;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS publication_authors;
DROP TABLE IF EXISTS publications;
DROP TABLE IF EXISTS authors;
DROP TABLE IF EXISTS shelves;
DROP TABLE IF EXISTS halls;

-- 1. Библиотечные залы
CREATE TABLE halls
(
   id          serial PRIMARY KEY,
   short_name  varchar(50)  NOT NULL UNIQUE,
   full_name   varchar(200) NOT NULL
);

-- 2. Стеллажи 
CREATE TABLE shelves
(
   id          serial PRIMARY KEY,
   shelf_index varchar(20) NOT NULL,
   hall_id     integer     NOT NULL REFERENCES halls(id),
   UNIQUE(hall_id, shelf_index)
);

-- 3. Авторы
CREATE TABLE authors
(
   id        serial PRIMARY KEY,
   full_name varchar(150) NOT NULL
);

--  4. Издания (ISBN)
CREATE TABLE publications
(
   isbn  varchar(20) PRIMARY KEY
         CHECK(isbn ~ '^[0-9-]{10,17}$'),
   title varchar(300) NOT NULL
);

-- 5. Связь издание <-> авторы (M:N) 
CREATE TABLE publication_authors
(
   isbn         varchar(20) NOT NULL REFERENCES publications(isbn),
   author_id    integer     NOT NULL REFERENCES authors(id),
   author_order integer     NOT NULL DEFAULT 1,
   PRIMARY KEY(isbn, author_id),
   CHECK(author_order >= 1)
);

-- 6. Книги (варианты издания: год/том/часть)
CREATE TABLE books
(
   id               serial PRIMARY KEY,
   isbn             varchar(20) NOT NULL REFERENCES publications(isbn),
   volume           integer     CHECK(volume IS NULL OR volume > 0),
   part             integer     CHECK(part   IS NULL OR part   > 0),
   publication_year integer     NOT NULL CHECK(publication_year BETWEEN 1 AND 2100),
   copies_count     integer     NOT NULL DEFAULT 1 CHECK(copies_count >= 0),
   UNIQUE(isbn, volume, part, publication_year)
);

-- 7. Размещение книг на полках (M:N + количество) 
CREATE TABLE book_shelves
(
   book_id         integer NOT NULL REFERENCES books(id),
   shelf_id        integer NOT NULL REFERENCES shelves(id),
   shelf_row       integer NOT NULL CHECK(shelf_row > 0),
   copies_on_shelf integer NOT NULL DEFAULT 1 CHECK(copies_on_shelf >= 0),
   PRIMARY KEY(book_id, shelf_id, shelf_row)
);

-- 1. Библиотечные залы (5)
INSERT INTO halls (short_name, full_name) VALUES
('Читзал',       'Читальный зал'),
('Иностр.',      'Зал иностранной литературы'),
('Редкая книга', 'Зал редкой книги'),
('Отеч.',        'Зал отечественной литературы'),
('Периодика',    'Зал периодики');

-- 2. Стеллажи (9)
INSERT INTO shelves (shelf_index, hall_id) VALUES
('A1', 1),
('A2', 1),
('B1', 2),
('B2', 2),
('C1', 3),
('D1', 4),
('D2', 4),
('D3', 4),
('E1', 5);

-- 3. Авторы (10)
INSERT INTO authors (full_name) VALUES
('Пушкин Александр Сергеевич'),
('Толстой Лев Николаевич'),
('Достоевский Фёдор Михайлович'),
('Гоголь Николай Васильевич'),
('Чехов Антон Павлович'),
('Ремарк Эрих Мария'),
('Оруэлл Джордж'),
('Лондон Джек'),
('Маркес Габриэль Гарсия'),
('Шекспир Уильям');

-- 4. Издания (12 ISBN)
INSERT INTO publications (isbn, title) VALUES
('978-5-00214-550-8', 'Капитанская дочка'),
('978-5-17-092807-1', 'Капитанская дочка'),
('978-5-17-155697-6', 'Война и мир'),
('978-5-00250-643-9', 'Игрок'),
('978-5-17-105911-8', 'Тарас Бульба'),
('978-5-00250-516-6', 'Вечера на хуторе близ Диканьки'),
('978-5-17-151912-4', 'Дама с собачкой'),
('978-5-17-112638-4', 'Три товарища'),
('978-5-9614-8080-1', '1984'),
('978-5-00250-478-7', 'Мартин Иден'),
('978-5-17-163296-0', 'Сто лет одиночества'),
('978-5-00250-612-5', 'Гамлет');

-- 5. Связь издание <-> авторы
INSERT INTO publication_authors (isbn, author_id, author_order) VALUES
('978-5-00214-550-8', 1,  1),
('978-5-17-092807-1', 1,  1),
('978-5-17-155697-6', 2,  1),
('978-5-00250-643-9', 3,  1),
('978-5-17-105911-8', 4,  1),
('978-5-00250-516-6', 4,  1),
('978-5-17-151912-4', 5,  1),
('978-5-17-112638-4', 6,  1),
('978-5-9614-8080-1', 7,  1),
('978-5-00250-478-7', 8,  1),
('978-5-17-163296-0', 9,  1),
('978-5-00250-612-5', 10, 1);

-- 6. Книги (13 вариантов)
INSERT INTO books (isbn, volume, part, publication_year, copies_count) VALUES
('978-5-17-155697-6', 1,    NULL, 2020, 3),
('978-5-17-155697-6', 2,    NULL, 2020, 3),
('978-5-00214-550-8', NULL, NULL, 2023, 3),
('978-5-17-092807-1', NULL, NULL, 2016, 3),
('978-5-00250-643-9', NULL, NULL, 2024, 3),
('978-5-17-105911-8', NULL, NULL, 1984, 1),
('978-5-00250-516-6', NULL, NULL, 2022, 2),
('978-5-17-151912-4', NULL, NULL, 2021, 2),
('978-5-17-112638-4', NULL, NULL, 2019, 2),
('978-5-9614-8080-1', NULL, NULL, 2020, 2),
('978-5-00250-478-7', NULL, NULL, 2023, 1),
('978-5-17-163296-0', NULL, NULL, 2024, 2),
('978-5-00250-612-5', NULL, NULL, 2025, 1);

-- 7. Размещение на полках
INSERT INTO book_shelves (book_id, shelf_id, shelf_row, copies_on_shelf) VALUES
(1, 1, 1, 3),
(2, 1, 2, 3),
(3, 2, 1, 2),
(9,  3, 1, 2),
(10, 3, 2, 2),
(11, 3, 3, 1),
(12, 4, 1, 2),
(13, 4, 2, 1),
(6, 5, 1, 1),
(4, 6, 1, 3),
(5, 6, 2, 3),
(7, 6, 3, 2),
(8, 7, 1, 2),
(3, 7, 2, 1);

COMMIT;

-- Задание 1. Книги с контрольной цифрой ISBN <= 5

SELECT b.*
FROM books b
JOIN publications p ON p.isbn = b.isbn
WHERE substring(p.isbn FROM '\d$')::integer <= 5
ORDER BY b.id;


-- Задание 2. Год издания и список названий книг за год

SELECT
    b.publication_year AS year,
    STRING_AGG(DISTINCT p.title, ', ' ORDER BY p.title) AS titles
FROM books b
JOIN publications p ON p.isbn = b.isbn
GROUP BY b.publication_year
ORDER BY b.publication_year;