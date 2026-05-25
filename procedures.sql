-- ==========================================
-- Banking Transaction System - Procedures
-- Core PL/SQL Logic
-- ==========================================

CREATE OR REPLACE PROCEDURE process_transaction(
    p_xml IN XMLTYPE,
    p_environment IN VARCHAR2
)
AS
    v_type VARCHAR2(20);
    v_account NUMBER;
    v_from_account NUMBER;
    v_to_account NUMBER;
    v_amount NUMBER(12,2);
    v_balance NUMBER(12,2);
    v_status VARCHAR2(20) := 'SUCCESS';
    v_msg VARCHAR2(255) := 'Transaction processed successfully';
    v_execution_time NUMBER;
    
BEGIN
    -- Extract transaction type first
    SELECT EXTRACTVALUE(p_xml, '/transaction/type')
    INTO v_type
    FROM dual;
    
    -- Process based on transaction type
    IF v_type = 'DEPOSIT' THEN
        SELECT EXTRACTVALUE(p_xml, '/transaction/account'),
               EXTRACTVALUE(p_xml, '/transaction/amount')
        INTO v_account, v_amount
        FROM dual;
        
        -- Update account balance
        UPDATE accounts
        SET balance = balance + v_amount
        WHERE account_id = v_account;
        
        IF SQL%ROWCOUNT = 0 THEN
            v_status := 'FAILED';
            v_msg := 'Account not found: ' || v_account;
            ROLLBACK;
        ELSE
            v_msg := 'Deposit of ' || v_amount || ' completed';
        END IF;
        
    ELSIF v_type = 'WITHDRAW' THEN
        SELECT EXTRACTVALUE(p_xml, '/transaction/account'),
               EXTRACTVALUE(p_xml, '/transaction/amount')
        INTO v_account, v_amount
        FROM dual;
        
        -- Check balance before withdrawal
        SELECT balance INTO v_balance FROM accounts WHERE account_id = v_account;
        
        IF v_balance < v_amount THEN
            v_status := 'FAILED';
            v_msg := 'Insufficient balance. Available: ' || v_balance;
            ROLLBACK;
        ELSE
            UPDATE accounts
            SET balance = balance - v_amount
            WHERE account_id = v_account;
            v_msg := 'Withdrawal of ' || v_amount || ' completed';
        END IF;
        
    ELSIF v_type = 'TRANSFER' THEN
        SELECT EXTRACTVALUE(p_xml, '/transaction/fromAccount'),
               EXTRACTVALUE(p_xml, '/transaction/toAccount'),
               EXTRACTVALUE(p_xml, '/transaction/amount')
        INTO v_from_account, v_to_account, v_amount
        FROM dual;
        
        -- Check sender balance
        SELECT balance INTO v_balance FROM accounts WHERE account_id = v_from_account;
        
        IF v_balance < v_amount THEN
            v_status := 'FAILED';
            v_msg := 'Insufficient balance in source account';
            ROLLBACK;
        ELSE
            -- Debit from sender
            UPDATE accounts
            SET balance = balance - v_amount
            WHERE account_id = v_from_account;
            
            -- Credit to receiver
            UPDATE accounts
            SET balance = balance + v_amount
            WHERE account_id = v_to_account;
            
            IF SQL%ROWCOUNT = 0 THEN
                v_status := 'FAILED';
                v_msg := 'Recipient account not found';
                ROLLBACK;
            ELSE
                v_msg := 'Transfer of ' || v_amount || ' from ' || v_from_account || ' to ' || v_to_account || ' completed';
            END IF;
        END IF;
    ELSE
        v_status := 'FAILED';
        v_msg := 'Unknown transaction type: ' || v_type;
    END IF;
    
    -- Log the transaction
    INSERT INTO transactions (from_account, to_account, amount, txn_type, txn_status, environment)
    VALUES (
        CASE WHEN v_type = 'DEPOSIT' THEN NULL ELSE v_from_account END,
        CASE WHEN v_type = 'DEPOSIT' THEN v_account ELSE v_to_account END,
        v_amount,
        v_type,
        v_status,
        p_environment
    );
    
    -- Log message
    INSERT INTO transaction_logs (log_message)
    VALUES (v_type || ' | ' || v_status || ' | ' || v_msg);
    
    COMMIT;
    
    -- Output result
    DBMS_OUTPUT.PUT_LINE('Status: ' || v_status);
    DBMS_OUTPUT.PUT_LINE('Message: ' || v_msg);
    
EXCEPTION
    WHEN OTHERS THEN
        v_status := 'FAILED';
        v_msg := 'Error: ' || SQLERRM;
        
        INSERT INTO transaction_logs (log_message)
        VALUES ('ERROR | ' || v_type || ' | ' || v_msg);
        
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error: ' || v_msg);
        RAISE;
        
END process_transaction;
/

-- Create procedure to insert sample data
CREATE OR REPLACE PROCEDURE init_sample_data
AS
BEGIN
    -- Clear existing data
    DELETE FROM transactions;
    DELETE FROM accounts;
    DELETE FROM transaction_logs;
    
    -- Insert sample accounts
    INSERT INTO accounts (account_id, customer_name, balance) VALUES (1001, 'Alice Johnson', 5000);
    INSERT INTO accounts (account_id, customer_name, balance) VALUES (2002, 'Bob Smith', 3000);
    INSERT INTO accounts (account_id, customer_name, balance) VALUES (3003, 'Charlie Brown', 7500);
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Sample data initialized');
    
END init_sample_data;
/

-- Create procedure to generate metrics
CREATE OR REPLACE PROCEDURE generate_metrics(p_environment VARCHAR2)
AS
    v_total_txn NUMBER;
    v_success_txn NUMBER;
    v_failed_txn NUMBER;
    v_total_amount NUMBER;
    v_avg_time NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_total_txn FROM transactions WHERE environment = p_environment;
    SELECT COUNT(*) INTO v_success_txn FROM transactions WHERE txn_status = 'SUCCESS' AND environment = p_environment;
    SELECT COUNT(*) INTO v_failed_txn FROM transactions WHERE txn_status = 'FAILED' AND environment = p_environment;
    SELECT COALESCE(SUM(amount), 0) INTO v_total_amount FROM transactions WHERE txn_status = 'SUCCESS' AND environment = p_environment;
    
    -- Insert metrics
    INSERT INTO txn_metrics (total_txn, success_txn, failed_txn, total_amount, environment)
    VALUES (v_total_txn, v_success_txn, v_failed_txn, v_total_amount, p_environment);
    
    COMMIT;
    
    DBMS_OUTPUT.PUT_LINE('Metrics generated for ' || p_environment);
    DBMS_OUTPUT.PUT_LINE('Total: ' || v_total_txn || ' | Success: ' || v_success_txn || ' | Failed: ' || v_failed_txn);
    
END generate_metrics;
/

-- Create procedure for reporting
CREATE OR REPLACE PROCEDURE show_transaction_report
AS
BEGIN
    DBMS_OUTPUT.PUT_LINE('========== TRANSACTION REPORT ==========');
    
    FOR rec IN (
        SELECT txn_id, txn_type, amount, txn_status, txn_time
        FROM transactions
        ORDER BY txn_time DESC
    )
    LOOP
        DBMS_OUTPUT.PUT_LINE('TXN_ID: ' || rec.txn_id || ' | Type: ' || rec.txn_type || 
                           ' | Amount: ' || rec.amount || ' | Status: ' || rec.txn_status);
    END LOOP;
    
END show_transaction_report;
/

-- Verify procedures created
SELECT object_name, object_type FROM user_objects WHERE object_type = 'PROCEDURE';
