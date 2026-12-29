-- Студент: Емельянова Марья Ивановна
-- Вариант №10

-- Описание хранящихся в библиотеке книг. 
-- Включает в себя: библиотечные залы, стеллажи, книги. 
-- Библиотечный зал описывается кратким и полным названием. 
-- Стеллаж описывается: индексом и привязкой к залу. 
-- Книга описывается названием, списком авторов, 
-- указанием тома или части (если есть), 
-- индексом ISBN, годом издания, указанием индексов стеллажей 
-- и номеров полок на них, количеством экземпляров.
-- Книги, отличающиеся только годом издания, томом или частью 
-- (или комбинацией данных полей), имеют одинаковый ISBN. 
-- Данные книги во всех заданиях необходимо считать одинаковыми.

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

COMMIT;