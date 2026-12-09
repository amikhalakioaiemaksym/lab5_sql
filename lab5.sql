SET NAMES utf8mb4;

CREATE DATABASE bank_loans CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE bank_loans;

-- =====================================================================
--  СТРУКТУРА БАЗИ ДАНИХ
-- =====================================================================

-- Види кредитів
CREATE TABLE loan_types (
    loan_type_id   INT AUTO_INCREMENT PRIMARY KEY,
    name           VARCHAR(50)  NOT NULL UNIQUE,                  -- вид кредиту
    conditions     VARCHAR(255) NOT NULL,                         -- умови отримання
    interest_rate  DECIMAL(5,2) NOT NULL CHECK (interest_rate > 0),  -- % річних
    term_months    INT          NOT NULL CHECK (term_months > 0),    -- термін повернення
    penalty_rate   DECIMAL(5,2) NOT NULL CHECK (penalty_rate >= 0)   -- штраф, % за день прострочення
);

-- Клієнти (юридичні особи)
CREATE TABLE clients (
    client_id       INT AUTO_INCREMENT PRIMARY KEY,
    name            VARCHAR(100) NOT NULL,   -- назва
    ownership_type  VARCHAR(30)  NOT NULL,   -- вид власності
    address         VARCHAR(150) NOT NULL,
    phone           VARCHAR(20)  NOT NULL,
    contact_person  VARCHAR(100) NOT NULL    -- ПІП контактної особи
);

-- Видані кредити
-- client_id допускає NULL: якщо картку клієнта видалено, історія кредиту
-- зберігається (це потрібно, щоб продемонструвати запит 4).
CREATE TABLE loans (
    loan_id       INT AUTO_INCREMENT PRIMARY KEY,
    client_id     INT           NULL,
    loan_type_id  INT           NOT NULL,
    amount        DECIMAL(15,2) NOT NULL CHECK (amount > 0),   -- сума кредиту
    issue_date    DATE          NOT NULL,                      -- дата видачі
    FOREIGN KEY (client_id)    REFERENCES clients (client_id) ON DELETE SET NULL,
    FOREIGN KEY (loan_type_id) REFERENCES loan_types (loan_type_id)
);

-- Повернення коштів (кредит можна погашати частинами)
CREATE TABLE repayments (
    repayment_id  INT AUTO_INCREMENT PRIMARY KEY,
    loan_id       INT           NOT NULL,
    payment_date  DATE          NOT NULL,                      -- дата фактичного повернення
    amount        DECIMAL(15,2) NOT NULL CHECK (amount > 0),
    FOREIGN KEY (loan_id) REFERENCES loans (loan_id) ON DELETE CASCADE
);

-- =====================================================================
--  ТЕСТОВІ ДАНІ (вигадані)
-- =====================================================================

INSERT INTO loan_types (loan_type_id, name, conditions, interest_rate, term_months, penalty_rate) VALUES
(1, 'Оборотний',     'Поповнення обігових коштів, застава товарів',        18.00,  12, 0.10),
(2, 'Інвестиційний', 'Фінансування проєктів, бізнес-план і застава',       15.50,  36, 0.08),
(3, 'Овердрафт',     'Покриття касових розривів, обороти за 6 місяців',    21.00,   3, 0.15),
(4, 'Іпотечний',     'Придбання комерційної нерухомості під іпотеку',      14.00, 120, 0.05),
(5, 'Мікрокредит',   'Без застави, спрощений пакет документів',            24.00,   6, 0.20);

INSERT INTO clients (client_id, name, ownership_type, address, phone, contact_person) VALUES
(1, 'ТОВ «АгроСвіт»',        'Приватна',   'м. Вінниця, вул. Соборна, 12',      '+380000000001', 'Коваленко Ігор Петрович'),
(2, 'ПрАТ «Агротехсервіс»',  'Колективна', 'м. Полтава, вул. Європейська, 40',  '+380000000002', 'Шевчук Олена Василівна'),
(3, 'ТОВ «БудІнвест»',       'Приватна',   'м. Київ, вул. Будівельників, 7',    '+380000000003', 'Мельник Андрій Сергійович'),
(4, 'ДП «Укрлісресурс»',     'Державна',   'м. Житомир, вул. Лісова, 3',        '+380000000004', 'Бондаренко Наталія Іванівна'),
(5, 'КП «Міськводоканал»',   'Комунальна', 'м. Чернівці, вул. Головна, 85',     '+380000000005', 'Ткачук Василь Миколайович'),
(6, 'ТОВ «ТехноПлюс»',       'Приватна',   'м. Львів, вул. Наукова, 21',        '+380000000006', 'Кравець Марія Олегівна'),
(7, 'ФГ «Агродар»',          'Приватна',   'м. Черкаси, вул. Польова, 5',       '+380000000007', 'Лисенко Петро Андрійович'),
(8, 'ТОВ «НоваЛогістика»',   'Приватна',   'м. Одеса, вул. Портова, 18',        '+380000000008', 'Руденко Світлана Юріївна');

