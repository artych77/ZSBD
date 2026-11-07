SELECT COUNT(*) FROM HR.EMPLOYEES;

DROP TABLE JOB_HISTORY CASCADE CONSTRAINTS;
DROP TABLE EMPLOYEES CASCADE CONSTRAINTS;
DROP TABLE DEPARTMENTS CASCADE CONSTRAINTS;
DROP TABLE LOCATIONS CASCADE CONSTRAINTS;
DROP TABLE COUNTRIES CASCADE CONSTRAINTS;
DROP TABLE REGIONS CASCADE CONSTRAINTS;
DROP TABLE JOBS CASCADE CONSTRAINTS;
DROP TABLE TEST_ODZYSKIWANIA;

CREATE TABLE REGIONS AS
SELECT * FROM HR.REGIONS;

CREATE TABLE COUNTRIES AS
SELECT * FROM HR.COUNTRIES;

CREATE TABLE LOCATIONS AS
SELECT * FROM HR.LOCATIONS;

CREATE TABLE DEPARTMENTS AS
SELECT * FROM HR.DEPARTMENTS;

CREATE TABLE JOBS AS
SELECT * FROM HR.JOBS;

CREATE TABLE EMPLOYEES AS
SELECT * FROM HR.EMPLOYEES;

CREATE TABLE JOB_HISTORY AS
SELECT * FROM HR.JOB_HISTORY;

ALTER TABLE REGIONS
ADD CONSTRAINT pk_regions PRIMARY KEY (region_id);

ALTER TABLE COUNTRIES
ADD CONSTRAINT pk_countries PRIMARY KEY (country_id);

ALTER TABLE LOCATIONS
ADD CONSTRAINT pk_locations PRIMARY KEY (location_id);

ALTER TABLE DEPARTMENTS
ADD CONSTRAINT pk_departments PRIMARY KEY (department_id);

ALTER TABLE JOBS
ADD CONSTRAINT pk_jobs PRIMARY KEY (job_id);

ALTER TABLE EMPLOYEES
ADD CONSTRAINT pk_employees PRIMARY KEY (employee_id);

ALTER TABLE JOB_HISTORY
ADD CONSTRAINT pk_job_history
PRIMARY KEY (employee_id, start_date);

ALTER TABLE COUNTRIES
ADD CONSTRAINT fk_countries_regions
FOREIGN KEY (region_id) REFERENCES REGIONS(region_id);

ALTER TABLE LOCATIONS
ADD CONSTRAINT fk_locations_countries
FOREIGN KEY (country_id) REFERENCES COUNTRIES(country_id);

ALTER TABLE DEPARTMENTS
ADD CONSTRAINT fk_departments_locations
FOREIGN KEY (location_id) REFERENCES LOCATIONS(location_id);

ALTER TABLE EMPLOYEES
ADD CONSTRAINT fk_employees_jobs
FOREIGN KEY (job_id) REFERENCES JOBS(job_id);

ALTER TABLE EMPLOYEES
ADD CONSTRAINT fk_employees_departments
FOREIGN KEY (department_id) REFERENCES DEPARTMENTS(department_id);

ALTER TABLE EMPLOYEES
ADD CONSTRAINT fk_employees_manager
FOREIGN KEY (manager_id) REFERENCES EMPLOYEES(employee_id);

ALTER TABLE DEPARTMENTS
ADD CONSTRAINT fk_departments_manager
FOREIGN KEY (manager_id) REFERENCES EMPLOYEES(employee_id);

ALTER TABLE JOB_HISTORY
ADD CONSTRAINT fk_history_employee
FOREIGN KEY (employee_id) REFERENCES EMPLOYEES(employee_id);

ALTER TABLE JOB_HISTORY
ADD CONSTRAINT fk_history_job
FOREIGN KEY (job_id) REFERENCES JOBS(job_id);

ALTER TABLE JOB_HISTORY
ADD CONSTRAINT fk_history_department
FOREIGN KEY (department_id) REFERENCES DEPARTMENTS(department_id);

SELECT COUNT(*) FROM EMPLOYEES;
SELECT COUNT(*) FROM DEPARTMENTS;
SELECT COUNT(*) FROM JOBS;

SELECT last_name || ' - ' || salary AS wynagrodzenie
FROM employees
WHERE department_id IN (20, 50)
  AND salary BETWEEN 2000 AND 7000
ORDER BY last_name;

SELECT hire_date, last_name, &&kolumna AS wybrana_kolumna
FROM employees
WHERE manager_id IS NOT NULL
  AND hire_date >= DATE '2005-01-01'
  AND hire_date < DATE '2006-01-01'
ORDER BY &&kolumna;

UNDEFINE kolumna;

SELECT first_name || ' ' || last_name AS pracownik,
       salary,
       phone_number
