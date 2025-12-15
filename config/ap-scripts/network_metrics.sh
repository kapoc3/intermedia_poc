#!/bin/bash

# Script para generar métricas de red personalizadas para AP

case "$1" in
    "device.status")
        # Estado del dispositivo (1=UP, 0=DOWN)
        if pgrep -f "tail -f /dev/null" > /dev/null; then
            echo 1
        else
            echo 0
        fi
        ;;
    
    "bandwidth.in")
        # Ancho de banda de entrada en bytes/segundo
        INTERFACE="eth0"
        if [ -f "/sys/class/net/$INTERFACE/statistics/rx_bytes" ]; then
            cat /sys/class/net/$INTERFACE/statistics/rx_bytes
        else
            # Valor simulado para AP (más tráfico que router)
            echo $((RANDOM * 1500 + 80000))
        fi
        ;;
    
    "bandwidth.out")
        # Ancho de banda de salida en bytes/segundo
        INTERFACE="eth0"
        if [ -f "/sys/class/net/$INTERFACE/statistics/tx_bytes" ]; then
            cat /sys/class/net/$INTERFACE/statistics/tx_bytes
        else
            # Valor simulado
            echo $((RANDOM * 1200 + 60000))
        fi
        ;;
    
    "latency.ping")
        # Latencia en milisegundos
        # AP típicamente tiene latencia más baja
        LATENCY=$((RANDOM % 30 + 1))
        echo "$LATENCY"
        ;;
    
    "packets.in")
        # Paquetes recibidos
        INTERFACE="eth0"
        if [ -f "/sys/class/net/$INTERFACE/statistics/rx_packets" ]; then
            cat /sys/class/net/$INTERFACE/statistics/rx_packets
        else
            echo $((RANDOM * 150 + 15000))
        fi
        ;;
    
    "packets.out")
        # Paquetes transmitidos
        INTERFACE="eth0"
        if [ -f "/sys/class/net/$INTERFACE/statistics/tx_packets" ]; then
            cat /sys/class/net/$INTERFACE/statistics/tx_packets
        else
            echo $((RANDOM * 120 + 12000))
        fi
        ;;
    
    "connection.count")
        # Número de conexiones activas (AP tiene más conexiones)
        if command -v netstat > /dev/null; then
            netstat -an | grep ESTABLISHED | wc -l
        else
            echo $((RANDOM % 100 + 20))
        fi
        ;;
    
    "wifi.clients")
        # Número de clientes WiFi conectados (específico para AP)
        # Simulamos entre 5 y 25 clientes
        echo $((RANDOM % 20 + 5))
        ;;
    
    *)
        echo "Usage: $0 {device.status|bandwidth.in|bandwidth.out|latency.ping|packets.in|packets.out|connection.count|wifi.clients}"
        exit 1
        ;;
esac
