
-- FERNANDO JOSE SAIRE TELLO

CREATE TABLE capacitacion (
  cod_capacitacion   NUMBER(6)      NOT NULL,
  nombre             VARCHAR2(100)  NOT NULL,
  horas              NUMBER(5,2)    NOT NULL,   
  descripcion        VARCHAR2(4000),
  CONSTRAINT cap_pk PRIMARY KEY (cod_capacitacion),
  CONSTRAINT cap_horas_chk CHECK (horas > 0)
);

CREATE TABLE empleado_capacitacion (
  employee_id        NUMBER(6)      NOT NULL
    REFERENCES employees(employee_id),
  cod_capacitacion   NUMBER(6)      NOT NULL
    REFERENCES capacitacion(cod_capacitacion),
  CONSTRAINT emp_cap_pk PRIMARY KEY (employee_id, cod_capacitacion)
);



INSERT INTO capacitacion VALUES (101, 'Seguridad Industrial',           8,  'Uso de EPP y protocolos de seguridad');
INSERT INTO capacitacion VALUES (102, 'Atención al Cliente',            6,  'Técnicas de servicio y manejo de objeciones');
INSERT INTO capacitacion VALUES (103, 'Liderazgo 1',                    4,  'Habilidades de liderazgo para mandos medios');
INSERT INTO capacitacion VALUES (104, 'Excel Avanzado',                 12, 'Modelado con tablas dinámicas y macros básicas');
INSERT INTO capacitacion VALUES (105, 'Gestión del Tiempo',             3,  'Priorización y método Pomodoro');
INSERT INTO capacitacion VALUES (106, 'Comunicación Efectiva',          5,  'Presentaciones y storytelling');
INSERT INTO capacitacion VALUES (107, 'SQL Fundamentos',                 8,  'SELECT, JOINs y modelado relacional');
INSERT INTO capacitacion VALUES (108, 'Introducción a Python',         10,  'Sintaxis básica y automatización');
INSERT INTO capacitacion VALUES (109, 'Scrum y Agile',                   6,  'Framework Scrum y roles');
INSERT INTO capacitacion VALUES (110, 'Ciberseguridad para usuarios',    4,  'Phishing, contraseñas y 2FA');

INSERT INTO empleado_capacitacion VALUES (1, 101);
INSERT INTO empleado_capacitacion VALUES (1, 104);
INSERT INTO empleado_capacitacion VALUES (1, 107);

INSERT INTO empleado_capacitacion VALUES (2, 102);
INSERT INTO empleado_capacitacion VALUES (2, 106);
INSERT INTO empleado_capacitacion VALUES (2, 109);

INSERT INTO empleado_capacitacion VALUES (3, 101);
INSERT INTO empleado_capacitacion VALUES (3, 103);
INSERT INTO empleado_capacitacion VALUES (3, 110);

INSERT INTO empleado_capacitacion VALUES (4, 104);
INSERT INTO empleado_capacitacion VALUES (4, 108);

INSERT INTO empleado_capacitacion VALUES (5, 107);

COMMIT;

CREATE OR REPLACE PACKAGE cap_pkg AS

  FUNCTION total_horas_capacitacion(p_employee_id NUMBER) RETURN NUMBER;


  PROCEDURE listar_capacitaciones_y_totales(
    p_caps OUT SYS_REFCURSOR,
    p_emps OUT SYS_REFCURSOR
  );
END cap_pkg;
/

CREATE OR REPLACE PACKAGE BODY cap_pkg AS
--3.1.1. Escriba una función que calcule la cantidad de horas totales que tiene cada empleado
--en las capacitaciones desarrolladas por la empresa.
  FUNCTION total_horas_capacitacion(p_employee_id NUMBER) RETURN NUMBER IS
    v_total NUMBER;
  BEGIN
    SELECT NVL(SUM(c.horas), 0)
      INTO v_total
      FROM empleado_capacitacion ec
      JOIN capacitacion c
        ON c.cod_capacitacion = ec.cod_capacitacion
     WHERE ec.employee_id = p_employee_id;
    RETURN v_total;
  END total_horas_capacitacion;


/*3.1.2. Elabore un procedimiento que liste todas las capacitaciones desarrolladas por la
empresa y muestre los nombres de los empleados junto con la cantidad total de horas
que participo cada empleado en las capacitaciones. El orden del listado debe ser por
el total de horas de capacitación.*/

  PROCEDURE listar_capacitaciones_y_totales(
    p_caps OUT SYS_REFCURSOR,
    p_emps OUT SYS_REFCURSOR
  ) IS
  BEGIN
 
    OPEN p_caps FOR
      SELECT cod_capacitacion, nombre, horas, descripcion
        FROM capacitacion
       ORDER BY cod_capacitacion;

 
    OPEN p_emps FOR
      SELECT
        e.employee_id,
        e.first_name AS nombre,
        e.last_name  AS apellido,
        NVL(SUM(c.horas), 0) AS total_horas
      FROM employees e
      LEFT JOIN empleado_capacitacion ec
        ON ec.employee_id = e.employee_id
      LEFT JOIN capacitacion c
        ON c.cod_capacitacion = ec.cod_capacitacion
      WHERE EXISTS (SELECT 1 FROM empleado_capacitacion x WHERE x.employee_id = e.employee_id)
      GROUP BY e.employee_id, e.first_name, e.last_name
      ORDER BY total_horas DESC, e.last_name, e.first_name;
  END listar_capacitaciones_y_totales;

END cap_pkg;
/


