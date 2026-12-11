FROM eclipse-temurin:21-jdk

LABEL com.aryanlab.protected="true"

ENV DEBIAN_FRONTEND=noninteractive

# Shared base for royawl-api and royawljob, so service builds only copy the jar:
#   mysql-client  mysqldump for royawljob's database backups
#   ffmpeg        ffprobe/ffmpeg for video aspect ratio, thumbnails and
#                 moderation frames (VideoUtils in royawl-common-services)
# Installed here once; rebuilt only when this repo changes (that build pulls the
# latest eclipse-temurin:21-jdk).
RUN apt-get update && apt-get install -y --no-install-recommends \
    mysql-client \
    ffmpeg \
    && rm -rf /var/lib/apt/lists/* \
    && mysqldump --version \
    && ffprobe -version | head -n 1
