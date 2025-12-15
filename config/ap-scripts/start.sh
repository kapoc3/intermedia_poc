#!/bin/bash

echo "=========================================="
echo "Iniciando Access Point Simulado"
echo "Hostname: ${HOSTNAME}"
echo "AP ID: ${AP_ID}"
echo "Router IP: ${ROUTER_IP}"
echo "Zabbix Server: ${ZABBIX_SERVER}"
echo "=========================================="

# Configurar interfaces de red
echo "Configurando interfaces de red..."
ip link set dev eth0 up 2>/dev/null || true
ip link set dev eth1 up 2>/dev/null || true

# Configurar ruta por defecto hacia el router
echo "Configurando ruta por defecto..."
ip route add default via ${ROUTER_IP} 2>/dev/null || true

# Generar estadísticas simuladas de WiFi
echo "Generando estadísticas de WiFi..."
cat > /tmp/ap_stats.sh << 'EOF'
#!/bin/bash
while true; do
    # Simular clientes conectados y estadísticas WiFi
    CLIENTS=$((RANDOM % 20 + 1))
    SIGNAL=$((RANDOM % 30 + 70))
    CHANNEL=$((RANDOM % 11 + 1))
    
    cat > /tmp/wifi_stats.txt << STATS
Clientes conectados: $CLIENTS
Señal promedio: -$SIGNAL dBm
Canal: $CHANNEL
SSID: InterMedia-Lab
Frecuencia: 2.4 GHz
STATS
    
    sleep 60
done
EOF
chmod +x /tmp/ap_stats.sh
/tmp/ap_stats.sh &

# Iniciar SNMP daemon
echo "Iniciando SNMP daemon..."
snmpd -f -Lo -C -c /etc/snmp/snmpd.conf &

# Iniciar Zabbix Agent 2 en modo activo
echo "Iniciando Zabbix Agent 2..."
zabbix_agent2 -c /etc/zabbix/zabbix_agent2.conf &

echo "Access Point simulado iniciado correctamente"
echo "Esperando conexiones..."

# Mantener el contenedor activo
tail -f /dev/null