INSERT INTO loans (loan_id, client_id, loan_type_id, amount, issue_date) VALUES
( 1, 1,    1,  500000, '2025-01-15'),
( 2, 2,    1,  750000, '2025-01-15'),
( 3, 3,    2, 3000000, '2025-02-10'),
( 4, 4,    4, 5000000, '2025-03-05'),
( 5, 5,    3,  200000, '2025-04-01'),
( 6, 6,    5,  100000, '2025-05-20'),
( 7, 7,    1,  400000, '2025-06-12'),
( 8, 3,    1, 1200000, '2025-07-01'),
( 9, 1,    2, 2000000, '2025-09-18'),
(10, 6,    1,  350000, '2025-10-03'),
(11, 1,    3,  150000, '2026-03-10'),
(12, 7,    5,   80000, '2026-04-22'),
(13, 2,    2, 1800000, '2026-05-15'),
(14, NULL, 5,   50000, '2026-06-30'),
(15, 5,    1,  600000, '2026-08-14'),
(16, 4,    3,  350000, '2026-09-01'),
(17, 6,    5,   90000, '2026-11-05');

INSERT INTO repayments (loan_id, payment_date, amount) VALUES
( 1, '2025-04-15',  150000),
( 1, '2025-08-15',  150000),
( 1, '2025-12-20',  200000),
( 2, '2025-07-15',  250000),
( 2, '2026-01-10',  300000),
( 3, '2026-02-10', 1000000),
( 4, '2025-09-05',  250000),
( 4, '2026-03-05',  250000),
( 5, '2025-06-28',  200000),
( 6, '2025-08-20',   40000),
( 6, '2025-11-18',   60000),
( 7, '2025-12-12',  100000),
( 9, '2026-09-18',  500000),
(11, '2026-05-05',   50000),
(11, '2026-06-09',   50000);


-- =====================================================================
--  ЧАСТИНА 1. ЗАПИТИ НА ОБ'ЄДНАННЯ КІЛЬКОХ ТАБЛИЦЬ
-- =====================================================================

-- 1.1. Кредити з даними про клієнтів і видом кредиту;
--      сортування за датою, а при однаковій даті — за назвою клієнта.
SELECT l.loan_id        AS `№ кредиту`,
       l.issue_date     AS `Дата видачі`,
       l.amount         AS `Сума кредиту`,
       c.name           AS `Клієнт`,
       c.ownership_type AS `Вид власності`,
       c.address        AS `Адреса`,
       c.phone          AS `Телефон`,
       c.contact_person AS `Контактна особа`,
       lt.name          AS `Вид кредиту`
FROM loans AS l
INNER JOIN clients    AS c  ON c.client_id     = l.client_id
INNER JOIN loan_types AS lt ON lt.loan_type_id = l.loan_type_id
ORDER BY l.issue_date, c.name;

-- 1.2. Ланцюжок «кредити — клієнти — види кредитів»:
--      вид кредиту та сума кредиту.
SELECT lt.name  AS `Вид кредиту`,
       l.amount AS `Сума кредиту`
FROM loans AS l
INNER JOIN clients    AS c  ON c.client_id     = l.client_id
INNER JOIN loan_types AS lt ON lt.loan_type_id = l.loan_type_id;

-- 1.3. Кредити, видані в указаному періоді (2025 рік), зі ставкою понад 16 %;
--      сортування за датою та за спаданням суми.
SELECT l.loan_id        AS `№ кредиту`,
       l.issue_date     AS `Дата видачі`,
       l.amount         AS `Сума кредиту`,
       lt.name          AS `Вид кредиту`,
       lt.interest_rate AS `Ставка, %`
FROM loans AS l
INNER JOIN loan_types AS lt ON lt.loan_type_id = l.loan_type_id
WHERE l.issue_date BETWEEN '2025-01-01' AND '2025-12-31'
  AND lt.interest_rate > 16
ORDER BY l.issue_date, l.amount DESC;

-- 1.4. Усі кредити з даними про клієнтів, зокрема й ті,
--      для яких даних про клієнта немає.
SELECT l.loan_id        AS `№ кредиту`,
       l.issue_date     AS `Дата видачі`,
       l.amount         AS `Сума кредиту`,
       c.name           AS `Клієнт`,
       c.phone          AS `Телефон`,
       c.contact_person AS `Контактна особа`
