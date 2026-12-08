
PRAGMA foreign_keys = ON;


-- SECTION 1: CREATE TABLES

-- 1. Samples
CREATE TABLE IF NOT EXISTS Samples (
    sample_id TEXT PRIMARY KEY,
    Bioreactor TEXT,
    Matix TEXT,
    Year INTEGER,
    Dose TEXT,
    Reads INTEGER,
    Combined TEXT
);

-- 2. Taxonomy
CREATE TABLE IF NOT EXISTS Taxonomy (
    feature_id TEXT PRIMARY KEY,
    taxon TEXT,
    confidence REAL
);

-- 3. Feature Counts
CREATE TABLE IF NOT EXISTS Feature_Counts (
    sample_id TEXT NOT NULL,
    feature_id TEXT NOT NULL,
    count INTEGER,
    PRIMARY KEY (sample_id, feature_id),
    FOREIGN KEY (sample_id) REFERENCES Samples(sample_id)
);

-- 4. Pesticides
CREATE TABLE IF NOT EXISTS Pesticides (
    pesticide_id INTEGER PRIMARY KEY AUTOINCREMENT,
    pesticide_name TEXT NOT NULL UNIQUE
);

-- 5. Chemical Measurements
CREATE TABLE IF NOT EXISTS Chemical_Measurements (
    measurement_id INTEGER PRIMARY KEY AUTOINCREMENT,
    chemical_sample_id TEXT NOT NULL,
    chemical_name TEXT NOT NULL,
    method TEXT,
    chemical_group TEXT,
    fraction TEXT,
    measured_value REAL,
    pesticide_id INTEGER,
    FOREIGN KEY (pesticide_id) REFERENCES Pesticides(pesticide_id)
);


-- SECTION 2: CREATE INDEXES

CREATE INDEX IF NOT EXISTS idx_feature_counts_sample
ON Feature_Counts(sample_id);

CREATE INDEX IF NOT EXISTS idx_feature_counts_feature
ON Feature_Counts(feature_id);

CREATE INDEX IF NOT EXISTS idx_chemical_pesticide
ON Chemical_Measurements(pesticide_id);

CREATE INDEX IF NOT EXISTS idx_chemical_sample
ON Chemical_Measurements(chemical_sample_id);


-- SECTION 3: POPULATE PESTICIDES TABLE

INSERT INTO Pesticides (pesticide_name)
SELECT DISTINCT chemical_name
FROM Chemical_Measurements
WHERE chemical_name IS NOT NULL
  AND TRIM(chemical_name) <> ''
  AND chemical_name NOT LIKE '(%)'
  AND NOT EXISTS (
      SELECT 1
      FROM Pesticides
      WHERE Pesticides.pesticide_name =
            Chemical_Measurements.chemical_name
  );


-- SECTION 4: CONNECT CHEMICAL MEASUREMENTS TO PESTICIDES

UPDATE Chemical_Measurements
SET pesticide_id = (
    SELECT Pesticides.pesticide_id
    FROM Pesticides
    WHERE Pesticides.pesticide_name =
          Chemical_Measurements.chemical_name
)
WHERE pesticide_id IS NULL;


-- SECTION 5: DATABASE STRUCTURE

SELECT name
FROM sqlite_master
WHERE type = 'table'
ORDER BY name;

PRAGMA table_info(Samples);
PRAGMA table_info(Taxonomy);
PRAGMA table_info(Feature_Counts);
PRAGMA table_info(Pesticides);
PRAGMA table_info(Chemical_Measurements);


-- SECTION 6: RECORD COUNTS

SELECT 'Samples' AS table_name, COUNT(*) AS total_records
FROM Samples

UNION ALL

SELECT 'Taxonomy', COUNT(*)
FROM Taxonomy

UNION ALL

SELECT 'Feature_Counts', COUNT(*)
FROM Feature_Counts

UNION ALL

SELECT 'Pesticides', COUNT(*)
FROM Pesticides

UNION ALL

SELECT 'Chemical_Measurements', COUNT(*)
FROM Chemical_Measurements;


-- SECTION 7: MICROBIAL DATA ANALYSIS

SELECT
    sample_id,
    COUNT(*) AS total_features
FROM Feature_Counts
GROUP BY sample_id
ORDER BY total_features DESC;

