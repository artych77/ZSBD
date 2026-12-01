SELECT employee_id,
       first_name,
       last_name,
       salary,
       RANK() OVER (ORDER BY salary DESC) AS ranking
FROM employees;

SELECT 
       SUM(salary)
FROM employees;

SELECT e.last_name,
       p.product_name,
       s.sale_date,
       s.quantity * s.price AS wartosc_zamowienia,

       SUM(s.quantity * s.price) OVER (
           PARTITION BY e.employee_id
           ORDER BY s.sale_date, s.sale_id
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS skumulowana_sprzedaz,

       RANK() OVER (
           ORDER BY s.quantity * s.price DESC
       ) AS ranking_zamowien

FROM employees e
JOIN sales s ON e.employee_id = s.employee_id
JOIN products p ON s.product_id = p.product_id
ORDER BY e.last_name, s.sale_date, s.sale_id;

SELECT e.last_name,
       p.product_name,
       s.sale_date,
       s.price,

       COUNT(*) OVER (
           PARTITION BY s.product_id, TRUNC(s.sale_date)
       ) AS liczba_transakcji,

       SUM(s.quantity * s.price) OVER (
           PARTITION BY s.product_id, TRUNC(s.sale_date)
       ) AS suma_dzienna,

       LAG(s.price) OVER (
           PARTITION BY s.product_id
           ORDER BY s.sale_date, s.sale_id
       ) AS poprzednia_cena,

       LEAD(s.price) OVER (
           PARTITION BY s.product_id
           ORDER BY s.sale_date, s.sale_id
       ) AS nastepna_cena

FROM sales s
JOIN employees e ON s.employee_id = e.employee_id
JOIN products p ON s.product_id = p.product_id
ORDER BY p.product_name, s.sale_date, s.sale_id;

SELECT p.product_name,
       s.sale_date,
       s.price,

       SUM(s.quantity * s.price) OVER (
           PARTITION BY s.product_id,
                        TRUNC(s.sale_date, 'MM')
       ) AS suma_miesieczna,

       SUM(s.quantity * s.price) OVER (
           PARTITION BY s.product_id,
                        TRUNC(s.sale_date, 'MM')
           ORDER BY s.sale_date, s.sale_id
           ROWS BETWEEN UNBOUNDED PRECEDING
                        AND CURRENT ROW
       ) AS suma_narastajaca

FROM sales s
JOIN products p
    ON s.product_id = p.product_id
ORDER BY p.product_name, s.sale_date, s.sale_id;

WITH ceny_dzienne AS (
    SELECT s.product_id,
           p.product_name,
           p.product_category,
           EXTRACT(YEAR FROM s.sale_date) AS rok,
           TO_CHAR(s.sale_date, 'MM-DD') AS dzien,
           AVG(s.price) AS srednia_cena
    FROM sales s
    JOIN products p
        ON s.product_id = p.product_id
    WHERE EXTRACT(YEAR FROM s.sale_date)
          IN (2022, 2023)
    GROUP BY s.product_id,
             p.product_name,
             p.product_category,
             EXTRACT(YEAR FROM s.sale_date),
             TO_CHAR(s.sale_date, 'MM-DD')
)
SELECT c22.product_name,
       c22.product_category,
       c22.dzien,
       c22.srednia_cena AS cena_2022,
       c23.srednia_cena AS cena_2023,
       ROUND(
           c23.srednia_cena - c22.srednia_cena, 2
       ) AS roznica_cen
FROM ceny_dzienne c22
JOIN ceny_dzienne c23
    ON c22.product_id = c23.product_id
   AND c22.dzien = c23.dzien
WHERE c22.rok = 2022
  AND c23.rok = 2023
ORDER BY c22.product_name, c22.dzien;

SELECT p.product_category,
       p.product_name,
       s.price,

       MIN(s.price) OVER (
           PARTITION BY p.product_category
       ) AS cena_minimalna,

       MAX(s.price) OVER (
           PARTITION BY p.product_category
       ) AS cena_maksymalna,

       MAX(s.price) OVER (
           PARTITION BY p.product_category
       )
       -
       MIN(s.price) OVER (
           PARTITION BY p.product_category
       ) AS roznica_cen

FROM sales s
JOIN products p
    ON s.product_id = p.product_id
ORDER BY p.product_category, p.product_name;

SELECT p.product_name,
       s.sale_date,
       s.price,

       ROUND(
           AVG(s.price) OVER (
               PARTITION BY s.product_id
               ORDER BY s.sale_date, s.sale_id
               ROWS BETWEEN 1 PRECEDING
                        AND 1 FOLLOWING
           ), 2
       ) AS srednia_kroczaca

FROM sales s
JOIN products p
    ON s.product_id = p.product_id
ORDER BY p.product_name, s.sale_date, s.sale_id;

SELECT p.product_name,
       p.product_category,
       s.price,

       RANK() OVER (
           PARTITION BY p.product_category
           ORDER BY s.price DESC
       ) AS ranking_cen,

       ROW_NUMBER() OVER (
           PARTITION BY p.product_category
           ORDER BY s.price DESC, s.sale_id
       ) AS numer_wiersza,

       DENSE_RANK() OVER (
           PARTITION BY p.product_category
           ORDER BY s.price DESC
       ) AS ranking_gesty

FROM sales s
JOIN products p
    ON s.product_id = p.product_id
ORDER BY p.product_category, s.price DESC, s.sale_id;

SELECT e.last_name,
       p.product_name,
       s.sale_date,
       s.quantity,
       s.price,

       s.quantity * s.price AS wartosc_zamowienia,

       SUM(s.quantity * s.price) OVER (
           PARTITION BY s.employee_id
           ORDER BY s.sale_date, s.sale_id
           ROWS BETWEEN UNBOUNDED PRECEDING
                        AND CURRENT ROW
       ) AS sprzedaz_narastajaca,

       RANK() OVER (
           ORDER BY s.quantity * s.price DESC
       ) AS ranking_globalny

FROM sales s
JOIN employees e
    ON s.employee_id = e.employee_id
JOIN products p
    ON s.product_id = p.product_id
ORDER BY e.last_name, s.sale_date, s.sale_id;

SELECT e.last_name,
       p.product_name,
       s.sale_date,
       s.quantity,
       s.price,

       s.quantity * s.price AS wartosc_zamowienia,

       SUM(s.quantity * s.price) OVER (
           PARTITION BY s.employee_id
           ORDER BY s.sale_date, s.sale_id
           ROWS BETWEEN UNBOUNDED PRECEDING
                        AND CURRENT ROW
       ) AS sprzedaz_narastajaca,

       RANK() OVER (
           ORDER BY s.quantity * s.price DESC
       ) AS ranking_globalny

FROM sales s
JOIN employees e
    ON s.employee_id = e.employee_id
JOIN products p
    ON s.product_id = p.product_id
ORDER BY e.last_name, s.sale_date, s.sale_id;

SELECT DISTINCT
       e.first_name,
       e.last_name,
       j.job_title

FROM employees e
JOIN jobs j
    ON e.job_id = j.job_id
JOIN sales s
    ON e.employee_id = s.employee_id

ORDER BY e.last_name, e.first_name;

