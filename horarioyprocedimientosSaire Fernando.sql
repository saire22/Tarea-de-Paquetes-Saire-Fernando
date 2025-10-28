
-- FERNANDO JOSE SAIRE TELLO


CREATE TABLE horario (
  dia_semana     VARCHAR2(10)  NOT NULL,         
  turno          VARCHAR2(10)  NOT NULL,          
  hora_inicio    DATE          NOT NULL,          
  hora_termino   DATE          NOT NULL,
  CONSTRAINT horario_pk PRIMARY KEY (dia_semana, turno),
  CONSTRAINT horario_chk_horas CHECK (hora_termino > hora_inicio)
);


CREATE TABLE empleado_horario (
  employee_id    NUMBER(6)     NOT NULL
    REFERENCES employees(employee_id),
  dia_semana     VARCHAR2(10)  NOT NULL,
  turno          VARCHAR2(10)  NOT NULL,
  CONSTRAINT emp_horario_pk PRIMARY KEY (employee_id, dia_semana, turno),
  CONSTRAINT emp_horario_fk FOREIGN KEY (dia_semana, turno)
    REFERENCES horario(dia_semana, turno)
);


CREATE TABLE asistencia_empleado (
  employee_id       NUMBER(6)    NOT NULL
    REFERENCES employees(employee_id),
  dia_semana        VARCHAR2(10) NOT NULL,
  fecha_real        DATE         NOT NULL,      
  hora_inicio_real  DATE         NOT NULL,      
  hora_termino_real DATE         NOT NULL,
  CONSTRAINT asist_emp_pk PRIMARY KEY (employee_id, fecha_real, hora_inicio_real),
  CONSTRAINT asist_horas_chk CHECK (hora_termino_real > hora_inicio_real)
);


INSERT INTO horario VALUES ('LUNES'    ,'MANANA', TO_DATE('1900-01-01 08:00','YYYY-MM-DD HH24:MI'), TO_DATE('1900-01-01 12:00','YYYY-MM-DD HH24:MI'));
INSERT INTO horario VALUES ('LUNES'    ,'TARDE' , TO_DATE('1900-01-01 14:00','YYYY-MM-DD HH24:MI'), TO_DATE('1900-01-01 18:00','YYYY-MM-DD HH24:MI'));
INSERT INTO horario VALUES ('MARTES'   ,'MANANA', TO_DATE('1900-01-01 08:00','YYYY-MM-DD HH24:MI'), TO_DATE('1900-01-01 12:00','YYYY-MM-DD HH24:MI'));
INSERT INTO horario VALUES ('MARTES'   ,'TARDE' , TO_DATE('1900-01-01 14:00','YYYY-MM-DD HH24:MI'), TO_DATE('1900-01-01 18:00','YYYY-MM-DD HH24:MI'));
INSERT INTO horario VALUES ('MIERCOLES','MANANA', TO_DATE('1900-01-01 08:00','YYYY-MM-DD HH24:MI'), TO_DATE('1900-01-01 12:00','YYYY-MM-DD HH24:MI'));
INSERT INTO horario VALUES ('MIERCOLES','TARDE' , TO_DATE('1900-01-01 14:00','YYYY-MM-DD HH24:MI'), TO_DATE('1900-01-01 18:00','YYYY-MM-DD HH24:MI'));
INSERT INTO horario VALUES ('JUEVES'   ,'MANANA', TO_DATE('1900-01-01 08:00','YYYY-MM-DD HH24:MI'), TO_DATE('1900-01-01 12:00','YYYY-MM-DD HH24:MI'));
INSERT INTO horario VALUES ('JUEVES'   ,'TARDE' , TO_DATE('1900-01-01 14:00','YYYY-MM-DD HH24:MI'), TO_DATE('1900-01-01 18:00','YYYY-MM-DD HH24:MI'));
INSERT INTO horario VALUES ('VIERNES'  ,'MANANA', TO_DATE('1900-01-01 08:00','YYYY-MM-DD HH24:MI'), TO_DATE('1900-01-01 12:00','YYYY-MM-DD HH24:MI'));
INSERT INTO horario VALUES ('VIERNES'  ,'TARDE' , TO_DATE('1900-01-01 14:00','YYYY-MM-DD HH24:MI'), TO_DATE('1900-01-01 18:00','YYYY-MM-DD HH24:MI'));

