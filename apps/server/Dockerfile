FROM dart:3.12 AS build
WORKDIR /src
COPY packages/domain packages/domain
COPY packages/api packages/api
COPY packages/api_mapping packages/api_mapping
COPY apps/server apps/server
RUN printf 'name: automatch_backend\nenvironment:\n  sdk: ">=3.12.0 <4.0.0"\nworkspace:\n  - packages/domain\n  - packages/api\n  - packages/api_mapping\n  - apps/server\n' > pubspec.yaml \
    && dart pub get
RUN dart compile exe apps/server/bin/server.dart -o /tmp/automatch-server

FROM debian:bookworm-slim
COPY --from=build /tmp/automatch-server /usr/local/bin/automatch-server
USER 65534:65534
EXPOSE 8080
CMD ["automatch-server"]
