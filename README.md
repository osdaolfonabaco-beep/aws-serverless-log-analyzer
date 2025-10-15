# Proyecto 4: Sistema de Alerta de Seguridad Serverless en AWS

![AWS](https://img.shields.io/badge/AWS-%23232F3E.svg?style=for-the-badge&logo=amazon-aws&logoColor=white)
![Terraform](https://img.shields.io/badge/Terraform-%235835CC.svg?style=for-the-badge&logo=terraform&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-%232496ED.svg?style=for-the-badge&logo=docker&logoColor=white)
![Python](https://img.shields.io/badge/Python-%233776AB.svg?style=for-the-badge&logo=python&logoColor=white)

## 🎯 Objetivo del Proyecto

Este proyecto implementa un sistema de análisis de logs de seguridad totalmente automatizado y sin servidor (serverless) en la nube de AWS. El sistema está diseñado para detectar actividad sospechosa en tiempo real, analizando archivos de log que se suben a un bucket de S3.

---

## ⚙️ Arquitectura y Flujo de Trabajo

El sistema sigue una arquitectura manejada por eventos, asegurando eficiencia y bajo costo.

1.  **Ingesta (S3):** Un archivo de log (ej. `access.log`) es subido a un bucket de AWS S3.
2.  **Disparador (S3 Event):** La subida del archivo dispara automáticamente una notificación de evento.
3.  **Procesamiento (Lambda):** Una función AWS Lambda, desplegada como una imagen de contenedor Docker, se activa por el evento.
4.  **Análisis:** La función descarga el archivo de log, lo analiza usando Python para identificar las 10 direcciones IP más frecuentes.
5.  **Observabilidad (CloudWatch):** El resultado del análisis se imprime en los logs de Amazon CloudWatch para su monitoreo y revisión.

[Archivo .log] -> [AWS S3 Bucket] -> [Evento] -> [AWS Lambda] -> [Análisis Python] -> [Amazon CloudWatch]


---

## 🛠️ Tecnologías y Habilidades Demostradas

Este proyecto demuestra competencia en un stack de tecnologías moderno y demandado en el sector de Cloud y DevOps.

* **Infraestructura como Código (IaC):**
    * **Terraform:** Toda la infraestructura en AWS (S3, IAM Roles, Lambda, ECR) es definida y gestionada como código, permitiendo despliegues repetibles y consistentes.
* **Computación Serverless:**
    * **AWS Lambda:** Uso de funciones como servicio para procesamiento de datos sin necesidad de gestionar servidores.
* **Contenedores:**
    * **Docker:** Creación de un `Dockerfile` para empaquetar la aplicación y sus dependencias.
    * **Amazon ECR:** Almacenamiento y gestión de la imagen de contenedor en un registro privado.
* **Desarrollo y Scripting:**
    * **Python:** Script para el análisis de datos (conteo de IPs).
* **Cloud (AWS):**
    * **S3:** Almacenamiento de objetos y configuración de disparadores de eventos.
    * **IAM:** Gestión de roles y permisos siguiendo el principio de mínimo privilegio.
    * **CloudWatch:** Monitoreo y centralización de logs.

---

## 🚀 Despliegue y Ejecución

1.  Configurar las credenciales de AWS.
2.  Navegar a la carpeta `terraform/` y ejecutar `terraform init`.
3.  Ejecutar el proceso de despliegue en dos fases para crear el repositorio ECR y luego subir la imagen de Docker.
4.  Ejecutar `terraform apply` una última vez para desplegar la función Lambda.
5.  Subir un archivo `.log` al bucket de S3 para probar el sistema.