INSERT INTO empleado_horario VALUES (50,'LUNES'    ,'MANANA');
INSERT INTO empleado_horario VALUES (50,'MARTES'   ,'MANANA');
INSERT INTO empleado_horario VALUES (50,'MIERCOLES','MANANA');
INSERT INTO empleado_horario VALUES (50,'JUEVES'   ,'MANANA');
INSERT INTO empleado_horario VALUES (50,'VIERNES'  ,'MANANA');

INSERT INTO empleado_horario VALUES (61,'LUNES'    ,'TARDE');
INSERT INTO empleado_horario VALUES (61,'MARTES'   ,'TARDE');
INSERT INTO empleado_horario VALUES (61,'MIERCOLES','TARDE');
INSERT INTO empleado_horario VALUES (61,'JUEVES'   ,'TARDE');
INSERT INTO empleado_horario VALUES (61,'VIERNES'  ,'TARDE');


INSERT INTO asistencia_empleado VALUES (50,'LUNES'    , DATE '2025-10-06', TO_DATE('2025-10-06 08:00','YYYY-MM-DD HH24:MI'), TO_DATE('2025-10-06 12:00','YYYY-MM-DD HH24:MI'));
INSERT INTO asistencia_empleado VALUES (50,'MARTES'   , DATE '2025-10-07', TO_DATE('2025-10-07 08:05','YYYY-MM-DD HH24:MI'), TO_DATE('2025-10-07 12:00','YYYY-MM-DD HH24:MI'));
INSERT INTO asistencia_empleado VALUES (50,'MIERCOLES', DATE '2025-10-08', TO_DATE('2025-10-08 08:00','YYYY-MM-DD HH24:MI'), TO_DATE('2025-10-08 12:00','YYYY-MM-DD HH24:MI'));
INSERT INTO asistencia_empleado VALUES (50,'JUEVES'   , DATE '2025-10-09', TO_DATE('2025-10-09 08:00','YYYY-MM-DD HH24:MI'), TO_DATE('2025-10-09 11:30','YYYY-MM-DD HH24:MI')); -- salió antes
INSERT INTO asistencia_empleado VALUES (50,'VIERNES'  , DATE '2025-10-10', TO_DATE('2025-10-10 08:10','YYYY-MM-DD HH24:MI'), TO_DATE('2025-10-10 12:00','YYYY-MM-DD HH24:MI'));


INSERT INTO asistencia_empleado VALUES (61,'LUNES'    , DATE '2025-10-06', TO_DATE('2025-10-06 14:00','YYYY-MM-DD HH24:MI'), TO_DATE('2025-10-06 18:00','YYYY-MM-DD HH24:MI'));
INSERT INTO asistencia_empleado VALUES (61,'MARTES'   , DATE '2025-10-07', TO_DATE('2025-10-07 14:10','YYYY-MM-DD HH24:MI'), TO_DATE('2025-10-07 18:00','YYYY-MM-DD HH24:MI'));
INSERT INTO asistencia_empleado VALUES (61,'MIERCOLES', DATE '2025-10-08', TO_DATE('2025-10-08 14:00','YYYY-MM-DD HH24:MI'), TO_DATE('2025-10-08 17:00','YYYY-MM-DD HH24:MI')); -- salió antes
INSERT INTO asistencia_empleado VALUES (61,'JUEVES'   , DATE '2025-10-09', TO_DATE('2025-10-09 14:00','YYYY-MM-DD HH24:MI'), TO_DATE('2025-10-09 18:00','YYYY-MM-DD HH24:MI'));
INSERT INTO asistencia_empleado VALUES (61,'VIERNES'  , DATE '2025-10-10', TO_DATE('2025-10-10 14:00','YYYY-MM-DD HH24:MI'), TO_DATE('2025-10-10 18:00','YYYY-MM-DD HH24:MI'));

COMMIT;

CREATE PACKAGE horarios_pkg AS

  FUNCTION horas_laboradas(p_employee_id NUMBER, p_mes NUMBER, p_anio NUMBER) RETURN NUMBER;


  FUNCTION horas_falta(p_employee_id NUMBER, p_mes NUMBER, p_anio NUMBER) RETURN NUMBER;


  PROCEDURE liquidacion_mensual(p_mes NUMBER, p_anio NUMBER, p_rc OUT SYS_REFCURSOR);
END horarios_pkg;
/

