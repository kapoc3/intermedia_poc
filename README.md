# InterMedia Network Monitoring POC

## 📋 Descripción del Proyecto

Este proyecto es una Prueba de Concepto (POC) para un sistema de monitoreo de red diseñado para dispositivos de red (routers, access points, switches). La arquitectura está compuesta por un **agente ligero escrito en C** que se ejecuta en los dispositivos y un **servidor API** que centraliza la recolección y exposición de métricas.

## 🏗️ Arquitectura del Sistema

```
┌─────────────────────────────────────────────────────────────┐
│                    ARQUITECTURA GENERAL                      │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌──────────────┐         ┌──────────────┐                  │
│  │  Dispositivo │         │  Dispositivo │                  │
│  │   Router     │         │     AP       │                  │
│  │              │         │              │                  │
│  │  ┌────────┐  │         │  ┌────────┐  │                  │
│  │  │ Agente │  │         │  │ Agente │  │                  │
│  │  │   C    │  │         │  │   C    │  │                  │
│  │  └───┬────┘  │         │  └───┬────┘  │                  │
│  └──────┼───────┘         └──────┼───────┘                  │
│         │                        │                           │
│         └────────┬───────────────┘                           │
│                  │                                           │
│                  ▼                                           │
│         ┌─────────────────┐                                 │
│         │   API Server    │                                 │
│         │  (Metrics API)  │                                 │
│         └────────┬────────┘                                 │
│                  │                                           │
│         ┌────────┴────────┐                                 │
│         │                 │                                 │
│         ▼                 ▼                                 │
│  ┌──────────┐      ┌──────────┐                            │
│  │  Zabbix  │      │ Grafana  │                            │
│  │  Server  │      │Dashboard │                            │
│  └──────────┘      └──────────┘                            │
│                                                              │
└──────────────────────────────────────────────────────────────┘
```

## 📁 Estructura del Proyecto

```
intermedia_poc/
├── README.md                          # Este archivo
├── config/                            # Configuración actual (POC con Zabbix)
│   ├── docker-compose.yml            # Orquestación de servicios
│   ├── Dockerfile.router             # Imagen del router simulado
│   ├── Dockerfile.ap                 # Imagen del AP simulado
│   ├── router-scripts/               # Scripts del router
│   │   ├── network_metrics.sh       # Generador de métricas
│   │   └── start.sh                 # Script de inicio
│   ├── ap-scripts/                   # Scripts del AP
│   │   ├── network_metrics.sh       # Generador de métricas
│   │   └── start.sh                 # Script de inicio
│   ├── grafana/                      # Configuración de Grafana
│   │   └── provisioning/
│   │       ├── datasources/         # Datasources automáticos
│   │       └── dashboards/          # Dashboards provisionados
│   └── METRICAS_RED.md              # Documentación de métricas
│
├── src/                               # 🚀 AGENTE EN C (Futuro)
│   ├── agent/                        # Código del agente
│   │   ├── main.c                   # Punto de entrada
│   │   ├── metrics/                 # Recolección de métricas
│   │   │   ├── cpu.c               # Métricas de CPU
│   │   │   ├── memory.c            # Métricas de memoria
│   │   │   ├── network.c           # Métricas de red
│   │   │   └── system.c            # Métricas del sistema
│   │   ├── transport/               # Comunicación con API
│   │   │   ├── http_client.c       # Cliente HTTP
│   │   │   └── protocol.c          # Protocolo de comunicación
│   │   └── config/                  # Configuración del agente
│   │       └── agent_config.c      # Parser de configuración
│   ├── include/                     # Headers públicos
│   ├── tests/                       # Tests unitarios
│   └── Makefile                     # Build del agente
│
└── api/                               # 🌐 SERVIDOR API (Futuro)
    ├── server/                       # Código del servidor
    │   ├── main.go                  # Punto de entrada (Go/Node.js/Python)
    │   ├── handlers/                # Handlers HTTP
    │   │   ├── metrics.go          # Endpoint de métricas
    │   │   └── health.go           # Health checks
    │   ├── storage/                 # Almacenamiento temporal
    │   │   └── cache.go            # Cache de métricas
    │   └── integrations/            # Integraciones
    │       ├── zabbix.go           # Exportador Zabbix
    │       └── prometheus.go       # Exportador Prometheus
    ├── api/                         # Definición de API
    │   └── openapi.yaml            # Especificación OpenAPI
    └── docker/                      # Dockerfiles del servidor
        └── Dockerfile

```

