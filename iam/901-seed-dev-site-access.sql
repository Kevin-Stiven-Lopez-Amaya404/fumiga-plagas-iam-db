--liquibase formatted sql

-- RN-IAM-02: Carlos Mendoza (cliente Empresa Ejemplo) ve Bodega 42 y Sede Norte. Solo --contexts=dev.

--changeset fumiga:iam-901-seed-dev-site-access context:dev
INSERT INTO iam.user_site_access (user_id, site_id)
SELECT u.id, s.site_id
FROM iam.app_user u
CROSS JOIN (VALUES ('00000000-0000-0000-0000-000000005101'::uuid), ('00000000-0000-0000-0000-000000005102'::uuid)) AS s(site_id)
WHERE u.email = 'carlos.mendoza@empresaejemplo.co';
--rollback DELETE FROM iam.user_site_access;