CREATE PACKAGE BODY horarios_pkg AS



  FUNCTION horas_turno(p_hora_ini DATE, p_hora_fin DATE) RETURN NUMBER IS
  BEGIN
    RETURN (p_hora_fin - p_hora_ini) * 24; 
  END;

 
  FUNCTION horas_programadas(p_employee_id NUMBER, p_mes NUMBER, p_anio NUMBER) RETURN NUMBER IS
    v_primero DATE := TRUNC(TO_DATE(p_anio||LPAD(p_mes,2,'0')||'01','YYYYMMDD'),'MM');
    v_ultimo  DATE := LAST_DAY(v_primero);
    v_total   NUMBER := 0;
  BEGIN
 
    SELECT NVL(SUM(horas_turno(h.hora_inicio, h.hora_termino)),0)
      INTO v_total
      FROM (
        SELECT v_primero + LEVEL - 1 AS d
        FROM dual
        CONNECT BY LEVEL <= (v_ultimo - v_primero + 1)
      ) calendario
      JOIN empleado_horario eh
        ON eh.employee_id = p_employee_id
       AND TRIM(TO_CHAR(calendario.d,'DAY','NLS_DATE_LANGUAGE=Spanish')) = eh.dia_semana
      JOIN horario h
        ON h.dia_semana = eh.dia_semana
       AND h.turno      = eh.turno;

    RETURN v_total;
  END;

/*3.1.5. Escriba una función que reciba como parámetro el código de un empleado, el número
de mes y el número de año. Calcule la cantidad de horas que laboro en dicho mes.
Finalmente, retorne la cantidad de horas por el empleado en el nombre de la función.*/

  FUNCTION horas_laboradas(p_employee_id NUMBER, p_mes NUMBER, p_anio NUMBER) RETURN NUMBER IS
    v_total NUMBER := 0;
  BEGIN
    SELECT NVL(SUM( (hora_termino_real - hora_inicio_real) * 24 ), 0)
      INTO v_total
      FROM asistencia_empleado
     WHERE employee_id = p_employee_id
       AND EXTRACT(MONTH FROM fecha_real) = p_mes
       AND EXTRACT(YEAR  FROM fecha_real) = p_anio;
    RETURN v_total;
  END;

/*3.1.6. Escriba una función que reciba como parámetro el código de un empleado, el número
de mes y el número de año. Calcule la cantidad de horas que falto el empleado en
base a la función anterior. Finalmente, retorne en el nombre de la función la cantidad
de horas que falto el empleado.*/

  FUNCTION horas_falta(p_employee_id NUMBER, p_mes NUMBER, p_anio NUMBER) RETURN NUMBER IS
    v_prog NUMBER;
    v_work NUMBER;
  BEGIN
    v_prog := horas_programadas(p_employee_id, p_mes, p_anio);
    v_work := horas_laboradas(p_employee_id, p_mes, p_anio);
    RETURN GREATEST(v_prog - v_work, 0);
  END;

/*3.1.7Escriba un procedimiento que reciba como parámetro el número del mes y el número
de año. Calcule para cada empleado en dicho mes y año el monto de sueldo que le
corresponde de acuerdo con las horas laboradas y las horas de falta utilizando las
funciones anteriores. Finalmente, realice un reporte en el que se muestre el nombre
del empleado, el apellido del empleado, el salario que le corresponde en el mes y
año.*/

  PROCEDURE liquidacion_mensual(p_mes NUMBER, p_anio NUMBER, p_rc OUT SYS_REFCURSOR) IS
  BEGIN
    /*
      Monto = salario_mensual * (horas_laboradas / horas_programadas)
      Si no tiene horario (programadas=0): monto = 0.
    */
    OPEN p_rc FOR
      WITH datos AS (
        SELECT
          e.employee_id,
          e.first_name,
          e.last_name,
          e.salary AS salario_mensual,
          horarios_pkg.horas_laboradas(e.employee_id, p_mes, p_anio) AS hrs_work,
          horarios_pkg.horas_falta     (e.employee_id, p_mes, p_anio) AS hrs_falta
        FROM employees e
        WHERE EXISTS (
          SELECT 1 FROM empleado_horario eh WHERE eh.employee_id = e.employee_id
        )
      )
      SELECT
        d.first_name  AS nombre,
        d.last_name   AS apellido,
        CASE
          WHEN (d.hrs_work + d.hrs_falta) = 0 THEN 0
          ELSE ROUND(d.salario_mensual * (d.hrs_work / (d.hrs_work + d.hrs_falta)), 2)
        END AS sueldo_mes
      FROM datos d
      ORDER BY d.last_name, d.first_name;
  END;

END horarios_pkg;
/
