# Como explicado em aula, se fosse usada a imagem oficial do Swift para rodar, seria extremamente pesado.
# Logo, se usa o Multi-stage Build

# É usada a versão 5.9, como explicito em Package.swift.
# Não seria aconselhado usar alpine no caso do Swift pois ele é compilado nativamente e precisa da biblioteca "glibc" (padrão do Ubuntu).
# Por isso o uso do jammy, que é a versão mais recente do Ubuntu.
FROM swift:5.9-jammy AS build
WORKDIR /build

# Copia de apenas os arquivos de definição de pacotes primeiro
# É boa prática de otimização agrupar os arquivos de configuração em uma camada 
COPY ./Package.swift ./Package.resolved* ./
RUN --mount=type=cache,target=/root/.cache/org.swift.swiftpm \
    swift package resolve

COPY . .

# Usei as seguintes flags:
# -c release: Compila em modo de produção.
# --static-swift-stdlib: Inclui as bibliotecas do Swift no binário para não depender delas no SO final.
# -Xlinker --gc-sections: Remove código morto.
# strip e --strip-all: Remove símbolos de debug.
RUN --mount=type=cache,target=/root/.cache/org.swift.swiftpm \
    --mount=type=cache,target=/build/.build \
    swift build -c release --static-swift-stdlib \
    -Xlinker --gc-sections \
    && strip --strip-all .build/release/App \
    && cp .build/release/App /tmp/App

# -----------------------------------------------------    

# Encontrei que pode ser usado compress por meio de uma ferramenta chamada UPX (Ultimate Packer for eXecutables). 
# Isso tem chance de deixar o programa menos estável, mas para a calculadora, não tem impacto.
# Isso levou a imagem de 131MB para 70MB.
FROM ubuntu:jammy AS compress
RUN apt-get update && \
    apt-get install -y --no-install-recommends upx-ucl && \
    rm -rf /var/lib/apt/lists/*
COPY --from=build /tmp/App /app/App
RUN upx --best --lzma /app/App

# -----------------------------------------------------    

# Uso de distroless, que é muito mais otimizado. O problema com o distroless é que é preciso adicionar as libs usadas pelo programa.
# Mas, no programa da calculadora, não tem nenhuma biblioteca adicional, então não precisei adicionar nada.
FROM gcr.io/distroless/cc-debian12:nonroot
WORKDIR /app
COPY --from=compress --chown=nonroot:nonroot /app/App /app/App

EXPOSE 8080
USER nonroot
# Como não há shell no Distroless, usa-se o formato JSON para o ENTRYPOINT.
ENTRYPOINT ["/app/App"]

# principal fonte: https://bell-sw.com/blog/how-to-reduce-the-size-of-docker-container-images/
# O swift não tem suporte para coisas como scratch, etc., pois não suporta musl, então não é possível chegar a valores de menos de 1MB como em rust.