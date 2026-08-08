BEGIN;

-- No reference rows are required by the initial design.
-- Canonical business statuses are enforced consistently with constrained varchar
-- checks in 003_constraints.sql. Actor identities, failure reason categories,
-- operation scopes, and provider codes are governed outside shared business
-- tables and must not be seeded speculatively.
--
-- This intentionally empty, executable migration prevents demo Customer, Order,
-- Courier, Payment, credential, or provider data from entering the baseline.

COMMIT;
