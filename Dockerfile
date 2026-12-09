FROM node:20-alpine AS web
WORKDIR /src
COPY project.b64 .
RUN base64 -d project.b64 > project.tar.gz && tar xzf project.tar.gz
WORKDIR /src/frontend
RUN npm install && npm run build

FROM python:3.11-slim
RUN apt-get update && apt-get install -y --no-install-recommends ffmpeg rubberband-cli libsndfile1 \
    && rm -rf /var/lib/apt/lists/*
RUN useradd -m -u 1000 user
WORKDIR /app
COPY project.b64 .
RUN base64 -d project.b64 > project.tar.gz && tar xzf project.tar.gz --strip-components=1 backend && rm project.tar.gz project.b64
RUN pip install --no-cache-dir -r requirements.txt
COPY --from=web /src/frontend/dist /app/static
RUN mkdir -p /app/tmp && chown -R user /app
USER user
ENV DJ_TMP_DIR=/app/tmp STATIC_DIR=/app/static
EXPOSE 7860
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "7860"]
