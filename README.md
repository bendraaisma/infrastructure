# Showcase Infrastructure

Local Docker Compose configuration for the Showcase product catalogue. It runs PostgreSQL, Garage object storage for product images, the Angular storefront, an Android debug APK download service, and seven backend API services.

## Run the stack

Requires Docker with the Compose plugin. From the Showcase repository root:

```bash
docker compose -f infrastructure/development/docker/docker-compose.yml up --build
```

Compose builds and starts the services. The `garage-import` service also syncs images from `infrastructure/development/docker/data` to the Garage bucket.

For backend-only local development, PostgreSQL is sufficient; backend APIs do not use Garage. The Angular app needs Garage and the imported image files to display product images. See the [Showcase README](../README.md) for the full-stack command and image-host troubleshooting.

| Service | URL |
| --- | --- |
| Angular storefront | <http://localhost:4200> |
| Android debug APK through Angular | <http://localhost:4200/download/showcase-debug.apk> |
| Spring Boot API | <http://localhost:8080/api/products> |
| Quarkus API | <http://localhost:8081/api/products> |
| Micronaut API | <http://localhost:8082/api/products> |
| Django API | <http://localhost:8083/api/products> |
| FastAPI | <http://localhost:8084/api/products> |
| ASP.NET Core API | <http://localhost:8085/api/products> |
| NestJS API | <http://localhost:8086/api/products> |
| Garage-hosted images | <http://showcase-images.web.garage.localhost:3902/> |

If the Garage image hostname does not resolve, add `127.0.0.1 showcase-images.web.garage.localhost` to your hosts file.

The APK image build downloads the Android SDK and Gradle dependencies and can take longer than the other services. It is a debug build; see the [Ionic README](../mobile/ionic/README.md#docker-debug-apk-download) for signing and deployment limitations.

Stop the stack with:

```bash
docker compose -f infrastructure/development/docker/docker-compose.yml down
```

PostgreSQL and Garage data persist in named volumes. `docker compose down -v` also deletes that data. The default database password and Garage credentials are local development placeholders; do not use them in production or expose this stack to an untrusted network.

## Kubernetes deployment

On the default branch, the infrastructure GitLab pipeline deploys PostgreSQL and Garage automatically to `staging-showcase`; `production_infrastructure` is a manual promotion to `showcase` and waits for staging. Each namespace has a 10 GiB persistent volume claim for PostgreSQL and one for Garage, using the cluster's default StorageClass. PostgreSQL creates the per-application schemas from the Compose initialization script. Garage is available internally as `showcase-garage.<namespace>.svc.cluster.local` on port `3900` (S3) and `3902` (web); the pipeline imports `development/docker/data` into the `showcase-images` bucket.

The Kubernetes Garage importer image runs as UID/GID `10001` with a writable home directory for AWS CLI configuration. The local Compose importer uses the upstream AWS CLI image separately.

The backend pipeline consumes the `showcase-postgres` Secret and connects to the `postgres` Service on port `5432`. Deploy the infrastructure pipeline before deploying backend applications. Backend APIs are exposed internally as `ClusterIP` Services and have no Ingress. The frontend pipeline uses those Services for API requests and the Garage web Service for product images; deploy infrastructure before the frontend in each environment as well.

Enable the infrastructure project's GitLab Container Registry for the Garage importer image. This image's build still pushes to `CI_REGISTRY_IMAGE` through the public registry address. `APP_DB_NAME` and `APP_DB_USER` default to `showcase`; override them with ordinary environment-scoped variables only if needed. Configure these masked, protected CI variables separately with environment scopes `staging` and `production`: `APP_DB_PASSWORD`, `DJANGO_SECRET_KEY`, `GARAGE_ACCESS_KEY_ID`, `GARAGE_SECRET_ACCESS_KEY`, `GARAGE_RPC_SECRET`, and `GARAGE_ADMIN_TOKEN`. Use a URL-safe database password containing only letters, digits, underscores, and hyphens; `DJANGO_SECRET_KEY` must be at least 50 URL-safe characters, the RPC secret exactly 64 hexadecimal characters, and the admin token at least 32 URL-safe characters. Use different credentials for staging and production. Keep the default branch protected, and provision both namespaces and the default StorageClass before running deployments.

To enable the Spring Boot Product Assistant, add `GROQ_API_KEY` under the **infrastructure project's** GitLab **Settings > CI/CD > Variables** as a masked, protected variable of type **Variable**, with scope `staging` or `production`. Configure it separately for each desired environment, and run the matching infrastructure deployment from a protected branch. These scopes are environment names, not Kubernetes namespace names. Do not print the value in job logs or commit it to the repository.

The `staging_infrastructure` and `production_infrastructure` jobs write the value to `showcase-application-secrets` in their respective namespaces. The key is optional: if it is missing from a job, that job writes an empty value and the assistant remains unavailable, even if the Secret previously contained a key. Changing a GitLab variable does not update an existing Secret; rerun the corresponding infrastructure deployment with all required variables available. Push pipelines are path-gated by the rules in `.gitlab-ci.yml`. After updating the Secret, restart the existing Spring Boot deployment to load the new environment variable:

```bash
kubectl rollout restart deployment/springboot -n staging-showcase
# For production, when applicable:
kubectl rollout restart deployment/springboot -n showcase
```

The PostgreSQL initialization script only runs when its persistent volume is first created. Changing `APP_DB_PASSWORD` in GitLab does not rotate the password of an existing PostgreSQL role; coordinate password changes with a database `ALTER ROLE` and redeploy the backend services. PVCs are retained when workloads are updated, so removing a StatefulSet does not intentionally delete database or Garage data.

The `showcase` Kubernetes agent is configured in `.gitlab/agents/showcase/config.yaml`; its CI access includes the infrastructure, frontend, backend, and mobile projects. Ensure its Kubernetes identity can read the namespaces and manage ConfigMaps, Secrets, Services, Deployments, StatefulSets, and Jobs in both namespaces. Point `staging-showcase.draaisma.tech` and `showcase.draaisma.tech` at the cluster ingress address.

## SonarQube analysis

The pipeline analyzes supported repository files as `${CI_PROJECT_PATH_SLUG}` on the default branch when infrastructure or the CI configuration changes. Analysis is non-blocking and does not wait for the quality gate. Community Build does not analyze other branches or merge requests. Infrastructure-as-code support depends on file type; Kubernetes manifests embedded in CI shell scripts are not analyzed as standalone manifests.

Configure `SONAR_HOST_URL` and a masked, protected `SONAR_TOKEN` in GitLab CI/CD variables, available to the default branch. The token must have permission to analyze the project and, if it does not already exist, to create it. The runner must reach SonarQube.
