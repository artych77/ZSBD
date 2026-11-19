CREATE VIEW v_wysokie_pensje AS
SELECT *
FROM employees
WHERE salary > 6000;

SELECT * FROM v_wysokie_pensje;

CREATE OR REPLACE VIEW v_wysokie_pensje AS
SELECT *
FROM employees
WHERE salary > 12000;

DROP VIEW v_wysokie_pensje;

CREATE OR REPLACE VIEW v_finance AS
SELECT e.employee_id,
       e.last_name,
       e.first_name
FROM employees e
JOIN departments d
    ON e.department_id = d.department_id
WHERE d.department_name = 'Finance';

SELECT * FROM v_finance;

CREATE OR REPLACE VIEW v_pensje AS
SELECT employee_id,
       last_name,
       first_name,
       salary,
       job_id,
       email,
       hire_date
FROM employees
WHERE salary BETWEEN 5000 AND 12000;

SELECT * FROM v_pensje;

INSERT INTO v_pensje (
    employee_id, last_name, first_name,
    salary, job_id, email, hire_date
)
VALUES (
    9999, 'Testowy', 'Adam',
    7000, 'IT_PROG', 'TEST9999',
    DATE '2026-11-19'
);

SELECT * FROM v_pensje
WHERE employee_id = 9999;

UPDATE v_pensje
SET salary = 8500
WHERE employee_id = 9999;

DELETE FROM v_pensje
WHERE employee_id = 9999;

CREATE OR REPLACE VIEW v_statystyki AS
SELECT d.department_id,
       d.department_name,
       COUNT(e.employee_id) AS liczba_pracownikow,
       ROUND(AVG(e.salary), 2) AS srednia_pensja,
       MAX(e.salary) AS najwyzsza_pensja
FROM departments d
JOIN employees e
    ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
HAVING COUNT(e.employee_id) >= 4;

SELECT * FROM v_statystyki;

INSERT INTO v_statystyki (
    department_id, department_name,
    liczba_pracownikow, srednia_pensja,
    najwyzsza_pensja
)
VALUES (999, 'Test', 4, 6000, 9000);

CREATE OR REPLACE VIEW v_pensje_check AS
SELECT employee_id,
       last_name,
       first_name,
       salary,
       job_id,
       email,
       hire_date
FROM employees
WHERE salary BETWEEN 5000 AND 12000
WITH CHECK OPTION;

INSERT INTO v_pensje_check
VALUES (
    9998, 'Kowal', 'Piotr',
    8000, 'IT_PROG', 'TEST9998',
    DATE '2026-11-19'
);

INSERT INTO v_pensje_check
VALUES (
    9997, 'Nowak', 'Jan',
    15000, 'IT_PROG', 'TEST9997',
    DATE '2026-11-19'
);

DELETE FROM employees WHERE employee_id = 9998;

CREATE MATERIALIZED VIEW v_managerowie
BUILD IMMEDIATE
REFRESH COMPLETE ON DEMAND
AS
SELECT DISTINCT
       m.employee_id,
       m.first_name,
       m.last_name,
       d.department_name
FROM employees m
JOIN employees e
    ON e.manager_id = m.employee_id
LEFT JOIN departments d
    ON m.department_id = d.department_id;
    
    BEGIN
    DBMS_MVIEW.REFRESH('V_MANAGEROWIE');
END;
/

CREATE OR REPLACE VIEW v_najlepiej_oplacani AS
SELECT employee_id,
       first_name,
       last_name,
       salary
FROM (
    SELECT employee_id,
           first_name,
           last_name,
           salary,
           ROW_NUMBER() OVER (
               ORDER BY salary DESC, employee_id
           ) AS rn
    FROM employees
)
WHERE rn <= 10;

SELECT *
FROM v_najlepiej_oplacani
ORDER BY salary DESC, employee_id;