FROM loans AS l
LEFT JOIN clients AS c ON c.client_id = l.client_id
ORDER BY l.loan_id;

-- 1.5 (а). Умова на суму кредиту — в частині з'єднання (ON).
SELECT c.name       AS `Клієнт`,
       l.loan_id    AS `№ кредиту`,
       l.amount     AS `Сума кредиту`
FROM clients AS c
LEFT JOIN loans AS l
       ON l.client_id = c.client_id
      AND l.amount > 1000000
ORDER BY c.name, l.loan_id;

-- 1.5 (б). Та сама умова — в умові вибірки (WHERE).
SELECT c.name       AS `Клієнт`,
       l.loan_id    AS `№ кредиту`,
       l.amount     AS `Сума кредиту`
FROM clients AS c
LEFT JOIN loans AS l
       ON l.client_id = c.client_id
WHERE l.amount > 1000000
ORDER BY c.name, l.loan_id;

/*  Пояснення різниці (на тестових даних: а — 9 рядків, б — 5 рядків).

    (а) Умова в ON визначає, які кредити приєднуються до клієнта.
        LEFT JOIN зберігає всіх клієнтів: якщо кредиту понад 1 000 000
        у клієнта немає, він усе одно є в результаті, а поля кредиту = NULL.

    (б) WHERE фільтрує вже готовий результат з'єднання. Рядки з меншою
        сумою не проходять умову, а для клієнтів без кредитів вираз
        NULL > 1000000 дає UNKNOWN, тому такі рядки теж відкидаються.
        Фактично LEFT JOIN перетворюється на INNER JOIN.                 */

-- 1.6. Для кожного клієнта: кількість кредитів і середня сума;
--      сортування за спаданням кількості.
SELECT c.name                  AS `Клієнт`,
       COUNT(l.loan_id)        AS `Кількість кредитів`,
       ROUND(AVG(l.amount), 2) AS `Середня сума`
FROM clients AS c
LEFT JOIN loans AS l ON l.client_id = c.client_id
GROUP BY c.client_id, c.name
ORDER BY `Кількість кредитів` DESC, c.name;

-- 1.7. Сума та кількість кредитів кожного клієнта за трьома видами кредитів;
--      залишаються групи, де сума поза діапазоном 1 000 000 – 3 000 000.
SELECT c.name        AS `Клієнт`,
       SUM(l.amount) AS `Загальна сума`,
       COUNT(*)      AS `Кількість кредитів`
FROM clients AS c
INNER JOIN loans      AS l  ON l.client_id     = c.client_id
INNER JOIN loan_types AS lt ON lt.loan_type_id = l.loan_type_id
WHERE lt.name IN ('Оборотний', 'Інвестиційний', 'Овердрафт')
GROUP BY c.client_id, c.name
HAVING SUM(l.amount) NOT BETWEEN 1000000 AND 3000000
ORDER BY `Загальна сума` DESC;

-- 1.8. Зведений рядок по всьому ланцюжку з трьома умовами відбору
--      (діапазон суми, три види кредиту, шаблон у назві клієнта)
--      та сортуванням за двома ключами.
SELECT l.issue_date     AS `Дата видачі`,
       c.name           AS `Клієнт`,
       c.ownership_type AS `Вид власності`,
       c.address        AS `Адреса`,
       c.phone          AS `Телефон`,
       c.contact_person AS `Контактна особа`,
       lt.name          AS `Вид кредиту`,
       l.amount         AS `Сума кредиту`
FROM loans AS l
INNER JOIN clients    AS c  ON c.client_id     = l.client_id
INNER JOIN loan_types AS lt ON lt.loan_type_id = l.loan_type_id
WHERE l.amount BETWEEN 100000 AND 2000000
  AND lt.name IN ('Оборотний', 'Інвестиційний', 'Овердрафт')
  AND c.name LIKE '%Агро%'
ORDER BY c.name, l.amount DESC;


-- =====================================================================
--  ЧАСТИНА 2. ВКЛАДЕНІ ЗАПИТИ
-- =====================================================================

-- 2.1. Кредити зі ставкою, що дорівнює найбільшій серед усіх виданих кредитів.
SELECT l.loan_id        AS `№ кредиту`,
       c.name           AS `Клієнт`,
       lt.name          AS `Вид кредиту`,
       lt.interest_rate AS `Ставка, %`,
       l.amount         AS `Сума кредиту`,
       l.issue_date     AS `Дата видачі`
