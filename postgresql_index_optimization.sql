CREATE DATABASE BookStoreDB;

CREATE SCHEMA IF NOT EXISTS bookstore;

SET search_path TO bookstore;

DROP TABLE IF EXISTS book;

CREATE TABLE book
(
    book_id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    author VARCHAR(100) NOT NULL,
    genre VARCHAR(50) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO book
(
    title,
    author,
    genre,
    price,
    description
)
SELECT
    'Book Title ' || i,

    CASE
        WHEN i % 10 = 0 THEN 'J.K. Rowling'
        WHEN i % 10 = 1 THEN 'George Orwell'
        WHEN i % 10 = 2 THEN 'Stephen King'
        WHEN i % 10 = 3 THEN 'Haruki Murakami'
        WHEN i % 10 = 4 THEN 'Dan Brown'
        ELSE 'Author ' || i
        END,

    CASE
        WHEN i % 5 = 0 THEN 'Fantasy'
        WHEN i % 5 = 1 THEN 'Science'
        WHEN i % 5 = 2 THEN 'History'
        WHEN i % 5 = 3 THEN 'Technology'
        ELSE 'Novel'
        END,

    ROUND((random() * 500 + 50)::numeric, 2),

    'This book is used for PostgreSQL database index optimization, full text search, and query performance testing.'

FROM generate_series(1, 500000) AS i;

ANALYZE book;

SELECT
    COUNT(book_id) AS total_books
FROM book;


EXPLAIN ANALYZE
SELECT
    book_id,
    title,
    author,
    genre,
    price
FROM book
WHERE author ILIKE '%Rowling%';

EXPLAIN ANALYZE
SELECT
    book_id,
    title,
    author,
    genre,
    price
FROM book
WHERE genre = 'Fantasy';


CREATE INDEX idx_book_genre_btree
    ON book(genre);

ANALYZE book;


EXPLAIN ANALYZE
SELECT
    book_id,
    title,
    author,
    genre,
    price
FROM book
WHERE genre = 'Fantasy';


CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE INDEX idx_book_author_gin
    ON book
    USING GIN(author gin_trgm_ops);

ANALYZE book;

EXPLAIN ANALYZE
SELECT
    book_id,
    title,
    author,
    genre,
    price
FROM book
WHERE author ILIKE '%Rowling%';

CREATE INDEX idx_book_fulltext_gin
    ON book
    USING GIN
    (
    to_tsvector(
    'english',
    title || ' ' || description
    )
    );

ANALYZE book;

EXPLAIN ANALYZE
SELECT
    book_id,
    title,
    description
FROM book
WHERE
    to_tsvector(
            'english',
            title || ' ' || description
    )
            @@
    plainto_tsquery(
    'english',
    'database'
    );

CREATE INDEX idx_book_genre_hash
    ON book
    USING HASH(genre);

ANALYZE book;


EXPLAIN ANALYZE
SELECT
    book_id,
    title,
    author,
    genre,
    price
FROM book
WHERE genre = 'Fantasy';

CLUSTER book
USING idx_book_genre_btree;

ANALYZE book;

EXPLAIN ANALYZE
SELECT
    book_id,
    title,
    author,
    genre,
    price
FROM book
WHERE genre = 'Fantasy';

SELECT
    schemaname,
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'bookstore'
  AND tablename = 'book';
