FROM swift:5.9-jammy AS build

WORKDIR /build

# Copia primeiro o manifesto para aproveitar cache de dependências
COPY Package.swift ./

# Baixa e resolve dependências
RUN swift package resolve

# Agora copia o restante do projeto
COPY . .

# Compila em release
RUN swift build -c release --static-swift-stdlib

# Prepara só o executável para o estágio final
RUN mkdir -p /staging && \
    cp "$(swift build -c release --show-bin-path)/App" /staging/App

FROM ubuntu:22.04

RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y \
    ca-certificates \
    tzdata && \
    rm -rf /var/lib/apt/lists/*

# Usuário não-root
RUN useradd --system --create-home --home-dir /app vapor

WORKDIR /app

COPY --from=build --chown=vapor:vapor /staging /app

USER vapor:vapor

EXPOSE 8080

ENTRYPOINT ["./App"]