## 🎯 Componentes Principales

### 1. **Agente en C** (`/src`)

El agente es un programa ligero escrito en C que se ejecuta directamente en los dispositivos de red.

#### Características:
- ✅ **Bajo consumo de recursos**: Diseñado para dispositivos embebidos
- ✅ **Control total**: Acceso directo a interfaces del sistema operativo
- ✅ **Estandarizado**: Mismo binario para todos los dispositivos compatibles
- ✅ **Portable**: Compatible con múltiples arquitecturas (x86, ARM, MIPS)
- ✅ **Sin dependencias**: Compilado estáticamente para máxima portabilidad

#### Métricas Recolectadas:
- **Sistema**: CPU, Memoria, Uptime, Load Average
- **Red**: Bandwidth (In/Out), Latencia, Paquetes, Conexiones
- **Dispositivo**: Estado, Temperatura, Clientes WiFi (AP)

#### Comunicación:
- Envía métricas al API Server vía HTTP/HTTPS
- Protocolo ligero basado en JSON
- Configuración mediante archivo `/etc/intermedia/agent.conf`

### 2. **API Server** (`/api`)

Servidor centralizado que recibe métricas de los agentes y las expone para sistemas de monitoreo.

#### Características:
- ✅ **RESTful API**: Endpoints estándar para consulta de métricas
- ✅ **Almacenamiento temporal**: Cache en memoria para consultas rápidas
- ✅ **Múltiples exportadores**: Zabbix, Prometheus, InfluxDB
- ✅ **Escalable**: Diseñado para manejar cientos de dispositivos
- ✅ **Seguro**: Autenticación y encriptación de comunicaciones

#### Endpoints Principales:
```
POST   /api/v1/metrics          # Recibir métricas de agentes
GET    /api/v1/metrics/:device  # Consultar métricas de un dispositivo
GET    /api/v1/devices          # Listar dispositivos activos
GET    /api/v1/health           # Health check del servidor
```

### 3. **Configuración Actual** (`/config`)

La implementación actual es una POC usando Zabbix Agent 2 y scripts en Bash para simular el comportamiento del agente en C.

#### Servicios Desplegados:
- **Zabbix Server**: Recolección y almacenamiento de métricas
- **Zabbix Web**: Interfaz de administración
- **Grafana**: Visualización de dashboards
- **MySQL**: Base de datos de Zabbix
- **Router Simulado**: Contenedor Alpine con agente Zabbix
- **AP Simulado**: Contenedor Alpine con agente Zabbix

## 🚀 Inicio Rápido

### Requisitos Previos

- Docker Engine 20.10+
- Docker Compose 2.0+
- 4GB RAM mínimo
- Puertos disponibles: 8080, 3000, 10051

### Instalación y Ejecución

```bash
# Clonar el repositorio
git clone <repository-url>
cd intermedia_poc

# Iniciar todos los servicios
cd config
docker-compose up -d

# Verificar que los servicios estén corriendo
docker-compose ps

# Ver logs
docker-compose logs -f
```

### Acceso a las Interfaces

| Servicio | URL | Credenciales |
|----------|-----|--------------|
| **Zabbix Web** | http://localhost:8080 | admin / zabbix |
| **Grafana** | http://localhost:3000 | admin / admin |

### Dashboards Disponibles

1. **AP Simulado - Metrics**
   - URL: http://localhost:3000/d/ap-simulado-metrics/ap-simulado-metrics
   - Métricas: CPU, Memory, Network, WiFi Clients

2. **Router Simulado - Metrics**
   - URL: http://localhost:3000/d/router-simulado-metrics/router-simulado-metrics
   - Métricas: CPU, Memory, Network, Connections

## 📊 Métricas Disponibles

### Métricas del Sistema
| Métrica | Descripción | Unidad |
|---------|-------------|--------|
| CPU Usage | Uso de CPU (user, system, idle, iowait) | % |
| Memory Utilization | Uso de memoria | % |
| System Uptime | Tiempo de actividad | segundos |
| Load Average | Carga del sistema (1m, 5m, 15m) | - |

