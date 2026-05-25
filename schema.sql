-- ==========================================
-- Banking Transaction System - Schema
-- Oracle Database 21c
-- ==========================================

-- Create ACCOUNTS table
CREATE TABLE accounts (
    account_id NUMBER PRIMARY KEY,
    customer_name VARCHAR2(100) NOT NULL,
    balance NUMBER(12,2) DEFAULT 0 CHECK (balance >= 0),
    created_at DATE DEFAULT SYSDATE
);

-- Create TRANSACTIONS table
CREATE TABLE transactions (
    txn_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    from_account NUMBER,
    to_account NUMBER,
    amount NUMBER(12,2) NOT NULL,
    txn_type VARCHAR2(20),
    txn_status VARCHAR2(20),
    environment VARCHAR2(10),
    txn_time DATE DEFAULT SYSDATE
);

-- Create TRANSACTION_LOGS table
CREATE TABLE transaction_logs (
    log_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    log_message VARCHAR2(255),
    log_time DATE DEFAULT SYSDATE
);

-- Create TXN_METRICS table
CREATE TABLE txn_metrics (
    metric_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    total_txn NUMBER,
    success_txn NUMBER,
    failed_txn NUMBER,
    total_amount NUMBER,
    avg_execution_ms NUMBER,
    environment VARCHAR2(10),
    created_at DATE DEFAULT SYSDATE
);

-- Add indexes for performance
CREATE INDEX idx_txn_status ON transactions(txn_status);
CREATE INDEX idx_txn_type ON transactions(txn_type);
CREATE INDEX idx_txn_time ON transactions(txn_time);
CREATE INDEX idx_account_id ON accounts(account_id);

-- Commit all changes
COMMIT;

-- Verification
SELECT table_name FROM user_tables;
