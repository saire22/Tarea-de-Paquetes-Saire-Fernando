
-- FERNANDO JOSE SAIRE TELLO

--3.2 – Trigger de validación de correspondencia

CREATE TRIGGER asist_valida_correspondencia_trg
BEFORE INSERT OR UPDATE
OF dia_semana, fecha_real, hora_inicio_real, hora_termino_real, estado
ON asistencia_empleado
FOR EACH ROW
FOLLOWS asist_restric_ingreso_trg
DECLARE
  v_nombre_dia   VARCHAR2(10);
  v_hora_ini_plan DATE;
  v_hora_fin_plan DATE;
  v_cnt NUMBER;
BEGIN

  v_nombre_dia := TRIM(TO_CHAR(:NEW.fecha_real, 'DAY', 'NLS_DATE_LANGUAGE=Spanish'));
  IF v_nombre_dia != :NEW.dia_semana THEN
    RAISE_APPLICATION_ERROR(-20001,
      'Día de semana ('||:NEW.dia_semana||') no coincide con fecha ('||TO_CHAR(:NEW.fecha_real,'YYYY-MM-DD')||' → '||v_nombre_dia||')');
  END IF;


  SELECT COUNT(*) INTO v_cnt
    FROM empleado_horario
   WHERE employee_id = :NEW.employee_id
     AND dia_semana  = :NEW.dia_semana;

  IF v_cnt = 0 THEN
    RAISE_APPLICATION_ERROR(-20002, 'No existe horario asignado para ese empleado y día.');
  END IF;


  IF :NEW.estado = 'PRESENTE' THEN
    SELECT h.hora_inicio, h.hora_termino
      INTO v_hora_ini_plan, v_hora_fin_plan
      FROM horario h
      JOIN empleado_horario eh
        ON eh.dia_semana = h.dia_semana
       AND eh.turno      = h.turno
     WHERE eh.employee_id = :NEW.employee_id
       AND eh.dia_semana  = :NEW.dia_semana;


    v_hora_ini_plan := TRUNC(:NEW.fecha_real) + (v_hora_ini_plan - TRUNC(v_hora_ini_plan));
    v_hora_fin_plan := TRUNC(:NEW.fecha_real) + (v_hora_fin_plan - TRUNC(v_hora_fin_plan));

    IF :NEW.hora_inicio_real < v_hora_ini_plan OR :NEW.hora_termino_real > v_hora_fin_plan THEN
      RAISE_APPLICATION_ERROR(-20003, 'Horas fuera del rango planificado para PRESENTE.');
    END IF;
  END IF;
END;
/

--3.3 – Trigger de sueldo dentro del rango del puesto


CREATE OR REPLACE TRIGGER emp_valida_sueldo_job_trg
BEFORE INSERT OR UPDATE OF salary, job_id ON employees
FOR EACH ROW
DECLARE
  v_min jobs.min_salary%TYPE;
  v_max jobs.max_salary%TYPE;
BEGIN

  SELECT min_salary, max_salary
    INTO v_min, v_max
    FROM jobs
   WHERE job_id = :NEW.job_id;

  IF :NEW.salary IS NOT NULL AND v_min IS NOT NULL AND v_max IS NOT NULL THEN
    IF :NEW.salary < v_min OR :NEW.salary > v_max THEN
      RAISE_APPLICATION_ERROR(-20010,
        'Salario '||:NEW.salary||' fuera de rango para el puesto '||:NEW.job_id||
        ' (min='||v_min||', max='||v_max||').');
    END IF;
  END IF;
END;
/





--3.4


CREATE TRIGGER asist_restric_ingreso_trg
BEFORE INSERT OR UPDATE OF fecha_real, hora_inicio_real, hora_termino_real
ON asistencia_empleado
FOR EACH ROW
DECLARE
  v_hora_ini_plan DATE;
  v_hora_fin_plan DATE;
  v_dia           VARCHAR2(10);
  v_match         NUMBER;
  v_fecha_ini_win DATE;
  v_fecha_fin_win DATE;
BEGIN

  SELECT COUNT(*)
    INTO v_match
    FROM empleado_horario eh
   WHERE eh.employee_id = :NEW.employee_id
     AND eh.dia_semana  = :NEW.dia_semana;

  IF v_match = 0 THEN

    :NEW.estado := 'FALTA';
    :NEW.hora_termino_real := :NEW.hora_inicio_real;
    RETURN;
  END IF;


  SELECT h.hora_inicio, h.hora_termino
    INTO v_hora_ini_plan, v_hora_fin_plan
    FROM horario h
    JOIN empleado_horario eh
      ON eh.dia_semana = h.dia_semana
     AND eh.turno      = h.turno
   WHERE eh.employee_id = :NEW.employee_id
     AND eh.dia_semana  = :NEW.dia_semana;

 
  v_fecha_ini_win := TRUNC(:NEW.fecha_real) + (v_hora_ini_plan - TRUNC(v_hora_ini_plan)) - (30/1440);
  v_fecha_fin_win := TRUNC(:NEW.fecha_real) + (v_hora_ini_plan - TRUNC(v_hora_ini_plan)) + (30/1440);

  IF :NEW.hora_inicio_real < v_fecha_ini_win OR :NEW.hora_inicio_real > v_fecha_fin_win THEN

    :NEW.estado := 'FALTA';
    :NEW.hora_termino_real := :NEW.hora_inicio_real;
  ELSE
    :NEW.estado := 'PRESENTE';
  END IF;
END;
/