### Métricas de Red
| Métrica | Descripción | Unidad |
|---------|-------------|--------|
| Device Status | Estado del dispositivo | 1=UP, 0=DOWN |
| Bandwidth In | Tráfico entrante | Bps |
| Bandwidth Out | Tráfico saliente | Bps |
| Latency | Latencia de red | ms |
| Packets In/Out | Paquetes recibidos/transmitidos | pps |
| Active Connections | Conexiones TCP activas | count |
| WiFi Clients | Clientes conectados (solo AP) | count |

## 🔧 Configuración

### Configurar Nuevos Dispositivos

1. **Agregar host en Zabbix**:
   ```bash
   # Acceder a Zabbix Web
   # Configuration → Hosts → Create host
   # Template: Linux by Zabbix agent active
   # Group: Linux servers
   ```

2. **Configurar agente en el dispositivo**:
   ```bash
   # Editar /etc/zabbix/zabbix_agent2.conf
   Server=<zabbix-server-ip>
   ServerActive=<zabbix-server-ip>:10051
   Hostname=<device-hostname>
   ```

3. **Crear dashboard en Grafana**:
   - Importar template existente
   - O crear nuevo dashboard personalizado

## 🛠️ Desarrollo

### Compilar Agente en C (Futuro)

```bash
cd src
make clean
make all

# Compilar para arquitectura específica
make ARCH=arm
make ARCH=mips
```

### Ejecutar API Server (Futuro)

```bash
cd api
go build -o intermedia-api server/main.go
./intermedia-api --config config.yaml
```

### Tests

```bash
# Tests del agente
cd src
make test

# Tests del API server
cd api
go test ./...
```

## 📈 Roadmap

### Fase 1: POC (Actual) ✅
- [x] Configuración de Zabbix Server
- [x] Simulación de dispositivos con Docker
- [x] Dashboards en Grafana
- [x] Métricas básicas de sistema y red

### Fase 2: Agente en C 🚧
- [ ] Implementar recolección de métricas en C
- [ ] Cliente HTTP para comunicación con API
- [ ] Configuración mediante archivo
- [ ] Cross-compilation para múltiples arquitecturas
- [ ] Tests unitarios y de integración

### Fase 3: API Server 📋
- [ ] Servidor API en Go/Node.js
- [ ] Endpoints RESTful
- [ ] Almacenamiento temporal en Redis
- [ ] Exportadores para Zabbix/Prometheus
- [ ] Autenticación y seguridad

### Fase 4: Producción 🎯
- [ ] Despliegue en dispositivos reales
- [ ] Monitoreo de múltiples sitios
- [ ] Alertas y notificaciones
- [ ] Reportes automáticos
- [ ] Documentación completa

## 🐛 Troubleshooting

### Los contenedores no inician
```bash
# Verificar logs
docker-compose logs zabbix-server
docker-compose logs grafana

# Reiniciar servicios
docker-compose restart
```

### No se recolectan métricas
```bash
# Verificar conectividad del agente
docker exec ap-simulado zabbix_agent2 -t agent.ping

# Ver logs del agente
docker exec ap-simulado tail -f /var/log/zabbix/zabbix_agent2.log
```

### Dashboards muestran "No data"
```bash
# Verificar que Zabbix está recolectando datos
# Zabbix Web → Monitoring → Latest data

# Reiniciar Grafana
docker restart grafana
```

## 📚 Documentación Adicional

- [Métricas de Red](config/METRICAS_RED.md) - Documentación detallada de métricas
- [Zabbix Documentation](https://www.zabbix.com/documentation/current/)
- [Grafana Documentation](https://grafana.com/docs/)

## 🤝 Contribución

Este es un proyecto POC interno. Para contribuir:

1. Crear un branch desde `main`
2. Implementar cambios con tests
3. Crear Pull Request con descripción detallada
4. Esperar revisión del equipo

## 📝 Licencia

Proyecto interno de InterMedia - Todos los derechos reservados

## 👥 Contacto

Para preguntas o soporte:
- Email: dev@intermedia.local
- Slack: #intermedia-monitoring

---

**Versión**: 0.1.0 (POC)  
**Última actualización**: Diciembre 2024  
**Estado**: 🚧 En Desarrollo
