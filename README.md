# Bank - Local Environment (env_bank)

Hay **dos** archivos Compose:

| Archivo | Uso |
|--------|-----|
| **`docker-compose.yml`** | Solo **PostgreSQL, RabbitMQ y LocalStack**. Para desarrollo **local**: corres los microservicios en el IDE/host y apuntas a `localhost`. Luego cargas secretos con `secrets/install.sh` (JSON con `localhost`). |
| **`docker-compose.apps.yml`** | Mismo stack de infra **más** **ms-customer** y **ms-account** en contenedores (perfil `docker`, secretos `secrets/docker/` con hostnames internos). |

**Dependencias:** PostgreSQL (`customer_db`, `transaction_db`), RabbitMQ, LocalStack (Secrets Manager) para los adapters JPA.

## Requisitos
- Docker Compose (`docker compose`) o Podman Compose (`podman-compose`)

## Desarrollo local (solo dependencias en Docker)

Desde `env_bank`:

```bash
cd env_bank
docker compose up -d
cd secrets && ./install.sh
```

Las apps **ms-customer** / **ms-account** las ejecutas fuera de Docker (puertos 8080 / 8081 libres en tu máquina).

## Stack con microservicios en contenedores

Desde `env_bank`:

```bash
docker compose -f docker-compose.apps.yml build
docker compose -f docker-compose.apps.yml up -d
```

La primera build compila cada microservicio con Gradle dentro de la imagen (puede tardar). `secrets-init` registra los JSON de `secrets/docker/` en LocalStack.

Desde la raíz del monorepo:

```bash
docker compose -f env_bank/docker-compose.apps.yml build
docker compose -f env_bank/docker-compose.apps.yml up -d
```

Con Podman (stack de apps):

```bash
cd env_bank
podman-compose -f docker-compose.apps.yml build
podman-compose -f docker-compose.apps.yml up -d
```

## Logs
```bash
cd env_bank
docker compose logs -f postgres
```

## Conectarse a las bases
```bash
podman exec -it bank-postgres psql -U postgres -d customer_db
podman exec -it bank-postgres psql -U postgres -d transaction_db
```

## Credenciales
- PostgreSQL user: `postgres`
- PostgreSQL password: `admin`
- RabbitMQ (por defecto): `guest/guest`
- Secrets Manager (LocalStack): `http://localhost:4566`

## Nota de puertos
Puertos habituales:
- PostgreSQL `5432`
- RabbitMQ `5672` y UI `15672`
- LocalStack `4566`
- **ms-customer** `8080` y **ms-account** `8081` solo si usas **`docker-compose.apps.yml`**

Si ya tienes instancias corriendo, ajusta los mapeos en el compose que uses.

## Si falló la primera inicialización de PostgreSQL
Los scripts en `postgres-scripts/` solo se ejecutan **la primera vez** que se crea el volumen de datos. Si un script falló a medias, el contenedor puede arrancar después pero **sin** las BDs/tablas esperadas.

Borra el volumen y vuelve a levantar:

```bash
cd env_bank
docker compose down -v
docker compose up -d
```

## Secrets Manager (LocalStack)

- **`docker-compose.yml` + apps en el host:** tras `docker compose up -d`, ejecuta `cd env_bank/secrets && ./install.sh` (secretos con `localhost`).
- **`docker-compose.apps.yml`:** el servicio `secrets-init` carga `secrets/docker/*.json` (hosts `postgres`, `rabbitmq`); no uses `install.sh` salvo que quieras rellenar LocalStack a mano.

Genera el adapter JPA en cada microservicio con `--secret=true` y valida el `secret name` esperado en el código generado (en caso de que difiera, ajusta el nombre en `install.sh`).

