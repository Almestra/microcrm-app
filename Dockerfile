FROM node:22.24.0-alpine3.24@sha256:c61d3350ca158f233d0089b94230c2225bbad04cf25d7c7b9f7dd1a113ff8a75 AS front-build

WORKDIR /src

COPY front/package.json front/package-lock.json ./

RUN npm ci

COPY front/angular.json front/tsconfig.json front/tsconfig.app.json ./
COPY front/src ./src

RUN npm run build

FROM eclipse-temurin:21.0.13.1_2-jdk-alpine-3.24@sha256:c07bb82e004a166b5d3d63b84ad70e2e822f228505e2e0c0b8dfdc2890d22f13 AS back-build

WORKDIR /src

COPY back/gradlew back/build.gradle back/settings.gradle ./
COPY back/gradle ./gradle

RUN ./gradlew --no-daemon dependencies

COPY back/src ./src

RUN ./gradlew --no-daemon bootJar

FROM caddy:2.11.9-alpine@sha256:003a97808e781aa9f7e75cc2f43d34d461099031faf5e20faefb9f61126836f0 AS front

RUN addgroup -S -g 10002 caddy && adduser -S -u 10002 -G caddy caddy

RUN mkdir /logs && chown caddy:caddy /logs

COPY --from=front-build /src/dist/microcrm/browser /app/front
COPY misc/docker/Caddyfile /etc/caddy/Caddyfile

USER caddy:caddy

EXPOSE 80
EXPOSE 443

FROM eclipse-temurin:21.0.13.1_2-jre-alpine-3.24@sha256:5d7689f47d670aca766b9503a70bccc2d73b4eb9221ae8f714ae958313c4ce70 AS back

RUN addgroup -S -g 10001 spring && adduser -S -u 10001 -G spring spring

RUN mkdir /logs && chown spring:spring /logs

COPY --from=back-build /src/build/libs/microcrm.jar /app/back/microcrm.jar

USER spring:spring

WORKDIR /app

EXPOSE 8080

CMD ["java", "-jar", "/app/back/microcrm.jar"]
