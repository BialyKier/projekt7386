FROM nginx:1.29.0

RUN apt-get update && \
    apt-get install -y micro && \
    apt-get install -y openssl

WORKDIR /etc/nginx/