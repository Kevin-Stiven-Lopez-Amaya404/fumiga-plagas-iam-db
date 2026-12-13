--liquibase formatted sql

-- DCL (2026-12-13): el servicio iam se conecta con su propio rol, iam_app, que solo puede leer y escribir datos
-- de su esquema. No crea ni cambia tablas (eso lo hace Liquibase con el usuario dueno) ni ve los otros esquemas.
-- La clave del rol NO va aqui: la pone infra (deploy/db-roles.sh) desde el .env del servidor.

--changeset fumiga:iam-100-app-role splitStatements:false
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'iam_app') THEN
        CREATE ROLE iam_app NOLOGIN;
    END IF;
    EXECUTE format('GRANT CONNECT ON DATABASE %I TO iam_app', current_database());
END
$$;
--rollback DROP OWNED BY iam_app; DROP ROLE IF EXISTS iam_app;

--changeset fumiga:iam-100-app-grants runOnChange:true
GRANT USAGE ON SCHEMA iam TO iam_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA iam TO iam_app;
GRANT USAGE, SELECT, UPDATE ON ALL SEQUENCES IN SCHEMA iam TO iam_app;
-- Las tablas y secuencias que Liquibase cree despues en este esquema quedan con los mismos permisos.
ALTER DEFAULT PRIVILEGES IN SCHEMA iam GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO iam_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA iam GRANT USAGE, SELECT, UPDATE ON SEQUENCES TO iam_app;
--rollback REVOKE ALL ON ALL TABLES IN SCHEMA iam FROM iam_app; REVOKE ALL ON ALL SEQUENCES IN SCHEMA iam FROM iam_app; REVOKE USAGE ON SCHEMA iam FROM iam_app;
