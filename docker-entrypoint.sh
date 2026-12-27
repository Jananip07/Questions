#!/bin/sh
set -eu

PORT="${PORT:-8080}"

# Update Tomcat HTTP connector port to match cloud provider's injected $PORT
sed -i "s/Connector port=\"8080\"/Connector port=\"${PORT}\"/" /usr/local/tomcat/conf/server.xml

# Allow Tomcat to read forwarded HTTPS metadata from Render / Railway reverse proxies
if ! grep -q "RemoteIpValve" /usr/local/tomcat/conf/server.xml; then
    sed -i 's|<Host name="localhost"|<Valve className="org.apache.catalina.valves.RemoteIpValve" protocolHeader="x-forwarded-proto" remoteIpHeader="x-forwarded-for" />\n      <Host name="localhost"|' /usr/local/tomcat/conf/server.xml
fi

# Ensure UTF-8 URIEncoding on connector
if ! grep -q "URIEncoding=" /usr/local/tomcat/conf/server.xml; then
    sed -i "s/Connector port=\"${PORT}\"/Connector port=\"${PORT}\" URIEncoding=\"UTF-8\"/" /usr/local/tomcat/conf/server.xml
fi

echo "Starting Apache Tomcat 10.1 on port ${PORT}..."
exec catalina.sh run