FROM employees
WHERE LOWER(last_name) LIKE '__e%'
  AND LOWER(first_name) LIKE '%' || LOWER('&fragment') || '%'
ORDER BY 1 DESC, 2 ASC;

SELECT first_name,
       last_name,
       ROUND(MONTHS_BETWEEN(SYSDATE, hire_date)) AS miesiace,
       CASE
           WHEN MONTHS_BETWEEN(SYSDATE, hire_date) <= 150
               THEN salary * 0.10
           WHEN MONTHS_BETWEEN(SYSDATE, hire_date) <= 200
               THEN salary * 0.20
           ELSE salary * 0.30
       END AS wysokosc_dodatku
FROM employees
ORDER BY miesiace;

SELECT department_id,
       SUM(salary) AS suma_zarobkow,
       ROUND(AVG(salary)) AS srednia_zarobkow
FROM employees
GROUP BY department_id
HAVING MIN(salary) > 5000;

SELECT e.last_name,
       e.department_id,
       d.department_name,
       e.job_id
FROM employees e
JOIN departments d ON e.department_id = d.department_id
JOIN locations l ON d.location_id = l.location_id
WHERE l.city = 'Toronto';

SELECT j.first_name || ' ' || j.last_name AS jennifer,
       e.first_name || ' ' || e.last_name AS wspolpracownik
FROM employees j
JOIN employees e
  ON j.department_id = e.department_id
WHERE j.first_name = 'Jennifer'
  AND j.employee_id <> e.employee_id;
  
SELECT d.department_id, d.department_name
FROM departments d
LEFT JOIN employees e
  ON d.department_id = e.department_id
WHERE e.employee_id IS NULL;

SELECT first_name, last_name, salary
FROM employees
WHERE salary > (
    SELECT AVG(salary)
    FROM employees
)
ORDER BY salary DESC;

SELECT e.employee_id,
       e.first_name,
       e.last_name,
       e.department_id
FROM employees e
WHERE EXISTS (
    SELECT 1
    FROM employees e2
    WHERE e2.department_id = e.department_id
      AND LOWER(e2.last_name) LIKE '%u%'
)
ORDER BY e.department_id, e.last_name;

SELECT first_name, last_name, hire_date
FROM employees
WHERE hire_date < (
    SELECT AVG(hire_date - DATE '1970-01-01')
           + DATE '1970-01-01'
    FROM employees
);

SELECT d.department_name,
       COUNT(e.employee_id) AS liczba_pracownikow,
       ROUND(AVG(e.salary)) AS srednia_pensja
FROM departments d
LEFT JOIN employees e
  ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
ORDER BY liczba_pracownikow DESC;

SELECT first_name, last_name, salary
FROM employees
WHERE salary < ANY (
    SELECT e.salary
    FROM employees e
    JOIN departments d
      ON e.department_id = d.department_id
    WHERE d.department_name = 'IT'
      AND e.salary IS NOT NULL
);

SELECT DISTINCT d.department_name
FROM departments d
JOIN employees e
  ON d.department_id = e.department_id
WHERE e.salary > (
    SELECT AVG(salary)
    FROM employees
);

SELECT j.job_title,
       ROUND(AVG(e.salary)) AS srednia_pensja
FROM jobs j
JOIN employees e ON j.job_id = e.job_id
GROUP BY j.job_id, j.job_title
ORDER BY srednia_pensja DESC
FETCH FIRST 5 ROWS ONLY;

SELECT r.region_name,
       COUNT(DISTINCT c.country_id) AS liczba_krajow,
       COUNT(DISTINCT e.employee_id) AS liczba_pracownikow
FROM regions r
LEFT JOIN countries c
  ON r.region_id = c.region_id
LEFT JOIN locations l
  ON c.country_id = l.country_id
LEFT JOIN departments d
  ON l.location_id = d.location_id
LEFT JOIN employees e
  ON d.department_id = e.department_id
GROUP BY r.region_id, r.region_name
ORDER BY r.region_name;

SELECT e.first_name,
       e.last_name,
       e.salary AS pensja_pracownika,
       m.first_name AS imie_menadzera,
       m.last_name AS nazwisko_menadzera,
       m.salary AS pensja_menadzera
FROM employees e
JOIN employees m
  ON e.manager_id = m.employee_id
WHERE e.salary > m.salary;

SELECT EXTRACT(MONTH FROM hire_date) AS miesiac,
       COUNT(*) AS liczba_pracownikow
FROM employees
GROUP BY EXTRACT(MONTH FROM hire_date)
ORDER BY miesiac;

SELECT d.department_name,
       ROUND(AVG(e.salary), 2) AS srednia_pensja
FROM departments d
JOIN employees e
  ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
ORDER BY srednia_pensja DESC
FETCH FIRST 3 ROWS ONLY;