


SELECT * FROM pestsamples;

SELECT * FROM chemicals;

ALTER TABLE pestsamples
RENAME COLUMN "SAMPLE ID (PK)" TO sample_id

ALTER TABLE chemicals
RENAME COLUMN "Result ID (PK)" TO result_id;

ALTER TABLE chemicals
RENAME COLUMN "Sample ID (FK)" TO sample_id;

SELECT p.Treatment, 
AVG(c."% Neonictoid") AS "Mean_Neonictoid_%", 
AVG(c."% Pyrethrin") AS "Mean_Pyrethrin_%",
AVG(c."% Organophosphate") AS "Mean_Organophosphate_%"
FROM pestsamples p
JOIN chemicals c ON p.sample_id=c.sample_id
WHERE p.Treatment = "Pre";

SELECT p.Treatment, 
AVG(c."% Neonictoid") AS "Mean_Neonictoid_%", 
AVG(c."% Pyrethrin") AS "Mean_Pyrethrin_%",
AVG(c."% Organophosphate") AS "Mean_Organophosphate_%"
FROM pestsamples p
JOIN chemicals c ON p.sample_id=c.sample_id
WHERE p.Treatment = "Post";


