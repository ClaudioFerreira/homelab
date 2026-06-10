-- Create databases if they don't exist
SELECT 'CREATE DATABASE evolution'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'evolution')\gexec

SELECT 'CREATE DATABASE n8n'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'n8n')\gexec

-- Grant privileges
GRANT ALL PRIVILEGES ON DATABASE evolution TO evolution;
GRANT ALL PRIVILEGES ON DATABASE n8n TO evolution;
