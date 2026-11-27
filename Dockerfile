FROM maven:3.9-eclipse-temurin-11 AS build
ARG BASE_URL=http://2.25.136.185:8080
ARG HASH_SECRET=changeme-secret
ARG JWT_SECRET=changeme-jwt-secret

RUN apt-get update && apt-get install -y --no-install-recommends git \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src
RUN git clone --depth 1 https://github.com/h-mdm/hmdm-server.git .

RUN cp server/build.properties.example server/build.properties && \
    sed -i \
      -e "s|jdbc.url=.*|jdbc.url=jdbc:postgresql://postgres:5432/hmdm|" \
      -e "s|jdbc.username=.*|jdbc.username=hmdm|" \
      -e "s|jdbc.password=.*|jdbc.password=hmdm|" \
      -e "s|base.directory=.*|base.directory=/home/launcher|" \
      -e "s|files.directory=.*|files.directory=/home/launcher/files|" \
      -e "s|base.url=.*|base.url=${BASE_URL}|" \
      -e "s|plugins.files.directory=.*|plugins.files.directory=/home/launcher/plugins|" \
      -e "s|hash.secret=.*|hash.secret=${HASH_SECRET}|" \
      -e "s|jwt.secretkey=.*|jwt.secretkey=${JWT_SECRET}|" \
      server/build.properties

RUN mvn -q -DskipTests install

FROM tomcat:9.0-jdk11-temurin
RUN apt-get update \
    && apt-get install -y --no-install-recommends aapt \
    && rm -rf /var/lib/apt/lists/*

RUN rm -rf /usr/local/tomcat/webapps/ROOT
COPY --from=build /src/server/target/*.war /usr/local/tomcat/webapps/ROOT.war

RUN mkdir -p /home/launcher/files /home/launcher/plugins
EXPOSE 8080
