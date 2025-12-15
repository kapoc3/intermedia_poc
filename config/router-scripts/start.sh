#!/bin/bash

echo "=========================================="
echo "Iniciando Router Simulado"
echo "Hostname: ${HOSTNAME}"
echo "Router ID: ${ROUTER_ID}"
echo "Zabbix Server: ${ZABBIX_SERVER}"
echo "=========================================="

# Configurar interfaces de red
echo "Configurando interfaces de red..."
ip link set dev eth0 up 2>/dev/null || true
ip link set dev eth1 up 2>/dev/null || true
ip link set dev eth2 up 2>/dev/null || true

# Habilitar IP forwarding
echo "Habilitando IP forwarding..."
echo 1 > /proc/sys/net/ipv4/ip_forward 2>/dev/null || true

# Configurar NAT para simular router
echo "Configurando NAT..."
iptables -t nat -A POSTROUTING -o eth2 -j MASQUERADE 2>/dev/null || true
iptables -A FORWARD -i eth0 -o eth2 -j ACCEPT 2>/dev/null || true
iptables -A FORWARD -i eth1 -o eth2 -j ACCEPT 2>/dev/null || true
iptables -A FORWARD -i eth2 -o eth0 -m state --state RELATED,ESTABLISHED -j ACCEPT 2>/dev/null || true
iptables -A FORWARD -i eth2 -o eth1 -m state --state RELATED,ESTABLISHED -j ACCEPT 2>/dev/null || true

# Generar estadísticas simuladas
echo "Generando estadísticas de tráfico..."
cat > /tmp/router_stats.sh << 'EOF'
#!/bin/bash
while true; do
    # Simular tráfico y estadísticas
    RX_BYTES=$((RANDOM * 1000 + 1000000))
    TX_BYTES=$((RANDOM * 1000 + 1000000))
    echo "RX: $RX_BYTES bytes, TX: $TX_BYTES bytes" > /tmp/traffic_stats.txt
    sleep 60
done
EOF
chmod +x /tmp/router_stats.sh
/tmp/router_stats.sh &

# Iniciar SNMP daemon
echo "Iniciando SNMP daemon..."
snmpd -f -Lo -C -c /etc/snmp/snmpd.conf &

# Iniciar Zabbix Agent 2 en modo activo
echo "Iniciando Zabbix Agent 2..."
zabbix_agent2 -c /etc/zabbix/zabbix_agent2.conf &

echo "Router simulado iniciado correctamente"
echo "Esperando conexiones..."

# Mantener el contenedor activo
tail -f /dev/null
