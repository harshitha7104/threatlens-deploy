# Render deployment of the monitored demo portal.
# Locally, compose runs sentinel-portal, monitored-nginx and collector as three
# containers sharing a log volume. Render services cannot share volumes, so this
# image runs all three in one container. Build context: repository root.
FROM python:3.12-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends nginx gettext-base \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY demo_site/requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

COPY demo_site/app.py ./
COPY demo_site/templates ./templates
COPY demo_site/static ./static
COPY collector/collector.py /collector/collector.py
COPY deploy/portal/nginx.conf.template /etc/nginx/threatlens.conf.template
COPY deploy/portal/start.sh /start.sh
RUN sed -i 's/\r$//' /start.sh && chmod +x /start.sh

ENV DEMO_MODE=true \
    COLLECTOR_LOG_PATH=/var/log/threatlens/threatlens.json.log \
    COLLECTOR_STATE_PATH=/tmp/collector-state/checkpoint.json \
    COLLECTOR_START_AT=end \
    SOURCE_ID=demo-portal \
    SOURCE_NAME="Sentinel demo portal" \
    LOGIN_PATHS=/login,/demo/auth-attempt \
    PORT=10000

EXPOSE 10000
CMD ["/start.sh"]
