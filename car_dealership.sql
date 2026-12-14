
-- ==========================================
-- Система аналитики автосалона
-- Создание таблиц базы данных
-- ==========================================

-- Удаляем таблицы, если они уже существуют
DROP TABLE IF EXISTS sales;
DROP TABLE IF EXISTS cars;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS employees;

-- Таблица автомобилей
CREATE TABLE cars (
    car_id SERIAL PRIMARY KEY,
    brand VARCHAR(50) NOT NULL,
    model VARCHAR(50) NOT NULL,
    year INTEGER NOT NULL,
    price NUMERIC(12, 2) NOT NULL,
       status VARCHAR(20) NOT NULL
        CHECK (status IN ('sold', 'available'))
);

-- Таблица клиентов
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    city VARCHAR(100) NOT NULL
);

-- Таблица сотрудников
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    city VARCHAR(100) NOT NULL
);

-- Таблица продаж
CREATE TABLE sales (
    sale_id SERIAL PRIMARY KEY,
    car_id INTEGER NOT NULL REFERENCES cars(car_id),
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    sale_date DATE NOT NULL,
    sale_price NUMERIC(12, 2) NOT NULL
);


-- ==========================================
-- Заполнение таблиц тестовыми данными
-- ==========================================

-- Добавляем автомобили
INSERT INTO cars (brand, model, year, price, status) VALUES
('Toyota', 'Camry', 2022, 28000, 'sold'),
('BMW', 'X5', 2023, 55000, 'sold'),
('Audi', 'A6', 2021, 42000, 'sold'),
('Toyota', 'Corolla', 2022, 22000, 'available'),
('Mercedes', 'E-Class', 2023, 58000, 'sold'),
('Honda', 'Civic', 2021, 19000, 'available'),
('BMW', 'X3', 2022, 39000, 'sold'),
('Toyota', 'RAV4', 2023, 35000, 'available'),
('Audi', 'Q7', 2022, 62000, 'sold'),
('Hyundai', 'Tucson', 2023, 26000, 'available');

-- Добавляем клиентов
INSERT INTO customers (first_name, last_name, city) VALUES
('Ivan', 'Petrenko', 'Kyiv'),
('Anna', 'Kovalenko', 'Lviv'),
('Maksym', 'Shevchenko', 'Odesa'),
('Olena', 'Bondarenko', 'Kharkiv'),
('Dmytro', 'Melnyk', 'Kyiv'),
('Maria', 'Tkachenko', 'Lviv'),
('Andrii', 'Boyko', 'Dnipro');

-- Добавляем сотрудников
INSERT INTO employees (first_name, last_name, city) VALUES
('Serhii', 'Ivanov', 'Kyiv'),
('Natalia', 'Marchenko', 'Lviv'),
('Oleksandr', 'Kravchenko', 'Odesa'),
('Iryna', 'Polishchuk', 'Kharkiv'),
('Viktor', 'Savchenko', 'Zaporizhzhia');

-- Добавляем продажи
INSERT INTO sales (car_id, customer_id, sale_date, sale_price) VALUES
(1, 1, '2026-01-15', 27500),
(2, 2, '2026-02-10', 54000),
(3, 3, '2026-03-05', 41000),
(5, 4, '2026-03-20', 56500),
(7, 5, '2026-04-12', 38500),
(9, 6, '2026-05-18', 60000),
(1, 2, '2026-06-01', 27000),
(3, 1, '2026-06-15', 40500);


-- ==========================================
-- АНАЛИТИЧЕСКИЕ ЗАПРОСЫ
-- ==========================================

-- 1. Автомобили, цена которых выше средней цены всех автомобилей.
-- Используем подзапрос для вычисления средней цены.

SELECT brand, model, year, price
FROM cars
WHERE price > (
    SELECT AVG(price)
    FROM cars
)
ORDER BY price DESC;


-- 2. Клиенты, которые еще не совершали покупок.
-- Используем NOT EXISTS для проверки отсутствия продаж.

SELECT first_name, last_name, city
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM sales s
    WHERE s.customer_id = c.customer_id
)
ORDER BY last_name;


-- 3. Клиенты, которые совершили хотя бы одну покупку.
-- Используем EXISTS для проверки наличия продаж.

SELECT first_name, last_name, city
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM sales s
    WHERE s.customer_id = c.customer_id
)
ORDER BY last_name;

-- 4. Автомобили дороже хотя бы одного автомобиля Toyota.
-- Используем оператор ANY и подзапрос.

SELECT brand, model, price
FROM cars
WHERE price > ANY (
    SELECT price
    FROM cars
    WHERE brand = 'Toyota'
)
ORDER BY price DESC;

-- 5. Автомобили дороже всех автомобилей Toyota.
-- Используем оператор ALL и подзапрос.

SELECT brand, model, price
FROM cars
WHERE price > ALL (
    SELECT price
    FROM cars
    WHERE brand = 'Toyota'
)
ORDER BY price DESC;

-- 6. Общий список городов клиентов и сотрудников.
-- UNION объединяет результаты и удаляет повторяющиеся города.

SELECT city
FROM customers

UNION

SELECT city
FROM employees

ORDER BY city;

-- 7. Общий список городов клиентов и сотрудников.
-- UNION ALL сохраняет все повторяющиеся значения.

SELECT city
FROM customers

UNION ALL

SELECT city
FROM employees

ORDER BY city;

-- 8. Все автомобили с информацией о продажах.
-- LEFT JOIN показывает все автомобили,
-- даже если они еще не проданы.

SELECT
    cars.brand,
    cars.model,
    cars.price,
    sales.sale_date,
    sales.sale_price
FROM cars
LEFT JOIN sales
    ON cars.car_id = sales.car_id
ORDER BY cars.brand, cars.model;

-- 9. Все клиенты и продажи, включая записи без соответствия.
-- FULL JOIN показывает совпадающие и несовпадающие записи обеих таблиц.

SELECT
    customers.first_name,
    customers.last_name,
    sales.sale_id,
    sales.sale_date,
    sales.sale_price
FROM customers
FULL JOIN sales
    ON customers.customer_id = sales.customer_id
ORDER BY customers.last_name, sales.sale_date;

-- 10. Отчет о продажах автомобилей.
-- INNER JOIN объединяет продажи, клиентов и автомобили.

SELECT
    customers.first_name,
    customers.last_name,
    cars.brand,
    cars.model,
    sales.sale_price,
    sales.sale_date
FROM sales
INNER JOIN customers
    ON sales.customer_id = customers.customer_id
INNER JOIN cars
    ON sales.car_id = cars.car_id
ORDER BY sales.sale_date;

-- 11. Все продажи и соответствующие автомобили.
-- RIGHT JOIN сохраняет все записи правой таблицы cars.
--непроданные автомобили будут отображаться с NULL в столбцах продаж.

SELECT
    cars.brand,
    cars.model,
    sales.sale_id,
    sales.sale_date,
    sales.sale_price
FROM sales
RIGHT JOIN cars
    ON sales.car_id = cars.car_id
ORDER BY cars.brand, cars.model;