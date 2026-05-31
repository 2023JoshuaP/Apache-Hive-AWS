import pandas as pd

archivo = 'mis_datos/yellow_tripdata_2026-01.parquet'

print(f"{'='*60}")
print(f"  ANÁLISIS DE TIPOS DE DATOS")
print(f"  Archivo: {archivo}")
print(f"{'='*60}\n")

df = pd.read_parquet(archivo)

print(f"Filas: {len(df):,}")
print(f"Columnas: {len(df.columns)}\n")
print(f"{'COLUMNA':<30} {'TIPO DE DATO':<20} {'NO NULOS':<12} {'NULOS':<10} {'EJEMPLO'}")
print(f"{'-'*100}")

for col in df.columns:
    tipo = str(df[col].dtype)
    no_nulos = df[col].notna().sum()
    nulos = df[col].isna().sum()
    ejemplo = df[col].dropna().iloc[0] if no_nulos > 0 else "N/A"
    print(f"{col:<30} {tipo:<20} {no_nulos:<12,} {nulos:<10,} {ejemplo}")

print(f"\n{'='*60}")
print("RESUMEN DE TIPOS:")
print(f"{'='*60}")
for tipo, count in df.dtypes.value_counts().items():
    print(f"  {str(tipo):<20} → {count} columnas")

print(f"Análisis completado.")
