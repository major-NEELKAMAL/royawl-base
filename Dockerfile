FROM eclipse-temurin:21-jdk

LABEL com.aryanlab.protected="true"

ENV DEBIAN_FRONTEND=noninteractive

# Base for royawljob only: mysqldump for the database backups. royawl-api
# builds FROM eclipse-temurin directly and installs ffmpeg itself.
RUN apt-get update && apt-get install -y --no-install-recommends \
    mysql-client \
    && rm -rf /var/lib/apt/lists/* \
    && mysqldump --version