FROM loans AS l
INNER JOIN loan_types AS lt ON lt.loan_type_id = l.loan_type_id
LEFT JOIN  clients    AS c  ON c.client_id     = l.client_id
WHERE lt.interest_rate = (SELECT MAX(lt2.interest_rate)
                          FROM loans AS l2
                          INNER JOIN loan_types AS lt2
                                  ON lt2.loan_type_id = l2.loan_type_id)
ORDER BY l.loan_id;

-- 2.2. Кредити, сума яких менша від середньої суми за всіма кредитами.
SELECT loan_id    AS `№ кредиту`,
       client_id  AS `Код клієнта`,
       amount     AS `Сума кредиту`,
       issue_date AS `Дата видачі`
FROM loans
WHERE amount < (SELECT AVG(amount) FROM loans)
ORDER BY amount;

-- 2.3. Клієнти, які мають хоча б один кредит на суму понад 1 000 000.
SELECT c.client_id      AS `Код клієнта`,
       c.name           AS `Клієнт`,
       c.ownership_type AS `Вид власності`,
       c.phone          AS `Телефон`,
       c.contact_person AS `Контактна особа`
FROM clients AS c
WHERE EXISTS (SELECT 1
              FROM loans AS l
              WHERE l.client_id = c.client_id
                AND l.amount > 1000000)
ORDER BY c.name;

-- 2.4. Для кожного клієнта — його кредит із найбільшою сумою
--      (корельований підзапит: максимум обчислюється окремо для клієнта).
SELECT c.name       AS `Клієнт`,
       l.loan_id    AS `№ кредиту`,
       lt.name      AS `Вид кредиту`,
       l.amount     AS `Сума кредиту`,
       l.issue_date AS `Дата видачі`
FROM loans AS l
INNER JOIN clients    AS c  ON c.client_id     = l.client_id
INNER JOIN loan_types AS lt ON lt.loan_type_id = l.loan_type_id
WHERE l.amount = (SELECT MAX(l2.amount)
                  FROM loans AS l2
                  WHERE l2.client_id = l.client_id)
ORDER BY c.name;


-- =====================================================================
--  ЧАСТИНА 3. ДОДАТКОВІ ЗАПИТИ
-- =====================================================================

-- 3.1. Для кожного виду кредитів — три клієнти з найбільшою заборгованістю.
--      Заборгованість = сума кредиту мінус повернуті кошти
--      (без урахування відсотків і штрафів).
WITH paid AS (               -- скільки повернуто за кожним кредитом
    SELECT loan_id, SUM(amount) AS paid_sum
    FROM repayments
    GROUP BY loan_id
),
debts AS (                   -- борг клієнта за кожним видом кредиту
    SELECT l.loan_type_id,
           l.client_id,
           SUM(l.amount - COALESCE(p.paid_sum, 0)) AS debt
    FROM loans AS l
    LEFT JOIN paid AS p ON p.loan_id = l.loan_id
    WHERE l.client_id IS NOT NULL
    GROUP BY l.loan_type_id, l.client_id
),
ranked AS (                  -- місце клієнта всередині виду кредиту
    SELECT loan_type_id,
           client_id,
           debt,
           ROW_NUMBER() OVER (PARTITION BY loan_type_id
                              ORDER BY debt DESC, client_id) AS place
    FROM debts
    WHERE debt > 0
)
SELECT lt.name AS `Вид кредиту`,
       r.place AS `Місце`,
       c.name  AS `Клієнт`,
       r.debt  AS `Заборгованість`
FROM ranked AS r
INNER JOIN loan_types AS lt ON lt.loan_type_id = r.loan_type_id
INNER JOIN clients    AS c  ON c.client_id     = r.client_id
WHERE r.place <= 3
ORDER BY lt.name, r.place;

-- 3.2. Для кожного кредиту, що погашався частинами, — залишок після кожного платежу.
--      «Частинами» = є хоча б один платіж, менший за суму кредиту.
SELECT l.loan_id      AS `№ кредиту`,
       c.name         AS `Клієнт`,
       l.amount       AS `Сума кредиту`,
       r.payment_date AS `Дата платежу`,
       r.amount       AS `Платіж`,
       l.amount - SUM(r.amount) OVER (PARTITION BY l.loan_id
                                      ORDER BY r.payment_date, r.repayment_id)
                      AS `Залишок`
FROM loans AS l
INNER JOIN repayments AS r ON r.loan_id   = l.loan_id
LEFT JOIN  clients    AS c ON c.client_id = l.client_id
WHERE EXISTS (SELECT 1
              FROM repayments AS r2
              WHERE r2.loan_id = l.loan_id
                AND r2.amount < l.amount)
ORDER BY l.loan_id, r.payment_date, r.repayment_id;
