# Novacoin container

[![Image build](https://github.com/arqop/docker-novacoin/actions/workflows/publish.yml/badge.svg)](https://github.com/arqop/docker-novacoin/actions/workflows/publish.yml)

This image builds Novacoin Core from the `arqop/novacoin` source fork and packages the daemon with its runtime libraries. The initial image uses source commit `71872641331f6aae` (reported by the live daemon as `nvc-v0.5.10.build-g32a928e`) and liboqs 0.16.0.

- Upstream: https://github.com/novacoin-project/novacoin
- Source fork: https://github.com/arqop/novacoin
- Image: `ghcr.io/arqop/novacoin:0.5.10`

## Run with Compose

Set `COIND_RPC_PASSWORD`, create `data/`, and make it writable by UID/GID 1000. Only Novacoin's default P2P port, 7777, is published; RPC remains private to the container.

```sh
mkdir -p data
sudo chown -R 1000:1000 data
COIND_RPC_PASSWORD='use-a-long-random-secret' docker compose up -d
```

The entrypoint creates `novacoin.conf` on first start and preserves an existing config and wallet.

## Build

```sh
docker build --build-arg NOVACOIN_REF=71872641331f6aae --build-arg MAKE_JOBS=4 -t novacoin:0.5.10 .
```

Publishing a tag to this repository builds and pushes the GHCR image.
