
-- FERNANDO JOSE SAIRE TELLO

CREATE OR REPLACE PACKAGE employee_pkg AS


  PROCEDURE create_employee (
    p_employee_id   IN employees.employee_id%TYPE,
    p_first_name    IN employees.first_name%TYPE,
    p_last_name     IN employees.last_name%TYPE,
    p_email         IN employees.email%TYPE,
    p_phone_number  IN employees.phone_number%TYPE DEFAULT NULL,
    p_hire_date     IN employees.hire_date%TYPE,
    p_job_id        IN employees.job_id%TYPE,
    p_salary        IN employees.salary%TYPE,
    p_commission_pct IN employees.commission_pct%TYPE DEFAULT NULL,
    p_manager_id    IN employees.manager_id%TYPE DEFAULT NULL,
    p_department_id IN employees.department_id%TYPE
  );

  PROCEDURE read_employee (
    p_employee_id IN employees.employee_id%TYPE,
    p_rc          OUT SYS_REFCURSOR
  );

  PROCEDURE update_employee (
    p_employee_id   IN employees.employee_id%TYPE,
    p_first_name    IN employees.first_name%TYPE    DEFAULT NULL,
    p_last_name     IN employees.last_name%TYPE     DEFAULT NULL,
    p_email         IN employees.email%TYPE         DEFAULT NULL,
    p_phone_number  IN employees.phone_number%TYPE  DEFAULT NULL,
    p_job_id        IN employees.job_id%TYPE        DEFAULT NULL,
    p_salary        IN employees.salary%TYPE        DEFAULT NULL,
    p_commission_pct IN employees.commission_pct%TYPE DEFAULT NULL,
    p_manager_id    IN employees.manager_id%TYPE    DEFAULT NULL,
    p_department_id IN employees.department_id%TYPE DEFAULT NULL
  );

  PROCEDURE delete_employee (
    p_employee_id IN employees.employee_id%TYPE
  );


  PROCEDURE top_rotadores (p_rc OUT SYS_REFCURSOR);


  FUNCTION resumen_contrataciones (p_rc OUT SYS_REFCURSOR) RETURN PLS_INTEGER;


  PROCEDURE estadistica_regional (p_rc OUT SYS_REFCURSOR);


  FUNCTION tiempo_servicios (p_rc OUT SYS_REFCURSOR) RETURN NUMBER;
END employee_pkg;
/


-- PACKAGE BODY

