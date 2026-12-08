# Pixi 0.84.2 base image pinned by immutable digest.
FROM ghcr.io/prefix-dev/pixi:0.84.2@sha256:8201f134655a8261f382ee565ddf1498e5f215887bb14e812e1f47c09f4f7196
WORKDIR /project
COPY . .
RUN test -f pixi.lock && pixi install --locked
ENV PATH="/project/.pixi/envs/default/bin:${PATH}"
ENTRYPOINT ["pixi", "run", "--locked", "reproduce"]
