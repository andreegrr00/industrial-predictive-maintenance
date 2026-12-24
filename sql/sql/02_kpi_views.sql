SELECT
  COUNT(*) AS total_filas,
  COUNT(DISTINCT udi) AS udi_unicos,
  COUNT(DISTINCT product_id) AS product_id_unicos
FROM sensor_telemetry;

SELECT
  SUM(CASE WHEN air_temp_k IS NULL THEN 1 ELSE 0 END) AS nulos_air_temp_k,
  SUM(CASE WHEN process_temp_k IS NULL THEN 1 ELSE 0 END) AS nulos_process_temp_k,
  SUM(CASE WHEN rotational_speed_rpm IS NULL THEN 1 ELSE 0 END) AS nulos_rpm,
  SUM(CASE WHEN torque_nm IS NULL THEN 1 ELSE 0 END) AS nulos_torque_nm,
  SUM(CASE WHEN tool_wear_min IS NULL THEN 1 ELSE 0 END) AS nulos_tool_wear_min,
  SUM(CASE WHEN machine_failure IS NULL THEN 1 ELSE 0 END) AS nulos_machine_failure
FROM sensor_telemetry;

SELECT
  MIN(air_temp_k) AS min_air_temp_k,
  MAX(air_temp_k) AS max_air_temp_k,
  ROUND(AVG(air_temp_k), 2) AS avg_air_temp_k,
  MIN(process_temp_k) AS min_process_temp_k,
  MAX(process_temp_k) AS max_process_temp_k,
  ROUND(AVG(process_temp_k), 2) AS avg_process_temp_k,
  MIN(rotational_speed_rpm) AS min_rpm,
  MAX(rotational_speed_rpm) AS max_rpm,
  ROUND(AVG(rotational_speed_rpm), 2) AS avg_rpm,
  MIN(torque_nm) AS min_torque_nm,
  MAX(torque_nm) AS max_torque_nm,
  ROUND(AVG(torque_nm), 2) AS avg_torque_nm,
  MIN(tool_wear_min) AS min_tool_wear_min,
  MAX(tool_wear_min) AS max_tool_wear_min,
  ROUND(AVG(tool_wear_min), 2) AS avg_tool_wear_min
FROM sensor_telemetry;

SELECT udi, air_temp_k, process_temp_k, rotational_speed_rpm, torque_nm
FROM sensor_telemetry
WHERE process_temp_k <= air_temp_k
   OR torque_nm <= 0
   OR rotational_speed_rpm <= 0;

SELECT
  machine_failure,
  COUNT(*) AS n_registros,
  COUNT(*) * 100.0 / (SELECT COUNT(*) FROM sensor_telemetry) AS porcentaje
FROM sensor_telemetry
GROUP BY machine_failure;

SELECT COUNT(*) AS fallas_sin_modo
FROM sensor_telemetry
WHERE machine_failure = 1
  AND (twf + hdf + pwf + osf + rnf) = 0;

SELECT COUNT(*) AS modos_sin_falla_general
FROM sensor_telemetry
WHERE machine_failure = 0
  AND (twf + hdf + pwf + osf + rnf) >= 1;

SELECT
  SUM(twf) AS n_twf,
  SUM(hdf) AS n_hdf,
  SUM(pwf) AS n_pwf,
  SUM(osf) AS n_osf,
  SUM(rnf) AS n_rnf
FROM sensor_telemetry;

SELECT
  s.machine_type,
  e.quality_tier,
  COUNT(*) AS n_operaciones,
  SUM(s.machine_failure) AS n_fallas,
  ROUND(SUM(s.machine_failure) * 100.0 / COUNT(*), 2) AS tasa_falla_pct,
  SUM(CASE WHEN s.tool_wear_min > e.max_tool_wear_threshold THEN 1 ELSE 0 END) AS n_sobre_umbral
FROM sensor_telemetry AS s
INNER JOIN equipment_master AS e
  ON s.machine_type = e.machine_type
GROUP BY s.machine_type, e.quality_tier;

SELECT COUNT(*) AS n_prefijo_distinto
FROM sensor_telemetry
WHERE LEFT(product_id, 1) <> machine_type;

SELECT product_id, COUNT(*) AS n
FROM sensor_telemetry
GROUP BY product_id
HAVING COUNT(*) > 1;

SELECT
  machine_failure,
  ROUND(AVG(process_temp_k - air_temp_k), 2) AS avg_delta_termico_k,
  ROUND(AVG(torque_nm * rotational_speed_rpm * 2 * 3.1416 / 60), 2) AS avg_potencia_w
FROM sensor_telemetry
GROUP BY machine_failure;

CREATE OR REPLACE VIEW vw_ml_training_dataset AS
SELECT
  s.udi,
  s.product_id,
  s.machine_type,
  e.quality_tier,
  s.air_temp_k,
  s.process_temp_k,
  s.rotational_speed_rpm,
  s.torque_nm,
  s.tool_wear_min,
  (s.process_temp_k - s.air_temp_k) AS delta_termico_k,
  (s.torque_nm * s.rotational_speed_rpm * 2 * 3.1416 / 60) AS potencia_w,
  CASE
    WHEN s.tool_wear_min > e.max_tool_wear_threshold THEN 1
    ELSE 0
  END AS wear_over_threshold,
  s.machine_failure
FROM sensor_telemetry AS s
INNER JOIN equipment_master AS e
  ON s.machine_type = e.machine_type;

SELECT COUNT(*) FROM vw_ml_training_dataset;
SELECT * FROM vw_ml_training_dataset LIMIT 5;
