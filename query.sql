CREATE SCHEMA pandemic;

USE pandemic;

---------------------------

SELECT COUNT(*)
FROM infectious_cases;

---------------------------

CREATE TABLE entities (
    id INT AUTO_INCREMENT PRIMARY KEY,
    entity VARCHAR(255) NOT NULL,
    code VARCHAR(50)
);

CREATE TABLE infectious_cases_normalized (
    id INT AUTO_INCREMENT PRIMARY KEY,
    entity_id INT,
    year YEAR,
    number_yaws FLOAT,
    polio_cases FLOAT,
    cases_guinea_worm FLOAT,
    number_rabies FLOAT,
    number_malaria FLOAT,
    number_hiv FLOAT,
    number_tuberculosis FLOAT,
    number_smallpox FLOAT,
    number_cholera_cases FLOAT,
    
    FOREIGN KEY (entity_id) REFERENCES entities(id)
);

INSERT INTO infectious_cases_normalized (
    entity_id,
    year,
    number_yaws,
    polio_cases,
    cases_guinea_worm,
    number_rabies,
    number_malaria,
    number_hiv,
    number_tuberculosis,
    number_smallpox,
    number_cholera_cases
)

SELECT
    e.id,
    ic.Year,

    NULLIF(ic.Number_yaws, ''),
    NULLIF(ic.polio_cases, ''),
    NULLIF(ic.cases_guinea_worm, ''),
    NULLIF(ic.Number_rabies, ''),
    NULLIF(ic.Number_malaria, ''),
    NULLIF(ic.Number_hiv, ''),
    NULLIF(ic.Number_tuberculosis, ''),
    NULLIF(ic.Number_smallpox, ''),
    NULLIF(ic.Number_cholera_cases, '')

FROM infectious_cases ic

JOIN entities e
ON ic.Entity = e.entity
AND ic.Code = e.code;

---------------------------

SELECT
    e.entity,
    e.code,

    AVG(CAST(icn.number_rabies AS DECIMAL(10,2))) AS avg_rabies,
    MIN(CAST(icn.number_rabies AS DECIMAL(10,2))) AS min_rabies,
    MAX(CAST(icn.number_rabies AS DECIMAL(10,2))) AS max_rabies,
    SUM(CAST(icn.number_rabies AS DECIMAL(10,2))) AS sum_rabies

FROM infectious_cases_normalized icn

JOIN entities e
ON icn.entity_id = e.id

WHERE icn.number_rabies IS NOT NULL
AND icn.number_rabies != ''

GROUP BY e.entity, e.code

ORDER BY avg_rabies DESC

LIMIT 10;

---------------------------

SELECT
    year,

    STR_TO_DATE(CONCAT(year, '-01-01'), '%Y-%m-%d') AS first_day_of_year,

    CURDATE() AS today_date,

    TIMESTAMPDIFF(
        YEAR,
        STR_TO_DATE(CONCAT(year, '-01-01'), '%Y-%m-%d'),
        CURDATE()
    ) AS year_difference

FROM infectious_cases_normalized

LIMIT 10;

---------------------------

DELIMITER //

CREATE FUNCTION calculate_year_difference(input_year YEAR)
RETURNS INT
DETERMINISTIC

BEGIN

    DECLARE result INT;

    SET result = TIMESTAMPDIFF(
        YEAR,
        STR_TO_DATE(CONCAT(input_year, '-01-01'), '%Y-%m-%d'),
        CURDATE()
    );

    RETURN result;

END //

DELIMITER ;

SELECT
    year,
    calculate_year_difference(year) AS year_difference

FROM infectious_cases_normalized

LIMIT 10;