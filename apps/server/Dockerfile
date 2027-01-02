FROM nginx:1.29.0

RUN apt-get update && \
    apt-get install -y curl --no-install-recommends && \
    rm -rf /var/lib/apt/lists/* && \
    rm -f /etc/nginx/conf.d/default.conf

COPY ./conf.d /etc/nginx/conf.d/

WORKDIR /etc/nginx/

EXPOSE 80 443