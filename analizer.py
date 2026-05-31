import pandas as pd

print("Leyendo archivo original...")
df = pd.read_parquet('mis_datos/yellow_tripdata_2026-01.parquet')

print("Guardando con timestamps compatibles para Hive...")
df.to_parquet(
    'mis_datos/yellow_tripdata_2026-01_compatible.parquet',
    engine='pyarrow',
    compression='snappy',
    use_dictionary=False,
    version='1.0',
    use_deprecated_int96_timestamps=True
)
print("¡Archivo convertido con éxito!")