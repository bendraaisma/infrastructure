# Showcase Infrastructure

Local Docker Compose configuration for the Showcase product catalogue. It runs PostgreSQL, Garage object storage for product images, the Angular storefront, and seven backend API services.

## Run the stack

Requires Docker with the Compose plugin. From the Showcase repository root:

```bash
docker compose -f infrastructure/development/docker/docker-compose.yml up --build
```

Compose builds and starts the services. The `garage-import` service also syncs images from `infrastructure/development/docker/data` to the Garage bucket.

| Service | URL |
| --- | --- |
| Angular storefront | <http://localhost:4200> |
| Spring Boot API | <http://localhost:8080/api/products> |
| Quarkus API | <http://localhost:8081/api/products> |
| Micronaut API | <http://localhost:8082/api/products> |
| Django API | <http://localhost:8083/api/products> |
| FastAPI | <http://localhost:8084/api/products> |
| ASP.NET Core API | <http://localhost:8085/api/products> |
| NestJS API | <http://localhost:8086/api/products> |
| Garage-hosted images | <http://showcase-images.web.garage.localhost:3902/> |

If the Garage image hostname does not resolve, add `127.0.0.1 showcase-images.web.garage.localhost` to your hosts file.

Stop the stack with:

```bash
docker compose -f infrastructure/development/docker/docker-compose.yml down
```

PostgreSQL and Garage data persist in named volumes. `docker compose down -v` also deletes that data. The default database password and Garage credentials are local development placeholders; do not use them in production or expose this stack to an untrusted network.

## Kubernetes deployments

The frontend GitLab Auto DevOps pipeline uses the `showcase` Kubernetes agent configured in `.gitlab/agents/showcase/config.yaml`. The `staging` environment deploys to the `staging-showcase` namespace and is exposed at `staging.showcase.draaisma.tech`. Production deploys to the `showcase` namespace at `showcase.draaisma.tech`; with staging enabled, the production deployment is manual. Ensure the GitLab agent's Kubernetes identity can create namespaces and manage the application resources in both namespaces. Point the two DNS records at the cluster ingress address.
