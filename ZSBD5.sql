SET SERVEROUTPUT ON;

DECLARE
    numer_max NUMBER;
    nazwa_nowego departments.department_name%TYPE := 'EDUCATION';
BEGIN
    SELECT MAX(department_id)
    INTO numer_max
    FROM departments;

    DBMS_OUTPUT.PUT_LINE('Maksymalny numer: ' || numer_max);

    INSERT INTO departments (department_id, department_name)
    VALUES (numer_max + 10, nazwa_nowego);

    DBMS_OUTPUT.PUT_LINE('Dodano departament: ' || nazwa_nowego);
END;
/

DECLARE
    numer_max NUMBER;
    nazwa_nowego departments.department_name%TYPE := 'EDUCATION';
BEGIN
    SELECT MAX(department_id)
    INTO numer_max
    FROM departments;

    INSERT INTO departments (department_id, department_name)
    VALUES (numer_max + 10, nazwa_nowego);

    UPDATE departments
    SET location_id = 3000
    WHERE department_id = numer_max + 10;

    DBMS_OUTPUT.PUT_LINE('Dodano departament i zmieniono lokalizacje.');
END;
/

CREATE TABLE nowa (
    wartosc VARCHAR2(10)
);

BEGIN
    FOR i IN 1..10 LOOP
        IF i NOT IN (4, 6) THEN
            INSERT INTO nowa (wartosc)
            VALUES (TO_CHAR(i));
        END IF;
    END LOOP;
END;
/

SELECT * FROM nowa ORDER BY TO_NUMBER(wartosc);


DECLARE
    v_kraj countries%ROWTYPE;
BEGIN
    SELECT *
    INTO v_kraj
    FROM countries
    WHERE country_id = 'CA';

    DBMS_OUTPUT.PUT_LINE('Kraj: ' || v_kraj.country_name);
    DBMS_OUTPUT.PUT_LINE('Region ID: ' || v_kraj.region_id);
END;
/



SAVEPOINT przed_podwyzka;

DECLARE
    v_job jobs%ROWTYPE;
    v_licznik NUMBER := 0;

    CURSOR c_jobs IS
        SELECT *
        FROM jobs
        WHERE UPPER(job_title) LIKE '%MANAGER%';
BEGIN
    FOR r IN c_jobs LOOP
        v_job := r;

        UPDATE jobs
        SET min_salary = v_job.min_salary * 1.05
        WHERE job_id = v_job.job_id;

        v_licznik := v_licznik + SQL%ROWCOUNT;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE(
        'Zaktualizowano: ' || v_licznik
    );
END;
/

ROLLBACK TO przed_podwyzka;

DECLARE
    v_job jobs%ROWTYPE;
BEGIN
    SELECT *
    INTO v_job
    FROM (
        SELECT *
        FROM jobs
        ORDER BY max_salary DESC NULLS LAST, job_id
    )
    WHERE ROWNUM = 1;

    DBMS_OUTPUT.PUT_LINE('Stanowisko: ' || v_job.job_title);
    DBMS_OUTPUT.PUT_LINE('Job ID: ' || v_job.job_id);
    DBMS_OUTPUT.PUT_LINE('Maksymalna pensja: ' || v_job.max_salary);
END;
/

DECLARE
    CURSOR c_kraje(p_region_id NUMBER) IS
        SELECT c.country_name,
               (
                   SELECT COUNT(*)
                   FROM employees e
                   JOIN departments d
                     ON e.department_id = d.department_id
                   JOIN locations l
                     ON d.location_id = l.location_id
                   WHERE l.country_id = c.country_id
               ) AS liczba_pracownikow
        FROM countries c
        WHERE c.region_id = p_region_id;
BEGIN
    FOR r IN c_kraje(1) LOOP
        DBMS_OUTPUT.PUT_LINE(
            r.country_name || ' - ' ||
            r.liczba_pracownikow || ' pracownikow'
        );
    END LOOP;
END;
/

DECLARE
    CURSOR c_pracownicy IS
        SELECT last_name, salary
        FROM employees
        WHERE department_id = 50;
BEGIN
    FOR r IN c_pracownicy LOOP
        IF r.salary > 3100 THEN
            DBMS_OUTPUT.PUT_LINE(
                r.last_name || ' - nie dawać podwyżki'
            );
        ELSE
            DBMS_OUTPUT.PUT_LINE(
                r.last_name || ' - dać podwyżkę'
            );
        END IF;
    END LOOP;
END;
/

DECLARE
    CURSOR c_pracownicy(
        p_min NUMBER,
        p_max NUMBER,
        p_imie VARCHAR2
    ) IS
        SELECT first_name, last_name, salary
        FROM employees
        WHERE salary BETWEEN p_min AND p_max
          AND UPPER(first_name) LIKE '%' || UPPER(p_imie) || '%';
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- GRUPA A: 1000-5000 ---');

    FOR r IN c_pracownicy(1000, 5000, 'a') LOOP
        DBMS_OUTPUT.PUT_LINE(
            r.first_name || ' ' || r.last_name ||
            ' - ' || r.salary
        );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('--- GRUPA U: 5000-20000 ---');

    FOR r IN c_pracownicy(5000, 20000, 'u') LOOP
        DBMS_OUTPUT.PUT_LINE(
            r.first_name || ' ' || r.last_name ||
            ' - ' || r.salary
        );
    END LOOP;
END;
/

CREATE TABLE STATYSTYKI_MENEDZEROW (
    manager_id NUMBER,
    liczba_podwladnych NUMBER,
    roznica_pensji NUMBER
);

DECLARE
    CURSOR c_menedzerowie IS
        SELECT manager_id,
               COUNT(*) AS liczba_podwladnych,
               MAX(salary) - MIN(salary) AS roznica_pensji
        FROM employees
        WHERE manager_id IS NOT NULL
        GROUP BY manager_id;
BEGIN
    DELETE FROM STATYSTYKI_MENEDZEROW;

    FOR r IN c_menedzerowie LOOP
        INSERT INTO STATYSTYKI_MENEDZEROW (
            manager_id,
            liczba_podwladnych,
            roznica_pensji
        )
        VALUES (
            r.manager_id,
            r.liczba_podwladnych,
            r.roznica_pensji
        );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE(
        'Zapisano statystyki menedzerow.'
    );
END;
/

SELECT *
FROM STATYSTYKI_MENEDZEROW
ORDER BY manager_id;