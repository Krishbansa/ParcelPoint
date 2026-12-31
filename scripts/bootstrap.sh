#!/usr/bin/env bash
# Idempotent VM setup. Run as root from the unpacked ops bundle.
set -Eeuo pipefail
export DEBIAN_FRONTEND=noninteractive
cloud-init status --wait >/dev/null || true
apt-get update -q
apt-get install -yq nginx unzip curl gpg prometheus prometheus-node-exporter prometheus-blackbox-exporter
command -v az >/dev/null || curl -fsSL https://aka.ms/InstallAzureCLIDeb | bash
if ! command -v grafana-server >/dev/null && [ ! -x /usr/share/grafana/bin/grafana ]; then
  install -d /etc/apt/keyrings
  curl -fsSL https://apt.grafana.com/gpg.key | gpg --dearmor --yes -o /etc/apt/keyrings/grafana.gpg
  echo "deb [signed-by=/etc/apt/keyrings/grafana.gpg] https://apt.grafana.com stable main" >/etc/apt/sources.list.d/grafana.list
  apt-get update -q && apt-get install -yq grafana
fi
install -d -m 755 /srv/parcelpoint/releases
cp monitoring/nginx.conf /etc/nginx/sites-available/default
cp monitoring/prometheus.yml monitoring/alerts.yml /etc/prometheus/
echo 'ARGS="--web.listen-address=127.0.0.1:9090"' >/etc/default/prometheus
echo 'ARGS="--web.listen-address=127.0.0.1:9100"' >/etc/default/prometheus-node-exporter
echo 'ARGS="--config.file=/etc/prometheus/blackbox.yml --web.listen-address=127.0.0.1:9115"' >/etc/default/prometheus-blackbox-exporter
install -d /etc/systemd/system/grafana-server.service.d /var/lib/grafana/dashboards
printf '[Service]\nEnvironment=GF_SERVER_HTTP_ADDR=127.0.0.1\nEnvironment=GF_USERS_ALLOW_SIGN_UP=false\n' >/etc/systemd/system/grafana-server.service.d/local.conf
cp monitoring/datasource.yml /etc/grafana/provisioning/datasources/parcelpoint.yml
cp monitoring/dashboards.yml /etc/grafana/provisioning/dashboards/parcelpoint.yml
cp monitoring/dashboard.json /var/lib/grafana/dashboards/
systemctl daemon-reload
systemctl enable nginx prometheus prometheus-node-exporter prometheus-blackbox-exporter grafana-server
systemctl restart nginx prometheus prometheus-node-exporter prometheus-blackbox-exporter
systemctl restart grafana-server
curl -fsS --retry 30 --retry-delay 2 --retry-all-errors -o /dev/null http://127.0.0.1:3000/api/health
if [ ! -f /root/grafana-admin ]; then
  (umask 077; head -c 24 /dev/urandom | base64 | tr -d '/+=' >/root/grafana-admin)
  grafana-cli --homepath /usr/share/grafana admin reset-admin-password "$(cat /root/grafana-admin)" >/dev/null
  chown -R grafana:grafana /var/lib/grafana
fi
systemctl restart grafana-server
