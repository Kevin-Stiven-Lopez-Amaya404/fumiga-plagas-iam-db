--liquibase formatted sql

--changeset fumiga:iam-001-schema
CREATE SCHEMA IF NOT EXISTS iam;
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE iam.app_user (
    id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email          VARCHAR(254) NOT NULL UNIQUE CHECK (email = lower(email)),
    password_hash  VARCHAR(100),
    full_name      VARCHAR(150) NOT NULL,
    role           VARCHAR(20)  NOT NULL CHECK (role IN ('admin', 'technician', 'customer')),
    status         VARCHAR(20)  NOT NULL DEFAULT 'invited' CHECK (status IN ('invited', 'active', 'inactive')),
    customer_id    UUID,  -- id en customers (sin FK entre esquemas, ADR-001)
    technician_id  UUID,  -- id en operations
    created_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT customer_user_has_customer CHECK (role <> 'customer' OR customer_id IS NOT NULL),
    CONSTRAINT active_user_has_password CHECK (status <> 'active' OR password_hash IS NOT NULL)
);

-- RN-IAM-02: sedes que puede ver un usuario cliente
CREATE TABLE iam.user_site_access (
    user_id UUID NOT NULL REFERENCES iam.app_user (id) ON DELETE CASCADE,
    site_id UUID NOT NULL,
    PRIMARY KEY (user_id, site_id)
);

-- RN-IAM-04: alta por invitacion
CREATE TABLE iam.invitation (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id     UUID NOT NULL REFERENCES iam.app_user (id) ON DELETE CASCADE,
    token_hash  VARCHAR(100) NOT NULL UNIQUE,
    expires_at  TIMESTAMPTZ NOT NULL,
    accepted_at TIMESTAMPTZ
);

CREATE TABLE iam.refresh_token (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id     UUID NOT NULL REFERENCES iam.app_user (id) ON DELETE CASCADE,
    token_hash  VARCHAR(100) NOT NULL UNIQUE,
    expires_at  TIMESTAMPTZ NOT NULL,
    revoked_at  TIMESTAMPTZ
);
--rollback DROP SCHEMA iam CASCADE;
