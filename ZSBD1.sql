CREATE TABLE REGIONS (
    region_id NUMBER(4) PRIMARY KEY,
    region_name VARCHAR2(50)
);

CREATE TABLE COUNTRIES (
    country_id NUMBER(4) PRIMARY KEY,
    country_name VARCHAR2(50),
    region_id NUMBER(4)
);

ALTER TABLE COUNTRIES
ADD CONSTRAINT fk_countries_regions
FOREIGN KEY (region_id)
REFERENCES REGIONS(region_id);

INSERT INTO COUNTRIES (country_id, country_name, region_id)
VALUES ('PL', 'Polska', 1);

INSERT INTO REGIONS (region_id, region_name)
VALUES (1, 'Europa');

SELECT column_name, data_type
FROM user_tab_columns
WHERE table_name = 'COUNTRIES'
ORDER BY column_id;

ALTER TABLE COUNTRIES
MODIFY country_id CHAR(2);

CREATE TABLE LOCATIONS (
    location_id NUMBER(4) PRIMARY KEY,
    street_address VARCHAR2(100),
    postal_code VARCHAR2(20),
    city VARCHAR2(50),
    state_province VARCHAR2(50),
    country_id CHAR(2),

    CONSTRAINT fk_locations_countries
    FOREIGN KEY (country_id)
    REFERENCES COUNTRIES(country_id)
);

INSERT INTO LOCATIONS (
    location_id,
    street_address,
    postal_code,
    city,
    state_province,
    country_id
)
VALUES (
    1,
    'ul. Grunwaldzka 10',
    '10-001',
    'Olsztyn',
    'Warminsko-Mazurskie',
    'PL'
);

SELECT * FROM LOCATIONS;

CREATE TABLE DEPARTMENTS (
    department_id NUMBER(4) PRIMARY KEY,
    department_name VARCHAR2(50) NOT NULL,
    manager_id NUMBER(6),
    location_id NUMBER(4)
);

ALTER TABLE DEPARTMENTS
ADD CONSTRAINT fk_departments_locations
FOREIGN KEY (location_id)
REFERENCES LOCATIONS(location_id);

INSERT INTO DEPARTMENTS (
    department_id,
    department_name,
    location_id
)
VALUES (
    1,
    'Informatyka',
    1
);

SELECT * FROM DEPARTMENTS;

CREATE TABLE JOBS (
    job_id NUMBER(4) PRIMARY KEY,
    job_title VARCHAR2(50) NOT NULL,
    min_salary NUMBER(10,2),
    max_salary NUMBER(10,2)
);

ALTER TABLE JOBS
ADD CONSTRAINT chk_jobs_salary
CHECK (max_salary - min_salary >= 2000);

INSERT INTO JOBS (
    job_id,
    job_title,
    min_salary,
    max_salary
)
VALUES (
    1,
    'Programista',
    5000,
    9000
);

INSERT INTO JOBS VALUES (2, 'Analityk', 4000, 7000);

INSERT INTO JOBS VALUES (3, 'Administrator', 4500, 7500);

INSERT INTO JOBS VALUES (4, 'Specjalista BHP', 3500, 6500);

SELECT * FROM JOBS;

CREATE TABLE EMPLOYEES (
    employee_id NUMBER(6) PRIMARY KEY,
    first_name VARCHAR2(50),
    last_name VARCHAR2(50) NOT NULL,
    email VARCHAR2(100),
    phone_number VARCHAR2(20),
    hire_date DATE NOT NULL,
    job_id NUMBER(4),
    salary NUMBER(10,2),
    commission_pct NUMBER(4,2),
    manager_id NUMBER(6),
    department_id NUMBER(4)
);

ALTER TABLE EMPLOYEES
ADD CONSTRAINT fk_employees_jobs
FOREIGN KEY (job_id)
REFERENCES JOBS(job_id);

ALTER TABLE EMPLOYEES
ADD CONSTRAINT fk_employees_departments
FOREIGN KEY (department_id)
REFERENCES DEPARTMENTS(department_id);

ALTER TABLE EMPLOYEES
ADD CONSTRAINT fk_employees_manager
FOREIGN KEY (manager_id)
REFERENCES EMPLOYEES(employee_id);