SELECT
    sample_id,
    SUM(count) AS total_microbe_counts
FROM Feature_Counts
GROUP BY sample_id
ORDER BY total_microbe_counts DESC;

SELECT
    Bioreactor,
    COUNT(*) AS total_samples
FROM Samples
GROUP BY Bioreactor;

SELECT
    Year,
    COUNT(*) AS total_samples
FROM Samples
GROUP BY Year
ORDER BY Year;

SELECT
    Dose,
    COUNT(*) AS total_samples
FROM Samples
GROUP BY Dose;


-- SECTION 8: TAXONOMY ANALYSIS

SELECT
    taxon,
    COUNT(*) AS feature_total
FROM Taxonomy
GROUP BY taxon
ORDER BY feature_total DESC
LIMIT 20;

SELECT
    COUNT(*) AS total_taxonomy_records,
    COUNT(confidence) AS records_with_confidence,
    COUNT(*) - COUNT(confidence) AS missing_confidence
FROM Taxonomy;

SELECT
    COUNT(DISTINCT Feature_Counts.feature_id) AS unmatched_feature_ids
FROM Feature_Counts
LEFT JOIN Taxonomy
    ON Feature_Counts.feature_id = Taxonomy.feature_id
WHERE Taxonomy.feature_id IS NULL;


-- SECTION 9: CHEMICAL DATA ANALYSIS

SELECT COUNT(*) AS total_measurements
FROM Chemical_Measurements;

SELECT
    chemical_name,
    COUNT(*) AS measurement_count,
    COUNT(measured_value) AS values_available
FROM Chemical_Measurements
GROUP BY chemical_name
ORDER BY measurement_count DESC;

SELECT
    chemical_name,
    AVG(measured_value) AS average_value,
    MIN(measured_value) AS minimum_value,
    MAX(measured_value) AS maximum_value,
    COUNT(measured_value) AS number_of_values
FROM Chemical_Measurements
GROUP BY chemical_name
ORDER BY chemical_name;

SELECT
    COUNT(DISTINCT chemical_sample_id) AS total_chemical_samples
FROM Chemical_Measurements;

SELECT
    chemical_sample_id,
    COUNT(*) AS total_measurements
FROM Chemical_Measurements
GROUP BY chemical_sample_id
ORDER BY chemical_sample_id;

SELECT
    chemical_group,
    COUNT(*) AS total_measurements
FROM Chemical_Measurements
GROUP BY chemical_group;


-- SECTION 10: PESTICIDE TABLE ANALYSIS

SELECT *
FROM Pesticides
ORDER BY pesticide_name;

SELECT COUNT(*) AS total_pesticides
FROM Pesticides;

SELECT
    Pesticides.pesticide_name,
    Chemical_Measurements.chemical_sample_id,
    Chemical_Measurements.measured_value,
    Chemical_Measurements.method,
    Chemical_Measurements.chemical_group
FROM Pesticides
JOIN Chemical_Measurements
    ON Pesticides.pesticide_id =
       Chemical_Measurements.pesticide_id
ORDER BY Pesticides.pesticide_name;


-- SECTION 11: DATA QUALITY CHECKS

SELECT
    sample_id,
    feature_id,
    COUNT(*) AS duplicate_count
FROM Feature_Counts
GROUP BY sample_id, feature_id
HAVING COUNT(*) > 1;

SELECT
    Feature_Counts.sample_id
FROM Feature_Counts
LEFT JOIN Samples
    ON Feature_Counts.sample_id = Samples.sample_id
WHERE Samples.sample_id IS NULL;

SELECT *
FROM Chemical_Measurements
WHERE measured_value IS NULL;

SELECT *
FROM Chemical_Measurements
WHERE chemical_name IS NULL
   OR TRIM(chemical_name) = '';

SELECT *
FROM Chemical_Measurements
WHERE pesticide_id IS NULL;

PRAGMA foreign_key_check;


-- SECTION 12: SPECIFIC PESTICIDE QUERY

SELECT
    chemical_sample_id,
    chemical_name,
    measured_value,
    method,
    chemical_group
FROM Chemical_Measurements
WHERE chemical_name = 'Thiamethoxam'
ORDER BY chemical_sample_id;

