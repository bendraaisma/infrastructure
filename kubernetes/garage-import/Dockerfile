FROM amazon/aws-cli:2.43.5

COPY development/docker/services/garage/import-images.sh /import-images.sh
COPY development/docker/data /images

ENTRYPOINT ["/bin/sh", "/import-images.sh"]
