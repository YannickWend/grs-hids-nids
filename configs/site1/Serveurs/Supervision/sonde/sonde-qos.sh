#!/bin/bash
DEST=10.1.10.1
PORT_VOIX=16400
PORT_BE=40000
OUT=/var/lib/prometheus/node-exporter/sonde_qos.prom
while true; do
  RTT_VOIX=$(timeout 3 hping3 --udp -p $PORT_VOIX -c 1 $DEST 2>&1 | grep -oP 'min/avg/max = \K[0-9.]+')
  RTT_BE=$(timeout 3 hping3 --udp -p $PORT_BE -c 1 $DEST 2>&1 | grep -oP 'min/avg/max = \K[0-9.]+')
  {
    echo "# TYPE sonde_rtt_ms gauge"
    echo "# TYPE sonde_perte gauge"
    if [ -n "$RTT_VOIX" ]; then
      echo "sonde_rtt_ms{classe=\"voix\"} $RTT_VOIX"
      echo "sonde_perte{classe=\"voix\"} 0"
    else
      echo "sonde_perte{classe=\"voix\"} 1"
    fi
    if [ -n "$RTT_BE" ]; then
      echo "sonde_rtt_ms{classe=\"best_effort\"} $RTT_BE"
      echo "sonde_perte{classe=\"best_effort\"} 0"
    else
      echo "sonde_perte{classe=\"best_effort\"} 1"
    fi
  } > $OUT.tmp
  mv $OUT.tmp $OUT
  sleep 1
done
