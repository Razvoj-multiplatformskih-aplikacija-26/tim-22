CREATE TABLE accounts (
    id text PRIMARY KEY,
    email text UNIQUE NOT NULL,
    role text NOT NULL CHECK (role IN ('customer', 'staff')),
    salt bytea NOT NULL,
    password_hash bytea NOT NULL
);

CREATE TABLE sessions (
    token_hash text PRIMARY KEY,
    user_id text NOT NULL REFERENCES accounts(id),
    expires_at timestamptz NOT NULL
);

CREATE TABLE listings (
    id text PRIMARY KEY,
    position bigint GENERATED ALWAYS AS IDENTITY UNIQUE,
    data jsonb NOT NULL
);

CREATE TABLE favorites (
    user_id text NOT NULL REFERENCES accounts(id),
    listing_id text NOT NULL REFERENCES listings(id),
    PRIMARY KEY (user_id, listing_id)
);

CREATE SEQUENCE listing_number;
