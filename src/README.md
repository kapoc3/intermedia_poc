# Agente de Monitoreo en C

## Descripción

Este directorio contiene el código fuente del agente de monitoreo escrito en C, diseñado para ejecutarse en dispositivos de red con recursos limitados.

## Estructura

```
agent/
├── main.c              # Punto de entrada del agente
├── metrics/            # Módulos de recolección de métricas
│   ├── cpu.c          # Métricas de CPU
│   ├── memory.c       # Métricas de memoria
│   ├── network.c      # Métricas de red
│   └── system.c       # Métricas del sistema
├── transport/          # Comunicación con API Server
│   ├── http_client.c  # Cliente HTTP
│   └── protocol.c     # Protocolo de comunicación
└── config/             # Configuración del agente
    └── agent_config.c # Parser de configuración
```

## Características

- **Ligero**: Consumo mínimo de memoria (<5MB)
- **Portable**: Compatible con x86, ARM, MIPS
- **Eficiente**: Recolección de métricas sin impacto en el dispositivo
- **Configurable**: Archivo de configuración simple

## Compilación

```bash
# Compilar para la arquitectura actual
make

# Cross-compilation para ARM
make ARCH=arm

# Cross-compilation para MIPS
make ARCH=mips
```

## Configuración

El agente se configura mediante `/etc/intermedia/agent.conf`:

```ini
[server]
api_url = http://api-server:8080
api_key = your-api-key-here
interval = 30

[metrics]
cpu = true
memory = true
network = true
system = true

[device]
type = router
hostname = router-01
location = site-a
```

## Métricas Recolectadas

### CPU
- Uso por núcleo
- Tiempo en user/system/idle/iowait
- Load average (1m, 5m, 15m)

### Memoria
- Total, usado, disponible
- Buffers y cache
- Swap

### Red
- Bytes In/Out por interfaz
- Paquetes In/Out
- Errores y drops
- Latencia (ping a gateway)

### Sistema
- Uptime
- Número de procesos
- Conexiones activas
- Temperatura (si disponible)

## Desarrollo

### Agregar Nueva Métrica

1. Crear archivo en `metrics/nueva_metrica.c`
2. Implementar función de recolección
3. Agregar header en `include/metrics.h`
4. Registrar en `main.c`

### Tests

```bash
make test
./tests/run_all_tests
```

## Estado Actual

🚧 **En Desarrollo** - Este módulo está planificado para la Fase 2 del proyecto.

Actualmente se usa Zabbix Agent 2 como POC en `/config`.
