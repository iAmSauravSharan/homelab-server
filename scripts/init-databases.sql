-- =============================================================================
-- Initialize Multiple Databases
-- =============================================================================
-- This script runs on first PostgreSQL container start
-- Add additional databases here as needed
-- =============================================================================

-- Create Gitea database and user
-- Note: Password is set via GITEA_DB_PASSWORD environment variable in docker-compose
-- This is a fallback that should be changed immediately
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = 'gitea') THEN
        CREATE USER gitea WITH ENCRYPTED PASSWORD 'CHANGE_ME_IMMEDIATELY';
    END IF;
END
$$;
CREATE DATABASE gitea OWNER gitea;
GRANT ALL PRIVILEGES ON DATABASE gitea TO gitea;

-- Create Authelia database (if switching from SQLite)
-- CREATE DATABASE authelia;

-- Add more databases as needed:
-- CREATE DATABASE myapp;
