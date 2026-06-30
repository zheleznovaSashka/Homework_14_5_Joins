-- ============================================================
-- Модуль 14 - 5: Базы Данных - Объединения
-- База данных: Hospital
-- ============================================================

USE Hospital;
GO

-- ============================================================
-- 1. ЗАПРОСЫ С EXISTS (2 шт.)
-- ============================================================

-- Запрос 1.1: Врачи, у которых есть хотя бы одно обследование
SELECT
    d.Surname + ' ' + d.Name AS Врач,
    d.Salary AS Зарплата
FROM Doctors d
WHERE EXISTS (
    SELECT 1
    FROM DoctorsExaminations de
    WHERE de.DoctorId = d.Id
)
ORDER BY d.Surname;
GO

-- Запрос 1.2: Отделения, в которых есть хотя бы одно пожертвование
SELECT
    dep.Name AS Отделение,
    dep.Building AS Корпус
FROM Departments dep
WHERE EXISTS (
    SELECT 1
    FROM Donations don
    WHERE don.DepartmentId = dep.Id
)
ORDER BY dep.Name;
GO

-- ============================================================
-- 2. ЗАПРОСЫ С ANY / SOME (2 шт.)
-- ============================================================

-- Запрос 2.1: Врачи с зарплатой выше зарплаты любого врача из отделения 1 (ANY)
SELECT
    d.Surname + ' ' + d.Name AS Врач,
    d.Salary AS Зарплата,
    d.Premium AS Надбавка
FROM Doctors d
WHERE d.Salary > ANY (
    SELECT Salary
    FROM Doctors d2
    JOIN DoctorsExaminations de ON d2.Id = de.DoctorId
    JOIN Wards w ON de.WardId = w.Id
    WHERE w.DepartmentId = 1
)
ORDER BY d.Salary DESC;
GO

-- Запрос 2.2: Врачи с надбавкой выше надбавки хотя бы одного врача из отделения 2 (SOME)
SELECT
    d.Surname + ' ' + d.Name AS Врач,
    d.Premium AS Надбавка,
    d.Salary AS Зарплата
FROM Doctors d
WHERE d.Premium > SOME (
    SELECT Premium
    FROM Doctors d2
    JOIN DoctorsExaminations de ON d2.Id = de.DoctorId
    JOIN Wards w ON de.WardId = w.Id
    WHERE w.DepartmentId = 2
)
ORDER BY d.Premium DESC;
GO

-- ============================================================
-- 3. ЗАПРОС С ALL
-- ============================================================

-- Запрос 3: Врачи с зарплатой выше всех врачей из отделения 3
SELECT
    d.Surname + ' ' + d.Name AS Врач,
    d.Salary AS Зарплата
FROM Doctors d
WHERE d.Salary > ALL (
    SELECT Salary
    FROM Doctors d2
    JOIN DoctorsExaminations de ON d2.Id = de.DoctorId
    JOIN Wards w ON de.WardId = w.Id
    WHERE w.DepartmentId = 3
)
ORDER BY d.Salary DESC;
GO

-- ============================================================
-- 4. ЗАПРОС С ANY/SOME + ALL (сочетание)
-- ============================================================

-- Запрос 4: Врачи с зарплатой выше средней зарплаты по их отделению
SELECT
    d.Surname + ' ' + d.Name AS Врач,
    d.Salary AS Зарплата,
    dep.Name AS Отделение,
    (SELECT AVG(d2.Salary)
     FROM Doctors d2
     JOIN DoctorsExaminations de2 ON d2.Id = de2.DoctorId
     JOIN Wards w2 ON de2.WardId = w2.Id
     WHERE w2.DepartmentId = dep.Id) AS Средняя_по_отделению
FROM Doctors d
JOIN DoctorsExaminations de ON d.Id = de.DoctorId
JOIN Wards w ON de.WardId = w.Id
JOIN Departments dep ON w.DepartmentId = dep.Id
WHERE d.Salary > (
    SELECT AVG(d2.Salary)
    FROM Doctors d2
    JOIN DoctorsExaminations de2 ON d2.Id = de2.DoctorId
    JOIN Wards w2 ON de2.WardId = w2.Id
    WHERE w2.DepartmentId = dep.Id
)
GROUP BY d.Surname, d.Name, d.Salary, dep.Name, dep.Id
ORDER BY d.Salary DESC;
GO

-- ============================================================
-- 5. ЗАПРОС НА UNION
-- ============================================================

-- Запрос 5: Список всех названий отделений и спонсоров
SELECT
    Name AS Название,
    'Отделение' AS Тип
FROM Departments
UNION
SELECT
    Name AS Название,
    'Спонсор' AS Тип
FROM Sponsors
ORDER BY Тип, Название;
GO

-- ============================================================
-- 6. ЗАПРОС НА UNION ALL
-- ============================================================

-- Запрос 6: Список всех врачей и спонсоров (с дубликатами)
SELECT
    Surname + ' ' + Name AS Имя,
    'Врач' AS Роль
FROM Doctors
UNION ALL
SELECT
    Name AS Имя,
    'Спонсор' AS Роль
FROM Sponsors
ORDER BY Роль, Имя;
GO

-- ============================================================
-- 7. ЗАПРОСЫ НА JOIN (INNER, LEFT, RIGHT, LEFT+RIGHT, FULL)
-- ============================================================

-- Запрос 7.1: INNER JOIN - Врачи с обследованиями
SELECT
    d.Surname + ' ' + d.Name AS Врач,
    e.Name AS Обследование,
    de.StartTime AS Начало
FROM DoctorsExaminations de
INNER JOIN Doctors d ON de.DoctorId = d.Id
INNER JOIN Examinations e ON de.ExaminationId = e.Id
ORDER BY d.Surname;
GO

-- Запрос 7.2: LEFT JOIN - Все врачи и их обследования (даже если нет обследований)
SELECT
    d.Surname + ' ' + d.Name AS Врач,
    e.Name AS Обследование,
    de.StartTime AS Начало
FROM Doctors d
LEFT JOIN DoctorsExaminations de ON d.Id = de.DoctorId
LEFT JOIN Examinations e ON de.ExaminationId = e.Id
ORDER BY d.Surname;
GO

-- Запрос 7.3: RIGHT JOIN - Все обследования и их врачи (даже если нет врачей)
SELECT
    d.Surname + ' ' + d.Name AS Врач,
    e.Name AS Обследование,
    de.StartTime AS Начало
FROM DoctorsExaminations de
RIGHT JOIN Doctors d ON de.DoctorId = d.Id
RIGHT JOIN Examinations e ON de.ExaminationId = e.Id
ORDER BY e.Name;
GO

-- Запрос 7.4: LEFT + RIGHT JOIN - Все врачи и все обследования
SELECT
    d.Surname + ' ' + d.Name AS Врач,
    e.Name AS Обследование,
    de.StartTime AS Начало
FROM Doctors d
LEFT JOIN DoctorsExaminations de ON d.Id = de.DoctorId
RIGHT JOIN Examinations e ON de.ExaminationId = e.Id
ORDER BY d.Surname, e.Name;
GO

-- Запрос 7.5: FULL JOIN - Все врачи и все спонсоры (полное объединение)
SELECT
    d.Surname + ' ' + d.Name AS Врач,
    s.Name AS Спонсор,
    'Связь' AS Тип_связи
FROM Doctors d
FULL JOIN Sponsors s ON 1 = 0  -- Нет прямой связи, просто объединяем
ORDER BY d.Surname, s.Name;
GO