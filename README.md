# Laboratorio de Big Data: Apache Hive y MapReduce en Amazon EMR

Este repositorio contiene los scripts y resultados del procesamiento masivo de datos utilizando el ecosistema Hadoop (HDFS, YARN) y Apache Hive, desplegado sobre un clúster de Amazon EMR.

## Arquitectura del Proyecto
* **Infraestructura:** Amazon EMR (1 Master node, 2 Core nodes - `m5.xlarge`).
* **Almacenamiento:** Amazon S3 (Data Lake) y HDFS.
* **Motores de Procesamiento:** MapReduce nativo y Apache Hive.
* **Datasets Utilizados:** * Textos planos para algoritmos de NLP (WordCount e Índice Invertido).
  * [NYC Taxi and Limousine Commission (TLC) Trip Record Data](https://www.nyc.gov/site/tlc/about/tlc-trip-record-data.page) (Formato Parquet).

## Objetivos Realizados
1. **Procesamiento de Lenguaje Natural:** Implementación de Data Cleansing, WordCount e Índice Invertido utilizando consultas declarativas en Hive (`LATERAL VIEW explode`, Expresiones Regulares).
2. **Particionamiento Dinámico:** Carga y transformación de millones de registros de taxis de Nueva York (Enero-Febrero 2026) desde formato crudo hacia tablas particionadas por `vendor_id`.
3. **Resolución de Conflictos de Tipos:** Manejo avanzado de esquemas (Casteo físico de `LongWritable` a `BIGINT` para la correcta lectura de metadatos Parquet).
4. **Análisis Comparativo:** Evaluación de rendimiento, escalabilidad y tiempos de ejecución entre MapReduce nativo y Hive.

## Ejecución de Scripts
Los scripts de Hive (`.hql`) pueden ser ejecutados directamente en el nodo maestro del clúster utilizando el cliente de línea de comandos:

```bash
# Ejecución del análisis de Taxis de NYC
hive -f scripts/taxis_emr.hql
```

# Comandos y Flujo de Ejecución del Laboratorio

## 1. Conexión al Clúster EMR
```bash
ssh -i hive.pem hadoop@
```

## 2. Preparación de Datos (Textos) en HDFS
```bash
# Crear directorio en HDFS
hdfs dfs -mkdir -p /user/hadoop/textos/

# Copiar archivos de texto desde S3 a HDFS
hdfs dfs -cp s3://prueba-emr-josue-unsa/datos_parte3.txt /user/hadoop/textos/
hdfs dfs -cp s3://prueba-emr-josue-unsa/datos_parte4.txt /user/hadoop/textos/
hdfs dfs -cp s3://prueba-emr-josue-unsa/datos_parte5.txt /user/hadoop/textos/
```

## 3. Procesamiento en Hive (WordCount e Índice Invertido)
```bash
# Iniciar la consola interactiva de Hive
hive
```

```sql
-- Dentro de la consola de Hive
CREATE DATABASE IF NOT EXISTS lab_textos;
USE lab_textos;

-- Crear tabla externa apuntando a la carpeta de textos
CREATE EXTERNAL TABLE IF NOT EXISTS documentos (
    linea STRING
)
STORED AS TEXTFILE
LOCATION '/user/hadoop/textos/';

-- Ejecutar WordCount e Índice Invertido unificados y exportar a local
INSERT OVERWRITE LOCAL DIRECTORY '/home/hadoop/resultado_indice_final'
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\t'
SELECT 
    palabra, 
    concat_ws(', ', collect_set(regexp_extract(INPUT__FILE__NAME, '([^/]+)$', 1))) AS archivos,
    COUNT(1) AS frecuencia
FROM documentos
LATERAL VIEW explode(split(lower(regexp_replace(linea, '[^a-zA-Z ]', '')), ' ')) vista_palabras AS palabra
WHERE palabra != '' 
      AND length(palabra) > 6 
GROUP BY palabra
ORDER BY frecuencia DESC 
LIMIT 30;

quit;
```

```bash
# Ver los resultados exportados en el almacenamiento local del nodo maestro
cat /home/hadoop/resultado_indice_final/*
```

## 4. Preparación de Datos (Taxis NYC - Parquet) en HDFS
```bash
# Crear directorio para los datos de taxis
hdfs dfs -mkdir -p /user/hadoop/nyc_data_raw/

# Copiar archivos Parquet (Enero y Febrero) desde S3 a HDFS en un solo comando
hdfs dfs -cp s3://prueba-emr-josue-unsa/nyc_data_raw/*.parquet /user/hadoop/nyc_data_raw/

# Verificar que los archivos estén en HDFS
hdfs dfs -ls /user/hadoop/nyc_data_raw/
```

## 5. Análisis de Datos Masivos (Taxis NYC)
```bash
# Ejecutar el script que crea la bd data_yellow_v2, castea fechas a BIGINT, particiona y lanza las 6 consultas
hive -f analisis_taxis_emr.hql
```

## 6. Limpieza de Entorno Local (Docker)
```bash
# Detener contenedores en ejecución en la máquina local
docker stop $(docker ps -aq)

# Eliminar contenedores, imágenes pesadas, redes y volúmenes sin uso
docker system prune -a --volumes
```