ALTER TABLE DEPARTMENTS
ADD CONSTRAINT fk_departments_manager
FOREIGN KEY (manager_id)
REFERENCES EMPLOYEES(employee_id);

INSERT INTO EMPLOYEES (
    employee_id, first_name, last_name,
    email, hire_date, job_id, salary,
    department_id
)
VALUES (
    1, 'Jan', 'Kowalski',
    'jan@example.com', DATE '2024-01-10',
    1, 7000, 1
);

INSERT INTO EMPLOYEES (
    employee_id, first_name, last_name,
    email, hire_date, job_id, salary,
    department_id
)
VALUES (
    2, 'Anna', 'Nowak',
    'anna@example.com', DATE '2024-02-15',
    2, 5500, 1
);

INSERT INTO EMPLOYEES (
    employee_id, first_name, last_name,
    email, hire_date, job_id, salary,
    department_id
)
VALUES (
    3, 'Piotr', 'Wisniewski',
    'piotr@example.com', DATE '2024-03-20',
    3, 6000, 1
);

INSERT INTO EMPLOYEES (
    employee_id, first_name, last_name,
    email, hire_date, job_id, salary,
    department_id
)
VALUES (
    4, 'Maria', 'Zielinska',
    'maria@example.com', DATE '2024-04-05',
    4, 4500, 1
);

SELECT employee_id, first_name, last_name,
       job_id, salary, manager_id, department_id
FROM EMPLOYEES;

UPDATE EMPLOYEES
SET manager_id = 1
WHERE employee_id IN (2, 3);

CREATE TABLE JOB_HISTORY (
    employee_id NUMBER(6),
    start_date DATE,
    end_date DATE,
    job_id NUMBER(4),
    department_id NUMBER(4),

    CONSTRAINT pk_job_history
    PRIMARY KEY (employee_id, start_date)
);

ALTER TABLE JOB_HISTORY
ADD CONSTRAINT fk_history_employee
FOREIGN KEY (employee_id)
REFERENCES EMPLOYEES(employee_id);

ALTER TABLE JOB_HISTORY
ADD CONSTRAINT fk_history_job
FOREIGN KEY (job_id)
REFERENCES JOBS(job_id);

ALTER TABLE JOB_HISTORY
ADD CONSTRAINT fk_history_department
FOREIGN KEY (department_id)
REFERENCES DEPARTMENTS(department_id);

INSERT INTO JOB_HISTORY (
    employee_id,
    start_date,
    end_date,
    job_id,
    department_id
)
VALUES (
    2,
    DATE '2023-01-01',
    DATE '2023-12-31',
    2,
    1
);

SELECT * FROM JOB_HISTORY;

UPDATE JOBS
SET min_salary = min_salary + 500,
    max_salary = max_salary + 500
WHERE LOWER(job_title) LIKE '%b%'
   OR LOWER(job_title) LIKE '%s%';
   
COMMIT;

SELECT *
FROM JOBS
WHERE max_salary > 9000;

DELETE FROM JOBS
WHERE max_salary > 9000;

UPDATE EMPLOYEES
SET job_id = 2
WHERE job_id = 1;

COMMIT;

SHOW PARAMETER recyclebin;

SELECT *
FROM USER_RECYCLEBIN;

CREATE TABLE TEST_ODZYSKIWANIA (
    id NUMBER PRIMARY KEY,
    nazwa VARCHAR2(50)
);

INSERT INTO TEST_ODZYSKIWANIA
VALUES (1, 'Test');

COMMIT;

DROP TABLE TEST_ODZYSKIWANIA;

SELECT original_name, object_name, droptime
FROM USER_RECYCLEBIN
WHERE original_name = 'TEST_ODZYSKIWANIA';

FLASHBACK TABLE TEST_ODZYSKIWANIA TO BEFORE DROP;

SELECT * FROM TEST_ODZYSKIWANIA;

INSERT INTO TEST_ODZYSKIWANIA
VALUES (1, 'Test odzyskiwania');

COMMIT;

DROP TABLE TEST_ODZYSKIWANIA;

FLASHBACK TABLE TEST_ODZYSKIWANIA TO BEFORE DROP;

SELECT * FROM TEST_ODZYSKIWANIA;