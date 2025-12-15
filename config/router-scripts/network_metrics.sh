#!/bin/bash

# Script para generar métricas de red personalizadas

case "$1" in
    "device.status")
        # Estado del dispositivo (1=UP, 0=DOWN)
        # Verificamos si el proceso principal está corriendo
        if pgrep -f "tail -f /dev/null" > /dev/null; then
            echo 1
        else
            echo 0
        fi
        ;;
    
    "bandwidth.in")
        # Ancho de banda de entrada en bytes/segundo
        # Simulamos tráfico de entrada variable
        INTERFACE="eth0"
        if [ -f "/sys/class/net/$INTERFACE/statistics/rx_bytes" ]; then
            cat /sys/class/net/$INTERFACE/statistics/rx_bytes
        else
            # Valor simulado si no existe la interfaz
            echo $((RANDOM * 1000 + 50000))
        fi
        ;;
    
    "bandwidth.out")
        # Ancho de banda de salida en bytes/segundo
        INTERFACE="eth0"
        if [ -f "/sys/class/net/$INTERFACE/statistics/tx_bytes" ]; then
            cat /sys/class/net/$INTERFACE/statistics/tx_bytes
        else
            # Valor simulado si no existe la interfaz
            echo $((RANDOM * 1000 + 30000))
        fi
        ;;
    
    "latency.ping")
        # Latencia en milisegundos (ping a gateway simulado)
        # Simulamos latencia entre 1-50ms
        LATENCY=$((RANDOM % 50 + 1))
        echo "$LATENCY"
        ;;
    
    "packets.in")
        # Paquetes recibidos
        INTERFACE="eth0"
        if [ -f "/sys/class/net/$INTERFACE/statistics/rx_packets" ]; then
            cat /sys/class/net/$INTERFACE/statistics/rx_packets
        else
            echo $((RANDOM * 100 + 10000))
        fi
        ;;
    
    "packets.out")
        # Paquetes transmitidos
        INTERFACE="eth0"
        if [ -f "/sys/class/net/$INTERFACE/statistics/tx_packets" ]; then
            cat /sys/class/net/$INTERFACE/statistics/tx_packets
        else
            echo $((RANDOM * 100 + 8000))
        fi
        ;;
    
    "connection.count")
        # Número de conexiones activas
        if command -v netstat > /dev/null; then
            netstat -an | grep ESTABLISHED | wc -l
        else
            # Valor simulado
            echo $((RANDOM % 50 + 10))
        fi
        ;;
    
    *)
        echo "Usage: $0 {device.status|bandwidth.in|bandwidth.out|latency.ping|packets.in|packets.out|connection.count}"
        exit 1
        ;;
esac