CREATE OR REPLACE PACKAGE BODY employee_pkg AS


  PROCEDURE create_employee (
    p_employee_id   IN employees.employee_id%TYPE,
    p_first_name    IN employees.first_name%TYPE,
    p_last_name     IN employees.last_name%TYPE,
    p_email         IN employees.email%TYPE,
    p_phone_number  IN employees.phone_number%TYPE,
    p_hire_date     IN employees.hire_date%TYPE,
    p_job_id        IN employees.job_id%TYPE,
    p_salary        IN employees.salary%TYPE,
    p_commission_pct IN employees.commission_pct%TYPE,
    p_manager_id    IN employees.manager_id%TYPE,
    p_department_id IN employees.department_id%TYPE
  ) IS
  BEGIN
    INSERT INTO employees (
      employee_id, first_name, last_name, email, phone_number,
      hire_date, job_id, salary, commission_pct, manager_id, department_id
    ) VALUES (
      p_employee_id, p_first_name, p_last_name, p_email, p_phone_number,
      p_hire_date, p_job_id, p_salary, p_commission_pct, p_manager_id, p_department_id
    );
  END create_employee;

  PROCEDURE read_employee (
    p_employee_id IN employees.employee_id%TYPE,
    p_rc          OUT SYS_REFCURSOR
  ) IS
  BEGIN
    OPEN p_rc FOR
      SELECT e.*, j.job_title
      FROM employees e
      LEFT JOIN jobs j ON j.job_id = e.job_id
      WHERE e.employee_id = p_employee_id;
  END read_employee;

  PROCEDURE update_employee (
    p_employee_id   IN employees.employee_id%TYPE,
    p_first_name    IN employees.first_name%TYPE,
    p_last_name     IN employees.last_name%TYPE,
    p_email         IN employees.email%TYPE,
    p_phone_number  IN employees.phone_number%TYPE,
    p_job_id        IN employees.job_id%TYPE,
    p_salary        IN employees.salary%TYPE,
    p_commission_pct IN employees.commission_pct%TYPE,
    p_manager_id    IN employees.manager_id%TYPE,
    p_department_id IN employees.department_id%TYPE
  ) IS
  BEGIN
    UPDATE employees
       SET first_name     = COALESCE(p_first_name, first_name),
           last_name      = COALESCE(p_last_name , last_name),
           email          = COALESCE(p_email     , email),
           phone_number   = COALESCE(p_phone_number, phone_number),
           job_id         = COALESCE(p_job_id    , job_id),
           salary         = COALESCE(p_salary    , salary),
           commission_pct = COALESCE(p_commission_pct, commission_pct),
           manager_id     = COALESCE(p_manager_id, manager_id),
           department_id  = COALESCE(p_department_id, department_id)
     WHERE employee_id = p_employee_id;
  END update_employee;

  PROCEDURE delete_employee (
    p_employee_id IN employees.employee_id%TYPE
  ) IS
  BEGIN
    DELETE FROM job_history WHERE employee_id = p_employee_id;
    DELETE FROM employees   WHERE employee_id = p_employee_id;
  END delete_employee;

  -- 3.1.1: TOP 4 EMPLEADOS QUE MÁS CAMBIARON DE PUESTO

  PROCEDURE top_rotadores (p_rc OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN p_rc FOR
      WITH cambios AS (
        SELECT jh.employee_id, COUNT(*) cambios
        FROM job_history jh
        GROUP BY jh.employee_id
      )
      SELECT
        e.employee_id,
        e.last_name,
        e.first_name,
        e.job_id              AS job_id_actual,
        j.job_title           AS job_title_actual,
        c.cambios             AS veces_cambio
      FROM cambios c
      JOIN employees e ON e.employee_id = c.employee_id
      LEFT JOIN jobs j ON j.job_id = e.job_id
      ORDER BY c.cambios DESC, e.employee_id
      FETCH FIRST 4 ROWS ONLY;
  END top_rotadores;

  -- 3.1.2: PROMEDIO DE CONTRATACIONES POR MES 

  FUNCTION resumen_contrataciones (p_rc OUT SYS_REFCURSOR) RETURN PLS_INTEGER IS
    v_count PLS_INTEGER;
  BEGIN
    OPEN p_rc FOR
      WITH hires AS (
        SELECT EXTRACT(YEAR  FROM hire_date) AS y,
               EXTRACT(MONTH FROM hire_date) AS m
        FROM employees
      ),
      hires_mes_anio AS (
        SELECT y, m, COUNT(*) cnt
        FROM hires
        GROUP BY y, m
      ),
      promedio_mes AS (
        SELECT m,
               AVG(cnt) AS avg_cnt
        FROM hires_mes_anio
        GROUP BY m
      )
      SELECT
        TO_CHAR(TO_DATE(m, 'MM'), 'Month', 'NLS_DATE_LANGUAGE=Spanish') AS mes,
        ROUND(avg_cnt, 2) AS promedio_contrataciones
      FROM promedio_mes
      ORDER BY m;

    SELECT COUNT(*) INTO v_count FROM (
      SELECT DISTINCT EXTRACT(MONTH FROM hire_date) m FROM employees
    );

    RETURN v_count;
  END resumen_contrataciones;


  -- 3.1.3: GASTO Y ESTADÍSTICA POR REGIÓN

  PROCEDURE estadistica_regional (p_rc OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN p_rc FOR
      SELECT
        r.region_name,
        SUM(e.salary)                 AS suma_salarios,
        COUNT(e.employee_id)          AS cantidad_empleados,
        MIN(e.hire_date)              AS fecha_ingreso_mas_antiguo
      FROM employees  e
      JOIN departments d ON d.department_id = e.department_id
      JOIN locations  l ON l.location_id   = d.location_id
      JOIN countries  c ON c.country_id    = l.country_id
      JOIN regions    r ON r.region_id     = c.region_id
      GROUP BY r.region_name
      ORDER BY r.region_name;
  END estadistica_regional;

  -- 3.1.4: TIEMPO DE SERVICIO Y VACACIONES

  FUNCTION tiempo_servicios (p_rc OUT SYS_REFCURSOR) RETURN NUMBER IS
    v_total_meses NUMBER;
  BEGIN
    OPEN p_rc FOR
      SELECT
        e.employee_id,
        (e.last_name || ', ' || e.first_name) AS nombre,
        FLOOR(MONTHS_BETWEEN(SYSDATE, e.hire_date)) AS meses_servicio,
        FLOOR(FLOOR(MONTHS_BETWEEN(SYSDATE, e.hire_date)) / 12) AS vacaciones_meses
      FROM employees e
      ORDER BY e.employee_id;

    SELECT SUM(FLOOR(MONTHS_BETWEEN(SYSDATE, hire_date)))
      INTO v_total_meses
      FROM employees;

    RETURN v_total_meses;
  END tiempo_servicios;

END employee_pkg;
/

