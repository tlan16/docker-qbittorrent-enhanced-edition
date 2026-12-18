FROM alpine AS download

ARG TARGETARCH

WORKDIR /download
RUN apk add --no-cache unzip wget bash curl
COPY ./scripts/download.sh /download/download.sh

RUN bash /download/download.sh && \
    unzip -q /download/qbtenh.zip -d /download/output && \
    rm /download/qbtenh.zip

FROM alpine AS vuetorrent

WORKDIR /download
RUN apk add --no-cache unzip wget curl
COPY ./download-vuetorrent.sh /download/download-vuetorrent.sh

RUN sh /download/download-vuetorrent.sh && \
    unzip -q /download/vuetorrent.zip && \
    rm /download/vuetorrent.zip /download/download-vuetorrent.sh

FROM linuxserver/qbittorrent:latest

COPY --chmod=755 --from=download /download/output/qbittorrent-nox /usr/bin/qbittorrent-nox
COPY --from=vuetorrent /download/vuetorrent /vuetorrent

HEALTHCHECK CMD curl -f --head http://localhost:8080
