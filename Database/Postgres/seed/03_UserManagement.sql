-- Seed: UserManagement (ASP.NET Core Identity)
-- Identity-rollerne og én testbruger pr. rolle. KUN til lokal udvikling.
--
--   E-mail             Rolle               Password
--   admin@btb.test     Admin               Test1234!
--   creator@btb.test   Content creator     Test1234!
--   qc@btb.test        Quality controller  Test1234!
--
-- PasswordHash er genereret med Identitys PasswordHasher (V3-format) for "Test1234!".
-- Rollenavnene skal matche [Authorize(Roles = ...)] og PostgresRoleService præcist.

BEGIN;

INSERT INTO "AspNetRoles" ("Id", "Name", "NormalizedName", "ConcurrencyStamp")
SELECT md5('identityrole:' || name)::uuid, name, upper(name), md5('identityrole-stamp:' || name)::uuid::text
FROM (VALUES ('Admin'), ('Content creator'), ('Quality controller')) AS r (name);

INSERT INTO "AspNetUsers" (
    "Id", "UserName", "NormalizedUserName", "Email", "NormalizedEmail", "EmailConfirmed",
    "PasswordHash", "SecurityStamp", "ConcurrencyStamp",
    "PhoneNumber", "PhoneNumberConfirmed", "TwoFactorEnabled", "LockoutEnd", "LockoutEnabled", "AccessFailedCount")
SELECT md5('user:' || username)::uuid,
       username, upper(username),
       email, upper(email), true,
       'AQAAAAIAAYagAAAAEHEMzpeUzPtoZ2lHonYvv7xWGAKD9+q+J7eZ9hGS5iqqE7M89SzofKoPPJLRfyBysw==',
       upper(md5('user-security:' || username)),
       md5('user-concurrency:' || username)::uuid::text,
       NULL, false, false, NULL, true, 0
FROM (VALUES
    ('admin',   'admin@btb.test'),
    ('creator', 'creator@btb.test'),
    ('qc',      'qc@btb.test')
) AS u (username, email);

INSERT INTO "AspNetUserRoles" ("UserId", "RoleId")
SELECT md5('user:' || username)::uuid, md5('identityrole:' || role)::uuid
FROM (VALUES
    ('admin',   'Admin'),
    ('creator', 'Content creator'),
    ('qc',      'Quality controller')
) AS ur (username, role);

COMMIT;
