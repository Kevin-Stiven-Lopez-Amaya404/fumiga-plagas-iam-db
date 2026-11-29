# fumiga-plagas-iam-db

Migraciones **Liquibase** del esquema `iam` de PostgreSQL. Dueño: [`fumiga-plagas-iam-service`](https://github.com/Kevin-Stiven-Lopez-Amaya404/fumiga-plagas-iam-service) (ADR-004). Ningún otro servicio lee ni escribe este esquema.

- `changelog-master.yaml`: lista ordenada de cambios.
- `iam/0xx-*.sql`: estructura (corre en todos los entornos).
- `iam/9xx-seed-dev*.sql`: datos de prueba, solo con `--contexts=dev`.

Reglas: un changeset aplicado **no se edita**; se agrega uno nuevo. Cada changeset lleva su `--rollback`.

Se ejecuta desde [`fumiga-plagas-infra`](https://github.com/Kevin-Stiven-Lopez-Amaya404/fumiga-plagas-infra): `docker compose run --rm liquibase-iam`.
