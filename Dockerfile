FROM debian:stable-slim AS builder
ARG NOVACOIN_REPO_URL=https://github.com/arqop/novacoin.git
ARG NOVACOIN_REF=71872641331f6aae068cff0430abea0533e13a4b
ARG LIBOQS_REF=0.16.0
ARG MAKE_JOBS=4
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates git build-essential cmake pkg-config libssl-dev libboost-atomic-dev libboost-chrono-dev libboost-filesystem-dev libboost-program-options-dev libboost-thread-dev libdb5.3++-dev libzstd-dev zlib1g-dev && rm -rf /var/lib/apt/lists/*
WORKDIR /tmp
RUN git clone --depth 1 --branch "${LIBOQS_REF}" https://github.com/open-quantum-safe/liboqs.git liboqs \
 && cmake -S liboqs -B liboqs-build -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local -DCMAKE_INSTALL_LIBDIR=lib -DBUILD_SHARED_LIBS=OFF -DOQS_BUILD_ONLY_LIB=ON -DOQS_MINIMAL_BUILD=SIG_falcon_512 \
 && cmake --build liboqs-build --parallel "${MAKE_JOBS}" && cmake --install liboqs-build
RUN git clone "${NOVACOIN_REPO_URL}" novacoin-src \
 && git -C novacoin-src fetch --depth 1 origin "${NOVACOIN_REF}" \
 && git -C novacoin-src checkout --detach FETCH_HEAD \
 && git -C novacoin-src submodule update --init --recursive --depth 1
WORKDIR /tmp/novacoin-src
RUN cmake -S src -B build -DCMAKE_BUILD_TYPE=Release -DBerkeleyDB_LIB_name=libdb_cxx-5.3 \
 && cmake --build build --parallel "${MAKE_JOBS}" && strip --strip-unneeded build/novacoind

FROM debian:stable-slim
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates gosu bash curl libdb5.3++ libssl3 libzstd1 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -u 1000 -s /bin/bash novacoin
COPY --from=builder --chmod=755 /tmp/novacoin-src/build/novacoind /usr/local/bin/novacoind
COPY --chmod=755 docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["novacoind"]
