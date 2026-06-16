-- WP0.2: agent DB zaten POSTGRES_DB ile yaratıldı; sandbox DB'yi de aç.
-- WP1.1'de sentetik Finans/Cari verisi sandbox'a seed edilecek.
CREATE DATABASE sandbox;
\connect sandbox
CREATE EXTENSION IF NOT EXISTS vector;
\connect agent
CREATE EXTENSION IF NOT EXISTS vector;
