import boto3
import os
import gzip
from collections import Counter
import re

s3 = boto3.client('s3')

# Expresión regular para encontrar direcciones IP en una línea de log
IP_REGEX = r"(\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3})"

def handler(event, context):
    """
    Función Lambda que se activa por un evento de S3.
    Descarga, descomprime y analiza un archivo de log para encontrar las IPs más comunes.
    """
    print("Iniciando análisis de logs...")

    try:
        # 1. Obtener el bucket y el nombre del archivo del evento
        bucket_name = event['Records'][0]['s3']['bucket']['name']
        file_key = event['Records'][0]['s3']['object']['key']
        print(f"Nuevo archivo detectado en bucket '{bucket_name}': {file_key}")

        # 2. Descargar el archivo de log desde S3 a una ubicación temporal en Lambda
        download_path = f'/tmp/{os.path.basename(file_key)}'
        s3.download_file(bucket_name, file_key, download_path)
        print(f"Archivo descargado a {download_path}")

        # 3. Analizar el archivo y contar IPs
        ip_counts = Counter()
        # Asumimos que el log puede estar comprimido (formato .gz) o no
        open_func = gzip.open if download_path.endswith('.gz') else open

        with open_func(download_path, 'rt', encoding='utf-8') as f:
            for line in f:
                match = re.search(IP_REGEX, line)
                if match:
                    ip_counts[match.group(1)] += 1

        print(f"Análisis completado. Se encontraron {len(ip_counts)} IPs únicas.")

        # 4. Preparar y mostrar el resultado
        top_10_ips = ip_counts.most_common(10)

        print("--- RESULTADO FINAL: TOP 10 IPs ---")
        for ip, count in top_10_ips:
            print(f"IP: {ip}, Solicitudes: {count}")
        print("---------------------------------")

        return {
            'statusCode': 200,
            'body': 'Análisis completado con éxito.'
        }

    except Exception as e:
        print(f"ERROR: Ha ocurrido un error inesperado: {str(e)}")
        raise e
