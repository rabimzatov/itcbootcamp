# shop-deploy

Всё, что нужно, чтобы развернуть shop:

- `k8s/` — манифесты (namespace `lab4`)
- `monitoring/` — Prometheus и node-exporter (Docker Compose)
- `ci/.gitlab-ci.yml` — pipeline

Применить: `sudo kubectl apply -f k8s/`
