# Candidate base tag; resolve and pin digest before release.
FROM ghcr.io/prefix-dev/pixi:0.41.4
WORKDIR /project
COPY . .
RUN test -f pixi.lock && pixi install --locked
ENV PATH="/project/.pixi/envs/default/bin:${PATH}"
ENTRYPOINT ["pixi", "run", "--locked", "reproduce"]
