FROM python:3.9-slim

WORKDIR /app

COPY services/cloudrun-service/requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

COPY services/cloudrun-service/ .

EXPOSE 8080

CMD ["python", "app.py"]