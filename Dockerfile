FROM frappe/erpnext:v16.63.0

ENV CI=true \
    COREPACK_ENABLE_DOWNLOAD_PROMPT=0 \
    NODE_OPTIONS="--max-old-space-size=4096" \
    PIP_DISABLE_PIP_VERSION_CHECK=1

USER root
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install --no-install-recommends -y \
        build-essential \
        gcc \
        libffi-dev \
        libmariadb-dev \
        pkg-config \
    && rm -rf /var/lib/apt/lists/*

USER frappe
WORKDIR /home/frappe/frappe-bench

RUN mkdir -p sites \
    && rm -rf sites/assets \
    && cp -a assets sites/assets \
    && ls -1 apps > sites/apps.txt

RUN bench get-app --branch version-16 --skip-assets https://github.com/frappe/hrms \
    && bench get-app --branch develop --skip-assets https://github.com/frappe/telephony \
    && bench get-app --branch version-16 --skip-assets https://github.com/frappe/crm \
    && bench get-app --branch version-16 --skip-assets https://github.com/frappe/helpdesk \
    && bench get-app --branch version-3 --skip-assets https://github.com/frappe/insights

RUN echo '{"socketio_port": 9000}' > sites/common_site_config.json \
    && bench build --app hrms \
    && bench build --app telephony \
    && bench build --app crm \
    && bench build --app helpdesk \
    && bench build --app insights

RUN echo '{}' > sites/common_site_config.json \
    && rm -rf assets \
    && cp -a sites/assets assets \
    && rm -rf sites/assets \
    && find apps -mindepth 1 -maxdepth 2 -name ".git" -exec rm -rf {} + \
    && rm -rf /home/frappe/.cache /home/frappe/.npm /home/frappe/.yarn /home/frappe/.local/share/pnpm \
    && chmod -R g=u /home/frappe/frappe-bench
