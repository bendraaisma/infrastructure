FROM amazon/aws-cli:2.43.5

RUN mkdir -p /home/importer && chown 10001:10001 /home/importer

ENV HOME=/home/importer

COPY development/docker/services/garage/import-images.sh /import-images.sh
COPY development/docker/data /images

USER 10001:10001

ENTRYPOINT ["/bin/sh", "/import-images.sh"]
