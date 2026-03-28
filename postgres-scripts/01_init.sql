CREATE DATABASE customer_db;
CREATE DATABASE transaction_db;

\c customer_db

CREATE TABLE person (
    id BIGSERIAL PRIMARY KEY,
    identification VARCHAR(20) UNIQUE NOT NULL,
    name VARCHAR(100) NOT NULL,
    gender VARCHAR(20),
    age INT,
    address VARCHAR(255),
    phone VARCHAR(20)
);

CREATE TABLE client (
    id BIGSERIAL PRIMARY KEY,
    person_id BIGINT UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    status BOOLEAN DEFAULT TRUE,
    CONSTRAINT fk_person FOREIGN KEY (person_id) REFERENCES person(id) ON DELETE CASCADE
);

\c transaction_db

CREATE TABLE account (
    id BIGSERIAL PRIMARY KEY,
    account_number VARCHAR(20) UNIQUE NOT NULL,
    account_type VARCHAR(20) NOT NULL,
    initial_balance DECIMAL(15,2) NOT NULL,
    status BOOLEAN DEFAULT TRUE,
    client_id BIGINT NOT NULL,
    identification VARCHAR(20) NOT NULL,
    client_name VARCHAR(100) NOT NULL
);

CREATE TABLE movement (
    id BIGSERIAL PRIMARY KEY,
    account_id BIGINT NOT NULL,
    date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    movement_type VARCHAR(50) NOT NULL,
    value DECIMAL(15,2) NOT NULL,
    balance DECIMAL(15,2) NOT NULL,
    CONSTRAINT fk_account FOREIGN KEY (account_id) REFERENCES account(id) ON DELETE CASCADE
);

CREATE INDEX idx_movement_date ON movement(date);
CREATE INDEX idx_account_client ON account(client_id);

