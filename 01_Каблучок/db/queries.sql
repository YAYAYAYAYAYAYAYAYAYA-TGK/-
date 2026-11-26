-- ============================================================
-- Магазин обуви «Каблучок»: SQL-запросы приложения
-- Файл: db/queries.sql — проверены в MySQL Workbench 8.0
-- ============================================================

USE `kabluchok_db`;

-- Пункт 2.5–2.6 чек-листа: вход в приложение. Возвращает ровно одну строку или пустой результат (неверная пара логин/пароль).
SELECT u.id, u.full_name, r.name AS role
FROM users AS u
JOIN roles AS r ON r.id = u.role_id
WHERE u.login = ? AND u.password = ?;

-- Пункты 2.7–2.11: каталог товаров с названиями справочников вместо id (один запрос — все карточки списка).
SELECT p.id, p.article, p.name, p.unit, p.price, p.discount, p.stock_qty,
       p.description, p.photo,
       c.name AS category, m.name AS manufacturer, s.name AS supplier
FROM products AS p
JOIN categories AS c ON c.id = p.category_id
JOIN manufacturers AS m ON m.id = p.manufacturer_id
JOIN suppliers AS s ON s.id = p.supplier_id
ORDER BY p.name, p.article;

-- Пункт 3.6 чек-листа: поиск + фильтр по поставщику + сортировка по остатку одним запросом (параметры подставляет C#).
SELECT p.id, p.article, p.name, p.category_id, p.manufacturer_id, p.supplier_id,
       p.price, p.discount, p.stock_qty, p.photo
FROM products AS p
WHERE (p.name LIKE CONCAT('%', ?, '%')
       OR p.article LIKE CONCAT('%', ?, '%')
       OR p.description LIKE CONCAT('%', ?, '%'))
  AND (? = 0 OR p.supplier_id = ?)
ORDER BY p.stock_qty DESC;

-- Справочники для выпадающих списков формы товара (3.7, 3.10).
SELECT id, name FROM categories ORDER BY name;
SELECT id, name FROM manufacturers ORDER BY name;
SELECT id, name FROM suppliers ORDER BY name;

-- Добавление товара: id не передаётся, его вычисляет AUTO_INCREMENT.
INSERT INTO products
    (article, name, unit, price, discount, stock_qty, description, photo,
     category_id, manufacturer_id, supplier_id)
VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?);

-- Открытие товара на редактирование: все поля одной строкой (3.12).
SELECT * FROM products WHERE id = ?;

-- Сохранение изменений товара (3.19).
UPDATE products
SET article = ?, name = ?, unit = ?, price = ?, discount = ?, stock_qty = ?,
    description = ?, photo = ?, category_id = ?, manufacturer_id = ?, supplier_id = ?
WHERE id = ?;

-- Пункт 3.16 чек-листа: товар нельзя удалить, если он есть в заказе. Запрос-предупреждение выполняется до попытки удаления.
SELECT COUNT(*) AS used_in_orders
FROM prodorders
WHERE product_id = ?;

-- Удаление товара. При наличии строк в prodorders СУБД вернёт ошибку 1451 (FOREIGN KEY ... RESTRICT) — приложение показывает её понятным текстом.
DELETE FROM products WHERE id = ?;

-- Пункт 3.16: заказ со строками — каскадное удаление строк проверяется отдельно.
SELECT o.id, o.order_date, o.receive_code, s.name AS status,
       u.full_name AS client, p.city, p.street, p.house
FROM orders AS o
JOIN orderstatus AS s ON s.id = o.status_id
JOIN users AS u ON u.id = o.user_id
JOIN pvz AS p ON p.id = o.pvz_id
ORDER BY o.order_date DESC;
