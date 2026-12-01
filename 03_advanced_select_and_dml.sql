CREATE TABLE type (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100)
);

CREATE TABLE zelya (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    difficult INTEGER,
    type_id INTEGER REFERENCES type(id)
);

CREATE TABLE ingredient (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    cost INTEGER
);

CREATE TABLE receipt (
    zelya_id INTEGER REFERENCES zelya(id),
    ingredient_id INTEGER REFERENCES ingredient(id),
    count INTEGER
);

INSERT INTO type (name) VALUES 
('Очаровывающее'),
('Усыпляющее'),
('Лечебное');

INSERT INTO ingredient (name, cost) VALUES 
('Корень мандрагоры', 15),
('Слеза феникса', 50),
('Пыльца фей', 8),
('Корень женьшеня', 5),
('Чещуя дракона', 12);

INSERT INTO zelya (name, difficult, type_id) VALUES 
('Зелье любви (высшее)', 5, 1),
('Сонный порошок', 3, 2),
('Панацея', 2, 3),
('Яд василиска', 7, 1);

INSERT INTO receipt (zelya_id, ingredient_id, count) VALUES 
(1, 2, 1), -- Зелье любви: 1 Слеза феникса (50)
(1, 4, 2), -- Зелье любви: 2 Корня женьшеня (5*2)
(2, 1, 3), -- Сонный порошок: 3 Корня мандрагоры (15*3)
(3, 3, 1); -- Панацея: 1 Пыльца фей (8)

-- запросы
SELECT name FROM zelya WHERE difficult = 3

SELECT name FROM zelya 
WHERE difficult > 3 
ORDER BY difficult DESC, name ASC;

SELECT name FROM ingredient WHERE name ILIKE 'корень%';

SELECT name FROM zelya WHERE name LIKE '%(%' AND name LIKE '%)%';

SELECT name FROM zelya
UNION
SELECT name FROM ingredient;

SELECT i.name 
FROM ingredient i
LEFT JOIN receipt r ON i.id = r.ingredient_id
WHERE r.ingredient_id IS NULL;

SELECT z.name 
FROM zelya z
JOIN receipt r ON z.id = r.zelya_id
WHERE r.ingredient_id = (SELECT id FROM ingredient ORDER BY cost DESC LIMIT 1);

SELECT z.name AS zelya_name, t.name AS type_name, i.name AS ingredient_name, r.count
FROM zelya z
JOIN type t ON z.type_id = t.id
JOIN receipt r ON z.id = r.zelya_id
JOIN ingredient i ON r.ingredient_id = i.id;

SELECT AVG(cost) AS average_cost FROM ingredient;

SELECT i.name AS ingredient_name, z.name AS zelya_name
FROM ingredient i
LEFT JOIN receipt r ON i.id = r.ingredient_id
LEFT JOIN zelya z ON r.zelya_id = z.id;

SELECT t.name AS type_name, AVG(z.difficult) AS avg_difficult
FROM type t
LEFT JOIN zelya z ON t.id = z.type_id
GROUP BY t.name;

SELECT z.name, SUM(i.cost * r.count) AS total_cost
FROM zelya z
JOIN receipt r ON z.id = r.zelya_id
JOIN ingredient i ON r.ingredient_id = i.id
WHERE i.cost > 10
GROUP BY z.id, z.name
ORDER BY total_cost ASC;

UPDATE ingredient 
SET cost = cost * 2 
WHERE name LIKE '%мандрагоры';

UPDATE ingredient 
SET cost = cost * 3 
WHERE id NOT IN (
    SELECT r.ingredient_id 
    FROM receipt r
    JOIN zelya z ON r.zelya_id = z.id
    JOIN type t ON z.type_id = t.id
    WHERE t.name = 'очаровывающее'
);

DELETE FROM receipt 
WHERE zelya_id IN (
    SELECT z.id 
    FROM zelya z
    JOIN type t ON z.type_id = t.id
    WHERE t.name = 'усыпляющее'
);

DELETE FROM receipt 
WHERE zelya_id IN (
    SELECT zelya_id
    FROM receipt r
    JOIN ingredient i ON r.ingredient_id = i.id
    GROUP BY zelya_id
    HAVING SUM(i.cost * r.count) > (
        SELECT AVG(total) FROM (
            SELECT SUM(i2.cost * r2.count) AS total
            FROM receipt r2
            JOIN ingredient i2 ON r2.ingredient_id = i2.id
            GROUP BY r2.zelya_id
        ) AS avg_table
    )
);
