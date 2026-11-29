--liquibase formatted sql

-- Datos semilla de DESARROLLO (docs/06-data/data-model.md). Solo corre con --contexts=dev.
-- Clave de prueba de los 3 usuarios: FumigaDev2026!  (solo desarrollo, nunca en produccion)
-- Los UUID de cliente y tecnico son fijos para que R1 (customers, operations) los reutilice.

--changeset fumiga:iam-900-seed-dev context:dev
INSERT INTO iam.app_user (email, password_hash, full_name, role, status, customer_id, technician_id) VALUES
  ('juan.ramirez@fumigaplagas.co',     crypt('FumigaDev2026!', gen_salt('bf', 10)), 'Juan Ramirez',    'admin',      'active', NULL, NULL),
  ('roberto.mendoza@fumigaplagas.co',  crypt('FumigaDev2026!', gen_salt('bf', 10)), 'Roberto Mendoza', 'technician', 'active', NULL, '00000000-0000-0000-0000-000000000402'),
  ('carlos.mendoza@empresaejemplo.co', crypt('FumigaDev2026!', gen_salt('bf', 10)), 'Carlos Mendoza',  'customer',   'active', '00000000-0000-0000-0000-00000000c001', NULL);
--rollback DELETE FROM iam.app_user WHERE email IN ('juan.ramirez@fumigaplagas.co','roberto.mendoza@fumigaplagas.co','carlos.mendoza@empresaejemplo.co');
