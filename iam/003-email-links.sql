--liquibase formatted sql

--changeset fumiga:iam-003-email-links
-- RN-IAM-04 con correo: un enlace de un solo uso sirve para activar la cuenta (invite) o para restablecer la clave (reset).
ALTER TABLE iam.invitation ADD COLUMN purpose VARCHAR(10) NOT NULL DEFAULT 'invite' CHECK (purpose IN ('invite', 'reset'));
ALTER TABLE iam.invitation ADD COLUMN created_at TIMESTAMPTZ NOT NULL DEFAULT now();
CREATE INDEX invitation_user_idx ON iam.invitation (user_id, purpose);

-- ADR-005: iam publica iam.user.invited e iam.password.reset-requested (los envia notifications-service).
CREATE TABLE iam.outbox (
    id            UUID PRIMARY KEY,
    type          VARCHAR(100) NOT NULL,
    version       INT NOT NULL DEFAULT 1,
    payload       JSONB NOT NULL,
    occurred_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    published_at  TIMESTAMPTZ
);
--rollback DROP TABLE iam.outbox; DROP INDEX iam.invitation_user_idx; ALTER TABLE iam.invitation DROP COLUMN created_at; ALTER TABLE iam.invitation DROP COLUMN purpose;
