#!/bin/sh
SMB_OUTPUT=$(smbclient "//localhost/monitor" -N -c "get ok.txt -" 2>/dev/null)
LOCAL_OUTPUT=$(cat /opt/monitor/share/ok.txt 2>/dev/null)
if [ "$SMB_OUTPUT" != "$LOCAL_OUTPUT" ]; then
    echo "Healthcheck failed: Samba output does not match local file"
    exit 1
fi
