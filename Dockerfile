# Usa la imagen base oficial de AWS para Python 3.9
FROM public.ecr.aws/lambda/python:3.9

# Copia el código de tu función
COPY lambda_function/main.py ${LAMBDA_TASK_ROOT}/

# Define el comando que Lambda ejecutará para iniciar tu función
CMD [ "main.handler" ]
