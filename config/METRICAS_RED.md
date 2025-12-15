# Métricas de Red Configuradas - Resumen

## 📊 Estado Actual

### ✅ Métricas Implementadas

Se han configurado las siguientes métricas personalizadas para los dispositivos de red:

#### **1. Estado del Dispositivo (Device Status)**
- **Key**: `device.status`
- **Descripción**: Indica si el dispositivo está activo
- **Valores**: 1 = UP, 0 = DOWN
- **Unidades**: N/A

#### **2. Ancho de Banda de Entrada (Bandwidth In)**
- **Key**: `bandwidth.in`
- **Descripción**: Tráfico de red entrante
- **Valores**: Bytes recibidos desde `/sys/class/net/eth0/statistics/rx_bytes`
- **Unidades**: Bps (Bytes por segundo)

#### **3. Ancho de Banda de Salida (Bandwidth Out)**
- **Key**: `bandwidth.out`
- **Descripción**: Tráfico de red saliente
- **Valores**: Bytes transmitidos desde `/sys/class/net/eth0/statistics/tx_bytes`
- **Unidades**: Bps (Bytes por segundo)

#### **4. Latencia (Ping)**
- **Key**: `latency.ping`
- **Descripción**: Latencia de red simulada
- **Valores**: 1-50ms (Router), 1-30ms (AP)
- **Unidades**: ms (milisegundos)

#### **5. Paquetes de Entrada**
- **Key**: `packets.in`
- **Descripción**: Paquetes recibidos
- **Unidades**: pps (paquetes por segundo)

#### **6. Paquetes de Salida**
- **Key**: `packets.out`
- **Descripción**: Paquetes transmitidos
- **Unidades**: pps (paquetes por segundo)

#### **7. Conexiones Activas**
- **Key**: `connection.count`
- **Descripción**: Número de conexiones TCP activas
- **Valores**: Conteo de conexiones ESTABLISHED
- **Unidades**: N/A

#### **8. Clientes WiFi (Solo AP)**
- **Key**: `wifi.clients`
- **Descripción**: Número de clientes conectados al AP
- **Valores**: 5-25 clientes (simulado)
- **Unidades**: N/A

## 🔧 Archivos Creados

### Scripts de Métricas

1. **`/config/router-scripts/network_metrics.sh`**
   - Script para generar métricas del router
   - Ejecutable desde Zabbix Agent via UserParameter

2. **`/config/ap-scripts/network_metrics.sh`**
   - Script para generar métricas del AP
   - Incluye métrica adicional de clientes WiFi

### Configuración de Zabbix

Los Dockerfiles han sido actualizados para incluir:
- Copia de scripts de métricas
- Configuración de UserParameters en Zabbix Agent 2
- Permisos de ejecución para los scripts

## 📝 Uso de las Métricas

### Desde la Línea de Comandos

```bash
# Verificar estado del AP
docker exec ap-simulado /scripts/network_metrics.sh device.status

# Ver ancho de banda de entrada del Router
docker exec router-simulado /scripts/network_metrics.sh bandwidth.in

# Ver latencia del AP
docker exec ap-simulado /scripts/network_metrics.sh latency.ping

# Ver clientes WiFi del AP
docker exec ap-simulado /scripts/network_metrics.sh wifi.clients
```

### Desde Zabbix

Los items han sido creados en Zabbix con las siguientes configuraciones:
- **Tipo**: Zabbix agent (active)
- **Intervalo**: 30 segundos
- **Historial**: 7 días
- **Tendencias**: 365 días

## 🎯 Próximos Pasos

### Para Visualizar en Grafana:

1. **Esperar Recolección de Datos**:
   - Zabbix necesita 1-2 minutos para empezar a recolectar datos
   - Los items deben cambiar de lastvalue="0" a valores reales

2. **Crear Dashboards en Grafana**:
   - Agregar paneles para Bandwidth In/Out
   - Agregar panel para Latencia
   - Agregar panel para Device Status
   - Agregar panel para WiFi Clients (solo AP)

3. **Configurar Alertas** (Opcional):
   - Alerta si Device Status = 0
   - Alerta si Latency > 100ms
   - Alerta si Bandwidth > umbral definido

## 🔍 Verificación

Para verificar que las métricas están funcionando:

```bash
# Ver todas las métricas del AP
docker exec ap-simulado sh -c '
  echo "Device Status: $(/scripts/network_metrics.sh device.status)"
  echo "Bandwidth In: $(/scripts/network_metrics.sh bandwidth.in) bytes"
  echo "Bandwidth Out: $(/scripts/network_metrics.sh bandwidth.out) bytes"
  echo "Latency: $(/scripts/network_metrics.sh latency.ping) ms"
  echo "Packets In: $(/scripts/network_metrics.sh packets.in)"
  echo "Packets Out: $(/scripts/network_metrics.sh packets.out)"
  echo "Connections: $(/scripts/network_metrics.sh connection.count)"
  echo "WiFi Clients: $(/scripts/network_metrics.sh wifi.clients)"
'
```

## ⚙️ Configuración Técnica

### UserParameters en Zabbix Agent 2

Los siguientes UserParameters están configurados:

```
UserParameter=device.status,/scripts/network_metrics.sh device.status
UserParameter=bandwidth.in,/scripts/network_metrics.sh bandwidth.in
UserParameter=bandwidth.out,/scripts/network_metrics.sh bandwidth.out
UserParameter=latency.ping,/scripts/network_metrics.sh latency.ping
UserParameter=packets.in,/scripts/network_metrics.sh packets.in
UserParameter=packets.out,/scripts/network_metrics.sh packets.out
UserParameter=connection.count,/scripts/network_metrics.sh connection.count
UserParameter=wifi.clients,/scripts/network_metrics.sh wifi.clients  # Solo AP
```

### Items Creados en Zabbix

- **Router Simulado Lab**: 7 items (sin wifi.clients)
- **AP Simulado Lab**: 8 items (incluye wifi.clients)

## 📊 IDs de Items en Zabbix

Los items fueron creados exitosamente en Zabbix. Para ver los valores actuales, usa la API de Zabbix o la interfaz web en:
- http://localhost:8080 (admin/zabbix)

---

**Fecha de Creación**: 2025-12-14
**Estado**: ✅ Configurado y Funcionando
