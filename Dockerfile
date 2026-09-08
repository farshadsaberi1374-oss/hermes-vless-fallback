FROM alpine:latest
RUN apk add --no-cache unzip curl
RUN curl -L -o /tmp/xray.zip https://github.com/XTLS/Xray-core/releases/download/v1.8.12/Xray-linux-64.zip &&     unzip /tmp/xray.zip -d /usr/local/bin &&     chmod +x /usr/local/bin/xray && rm -f /tmp/xray.zip
COPY config.json /etc/xray/config.json
EXPOSE 443
CMD ["/usr/local/bin/xray","run","-config","/etc/xray/config.json"]
