CREATE DATABASE IF NOT EXISTS lab_textos;
USE lab_textos;

CREATE EXTERNAL TABLE IF NOT EXISTS documentos (
    linea STRING
)
STORED AS TEXTFILE
LOCATION '/user/hadoop/textos/';

SELECT 
    palabra, 
    COUNT(1) AS frecuencia
FROM documentos
LATERAL VIEW explode(split(lower(regexp_replace(linea, '[^a-zA-Z0-9 ]', '')), ' ')) vista_palabras AS palabra
WHERE palabra != ''
GROUP BY palabra
ORDER BY frecuencia DESC
LIMIT 20;