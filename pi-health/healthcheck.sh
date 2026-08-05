#!/bin/bash

TAILSCALE_IP=${TAILSCALE_IP:-100.123.199.118}

echo "Content-type: text/html"
echo
echo "<html><head><title>Raspberry Pi Health</title></head><body>"
echo "<h2>Docker Service Health</h2>"
echo "<table border='1' cellpadding='5' cellspacing='0'>"
echo "<tr><th>Service</th><th>Status</th><th>URL</th></tr>"

declare -A services=(
  ["File Browser"]="8095"
  ["Portainer"]="9000"
  ["Heimdall"]="8080"
  ["Nextcloud"]="8888"
  ["Movies"]="5055"
  ["Torrent"]="8282"
  ["Jellyfin"]="8096"
  ["AdGuard"]="82"
  ["Immich"]="2283"
  ["Netdata"]="19999"
)

for service in "${!services[@]}"; do
    port="${services[$service]}"
    url="http://${TAILSCALE_IP}:${port}"
    if curl -s --head --request GET "$url" | grep "200 OK" > /dev/null; then
        status="<span style='color:green;'>UP</span>"
    else
        status="<span style='color:red;'>DOWN</span>"
    fi
    echo "<tr><td>$service</td><td>$status</td><td><a href='$url' target='_blank'>$url</a></td></tr>"
done

echo "</table>"
echo "</body></html>"

