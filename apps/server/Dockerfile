FROM nginx:1.29.0

RUN apt-get update && \
    apt-get install -y micro && \
    apt-get install -y openssl && \
    apt-get install -y curl && \
    rm -rf /var/lib/apt/lists/*

COPY ./conf.d /etc/nginx/conf.d/

WORKDIR /etc/nginx/