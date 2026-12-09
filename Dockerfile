FROM ubuntu:24.04
WORKDIR /app
RUN apt-get update && apt-get install -y \
    bash \
    python3 \
    procps \
    util-linux \
    coreutils \
    gawk \
    grep \
    sed \
    findutils \
    && rm -rf /var/lib/apt/lists/*

COPY main.sh .
COPY cpu.py .
COPY linux.sh .

RUN chmod +x main.sh linux.sh
ENTRYPOINT ["bash", "main.sh"]
cmd ["/app"]
