USE lab_textos;

INSERT OVERWRITE LOCAL DIRECTORY '/home/hadoop/resultado_indice_letras'
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\t'
SELECT 
    palabra, 
    concat_ws(', ', collect_set(regexp_extract(INPUT__FILE__NAME, '([^/]+)$', 1))) AS archivos
FROM documentos
LATERAL VIEW explode(split(lower(regexp_replace(linea, '[^a-zA-Z ]', '')), ' ')) vista_palabras AS palabra
WHERE palabra != '' 
      AND length(palabra) > 6 
GROUP BY palabra
ORDER BY palabra ASC
LIMIT 30;