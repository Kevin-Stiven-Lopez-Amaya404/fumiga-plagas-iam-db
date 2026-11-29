--liquibase formatted sql

--changeset fumiga:iam-002-user-admin
-- HU-ADM-002 sin proveedor de correo (ADR-006): el admin crea el usuario con una clave temporal y el usuario la cambia al entrar.
ALTER TABLE iam.app_user ADD COLUMN must_change_password BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE iam.app_user ADD COLUMN last_login_at TIMESTAMPTZ;
--rollback ALTER TABLE iam.app_user DROP COLUMN last_login_at; ALTER TABLE iam.app_user DROP COLUMN must_change_password;
