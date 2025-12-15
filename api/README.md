# API Server de Métricas

## Descripción

Servidor API centralizado que recibe métricas de los agentes distribuidos en los dispositivos de red y las expone para sistemas de monitoreo como Zabbix, Prometheus o Grafana.

## Estructura

```
server/
├── main.go              # Punto de entrada del servidor
├── handlers/            # Handlers HTTP
│   ├── metrics.go      # Endpoint de métricas
│   └── health.go       # Health checks
├── storage/             # Almacenamiento temporal
│   └── cache.go        # Cache de métricas en memoria
└── integrations/        # Integraciones con sistemas externos
    ├── zabbix.go       # Exportador para Zabbix
    └── prometheus.go   # Exportador para Prometheus
```

## Tecnología

- **Lenguaje**: Go 1.21+
- **Framework**: Gin / Echo
- **Cache**: Redis (opcional)
- **Base de Datos**: PostgreSQL (histórico)

## API Endpoints

### Recepción de Métricas

```http
POST /api/v1/metrics
Content-Type: application/json
Authorization: Bearer <api-key>

{
  "device_id": "router-01",
  "timestamp": 1702598400,
  "metrics": {
    "cpu": {
      "usage": 45.2,
      "cores": [30.1, 50.3, 40.5, 60.2]
    },
    "memory": {
      "total": 8589934592,
      "used": 5726623744,
      "available": 2863310848
    },
    "network": {
      "eth0": {
        "rx_bytes": 1234567890,
        "tx_bytes": 987654321,
        "rx_packets": 1000000,
        "tx_packets": 800000
      }
    }
  }
}
```

### Consulta de Métricas

```http
GET /api/v1/metrics/:device_id?from=<timestamp>&to=<timestamp>
Authorization: Bearer <api-key>

Response:
{
  "device_id": "router-01",
  "metrics": [...],
  "count": 100
}
```

### Listar Dispositivos

```http
GET /api/v1/devices
Authorization: Bearer <api-key>

Response:
{
  "devices": [
    {
      "id": "router-01",
      "type": "router",
      "location": "site-a",
      "last_seen": 1702598400,
      "status": "online"
    }
  ]
}
```

### Health Check

```http
GET /api/v1/health

Response:
{
  "status": "healthy",
  "uptime": 86400,
  "devices_online": 25,
  "metrics_received": 150000
}
```

## Integraciones

### Zabbix

El servidor expone métricas en formato compatible con Zabbix Trapper:

```bash
# Configurar en Zabbix
zabbix_sender -z zabbix-server -s "router-01" -k cpu.usage -o 45.2
```

### Prometheus

Endpoint de exportación para Prometheus:

```http
GET /metrics

# HELP intermedia_cpu_usage CPU usage percentage
# TYPE intermedia_cpu_usage gauge
intermedia_cpu_usage{device="router-01"} 45.2
```

## Configuración

Archivo `config.yaml`:

```yaml
server:
  port: 8080
  host: 0.0.0.0
  
auth:
  enabled: true
  api_keys:
    - key: "secret-key-1"
      name: "production-agents"
    - key: "secret-key-2"
      name: "test-agents"

storage:
  type: redis  # redis, memory, postgres
  redis:
    host: localhost
    port: 6379
    db: 0
  retention: 7d  # Retención de métricas en cache

integrations:
  zabbix:
    enabled: true
    server: zabbix-server:10051
  prometheus:
    enabled: true
    port: 9090
```

## Despliegue

### Docker

```bash
# Build
docker build -t intermedia-api:latest -f docker/Dockerfile .

# Run
docker run -d \
  -p 8080:8080 \
  -v $(pwd)/config.yaml:/app/config.yaml \
  --name intermedia-api \
  intermedia-api:latest
```

### Docker Compose

```yaml
version: '3.8'
services:
  api:
    build: ./api
    ports:
      - "8080:8080"
    environment:
      - CONFIG_FILE=/app/config.yaml
    volumes:
      - ./config.yaml:/app/config.yaml
    depends_on:
      - redis
      
  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"
```

## Desarrollo

### Requisitos

- Go 1.21+
- Redis (opcional)
- PostgreSQL (opcional)

### Ejecutar en desarrollo

```bash
cd api
go mod download
go run server/main.go --config config.yaml
```

### Tests

```bash
go test ./...
go test -cover ./...
```

### Build

```bash
go build -o intermedia-api server/main.go
```

## Seguridad

- ✅ Autenticación mediante API Keys
- ✅ Rate limiting por dispositivo
- ✅ Validación de payloads
- ✅ HTTPS/TLS recomendado en producción
- ✅ Logs de auditoría

## Monitoreo del API

El servidor expone sus propias métricas:

- Requests por segundo
- Latencia de endpoints
- Dispositivos activos
- Errores y timeouts
- Uso de memoria y CPU

## Estado Actual

🚧 **Planificado** - Este módulo está en la Fase 3 del roadmap.

Actualmente se usa Zabbix Server directamente en `/config`.

## Roadmap

- [ ] Implementación básica en Go
- [ ] Autenticación con API Keys
- [ ] Cache en Redis
- [ ] Exportador Zabbix
- [ ] Exportador Prometheus
- [ ] Dashboard de administración
- [ ] Alertas y notificaciones
- [ ] Clustering y HA
