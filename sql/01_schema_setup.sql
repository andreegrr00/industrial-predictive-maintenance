-- 1. Tabla maestra de tipos de equipo
CREATE TABLE equipment_master (
  machine_type CHAR(1) PRIMARY KEY,
  quality_tier VARCHAR(20) NOT NULL,
  max_tool_wear_threshold INTEGER NOT NULL
);

INSERT INTO equipment_master (machine_type, quality_tier, max_tool_wear_threshold)
VALUES
  ('L', 'Low Quality', 180),
  ('M', 'Medium Quality', 200),
  ('H', 'High Quality', 240);

-- 2. Tabla principal de telemetría de sensores
CREATE TABLE sensor_telemetry (
  udi INTEGER PRIMARY KEY,
  product_id VARCHAR(20) NOT NULL,
  machine_type CHAR(1) NOT NULL REFERENCES equipment_master(machine_type),
  air_temp_k NUMERIC(6,2),
  process_temp_k NUMERIC(6,2),
  rotational_speed_rpm INTEGER,
  torque_nm NUMERIC(6,2),
  tool_wear_min INTEGER,
  machine_failure INTEGER NOT NULL,
  twf INTEGER NOT NULL,
  hdf INTEGER NOT NULL,
  pwf INTEGER NOT NULL,
  osf INTEGER NOT NULL,
  rnf INTEGER NOT NULL
);

-- 3. Tabla receptora de predicciones desde Databricks (Fase 2)
CREATE TABLE failure_predictions (
  prediction_id SERIAL PRIMARY KEY,
  udi INTEGER NOT NULL REFERENCES sensor_telemetry(udi),
  failure_probability NUMERIC(5,4) NOT NULL,
  predicted_label INTEGER NOT NULL,
  model_version VARCHAR(50) NOT NULL,
  predicted_at TIMESTAMP DEFAULT NOW()
);
