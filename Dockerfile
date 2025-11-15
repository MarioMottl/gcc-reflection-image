FROM ubuntu:24.04 AS gcc-builder

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    git \
    flex \
    bison \
    libgmp-dev \
    libmpfr-dev \
    libmpc-dev \
    libisl-dev \
    zlib1g-dev \
    wget \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src

ARG GCC_REFLECTION_REPO="https://forge.sourceware.org/marek/gcc.git"
ARG GCC_REFLECTION_BRANCH="reflection"

RUN git clone --depth=1 -b "${GCC_REFLECTION_BRANCH}" "${GCC_REFLECTION_REPO}" gcc-reflection

WORKDIR /src/gcc-reflection


RUN mkdir build
WORKDIR /src/gcc-reflection/build

RUN ../configure \
    --prefix=/opt/gcc-reflection \
    --enable-languages=c,c++ \
    --disable-multilib \
    --disable-bootstrap \
    --disable-nls

RUN make -j"$(nproc)" && make install

RUN /opt/gcc-reflection/bin/g++ --version

FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

COPY --from=gcc-builder /opt/gcc-reflection /opt/gcc-reflection

ENV PATH="/opt/gcc-reflection/bin:${PATH}"
ENV CC=/opt/gcc-reflection/bin/gcc
ENV CXX=/opt/gcc-reflection/bin/g++

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    cmake \
    ninja-build \
    gdb \
    pkg-config \
    && rm -rf /var/lib/apt/lists/*

LABEL org.opencontainers.image.source="https://github.com/MarioMottl/gcc-reflection-image"
LABEL org.opencontainers.image.description="Experimental GCC with C++26 reflection (P2996) for devcontainers"
LABEL org.opencontainers.image.licenses="GPL-3.0-or-later"

CMD [ "bash" ]
