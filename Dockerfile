ARG BASE_IMAGE=alpine:3.25
FROM ${BASE_IMAGE}

LABEL maintainer="Adrian Lapierre <al@alapierre.io>"

RUN apk upgrade --no-cache \
    && apk add --no-cache libtasn1 giflib

CMD ["sh"]
