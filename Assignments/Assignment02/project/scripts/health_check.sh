#!/bin/bash

BACKENDS=("10.0.10.18" "10.0.10.160" "10.0.10.253")
LOG_FILE="backend_health.log"

while true
do
    for IP in "${BACKENDS[@]}"
    do
        STATUS=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 "http://$IP/")

        if [[ "$STATUS" =~ ^2[0-9][0-9]$ ]]; then
            MESSAGE="$(date '+%Y-%m-%d %H:%M:%S') - $IP - HEALTHY - HTTP $STATUS"
        else
            MESSAGE="$(date '+%Y-%m-%d %H:%M:%S') - $IP - FAILED - HTTP $STATUS"
            echo "ALERT: Backend $IP is not responding!"
        fi

        echo "$MESSAGE" | tee -a "$LOG_FILE"
    done

    sleep 30
done
