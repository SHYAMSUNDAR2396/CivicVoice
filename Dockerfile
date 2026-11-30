# 1) Build the Flutter app for the web
FROM ghcr.io/cirruslabs/flutter:3.38.9 AS web
WORKDIR /app
COPY mobile/pubspec.yaml mobile/pubspec.lock ./
RUN flutter pub get
COPY mobile/ ./
RUN flutter build web --release --no-web-resources-cdn --dart-define=API_BASE_URL=/api

# 2) FastAPI serves the API and the built web app on one port
FROM python:3.12-slim
WORKDIR /srv
COPY backend/requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt
COPY backend/app ./app
COPY --from=web /app/build/web ./web
ENV STATIC_DIR=/srv/web
EXPOSE 3000
CMD ["sh", "-c", "exec uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-3000}"]
