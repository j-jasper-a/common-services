# Pathao Enterprise local services

From this directory, start the services for the adjacent Engine checkout at
`../pathao/engine`. This requires Docker Compose v2 and Ruby.
Place an approved local development backup at
`backup-pathao-enterprise-local-latest.sql` before starting the stack. The
backup is kept outside Git.

```sh
ruby scripts/engine-compose.rb up -d --build --wait
docker compose ps
docker compose logs postgres
```

The wrapper reads the three database passwords from Engine's local
`config.yml` and passes them to Compose through the environment. Each database
uses a login with the same name. All three are available at `127.0.0.1:5432`.

| Database | Initial contents |
| --- | --- |
| `commerce` | Local backup, archived product-draft migration, and `pg_cron` |
| `commerce_chat` | Engine's chat schema without chat data |
| `commerce_auxiliary` | Engine's auxiliary schema without auxiliary data |

The new `common-services_engine_postgres_data` volume initializes once. The
previous `common-services_pathao_enterprise_postgres_data` volume is preserved
and is not mounted by this stack. Subsequent starts reuse the new volume.
Changing passwords in Engine's configuration after initialization also requires
updating the corresponding PostgreSQL roles.

Consul runs in development mode on `127.0.0.1:8500`. Engine's `make build-run`
uploads its configuration before starting the server. Redis uses port 6379,
RabbitMQ uses 5672 (management UI on 15672), and Elasticsearch uses 9200.

Engine's startup migrations are disabled in the local config. Check migration
status from the Engine directory with
`go run ./cmd/migrate/main.go -database all -command status`.
