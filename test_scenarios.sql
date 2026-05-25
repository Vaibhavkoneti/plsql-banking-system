-- ==========================================
-- Banking Transaction System - Test Cases
-- ==========================================

-- Set output on
SET SERVEROUTPUT ON;

-- Initialize sample data
EXEC init_sample_data;

-- Test 1: DEPOSIT Transaction
DECLARE
  v_xml XMLTYPE := XMLTYPE('<transaction>
    <type>DEPOSIT</type>
    <account>1001</account>
    <amount>500</amount>
  </transaction>');
BEGIN
  DBMS_OUTPUT.PUT_LINE('--- Test 1: DEPOSIT ---');
  process_transaction(v_xml, 'PROD');
END;
/

-- Test 2: WITHDRAW Transaction (Success)
DECLARE
  v_xml XMLTYPE := XMLTYPE('<transaction>
    <type>WITHDRAW</type>
    <account>1001</account>
    <amount>300</amount>
  </transaction>');
BEGIN
  DBMS_OUTPUT.PUT_LINE('--- Test 2: WITHDRAW (Valid) ---');
  process_transaction(v_xml, 'PROD');
END;
/

-- Test 3: WITHDRAW Transaction (Insufficient Balance - Should Fail)
DECLARE
  v_xml XMLTYPE := XMLTYPE('<transaction>
    <type>WITHDRAW</type>
    <account>1001</account>
    <amount>100000</amount>
  </transaction>');
BEGIN
  DBMS_OUTPUT.PUT_LINE('--- Test 3: WITHDRAW (Insufficient Balance) ---');
  process_transaction(v_xml, 'PROD');
END;
/

-- Test 4: TRANSFER Transaction (Success)
DECLARE
  v_xml XMLTYPE := XMLTYPE('<transaction>
    <type>TRANSFER</type>
    <fromAccount>1001</fromAccount>
    <toAccount>2002</toAccount>
    <amount>200</amount>
  </transaction>');
BEGIN
  DBMS_OUTPUT.PUT_LINE('--- Test 4: TRANSFER (Valid) ---');
  process_transaction(v_xml, 'PROD');
END;
/

-- Test 5: TRANSFER Transaction (Insufficient Balance - Should Fail)
DECLARE
  v_xml XMLTYPE := XMLTYPE('<transaction>
    <type>TRANSFER</type>
    <fromAccount>2002</fromAccount>
    <toAccount>3003</toAccount>
    <amount>50000</amount>
  </transaction>');
BEGIN
  DBMS_OUTPUT.PUT_LINE('--- Test 5: TRANSFER (Insufficient Balance) ---');
  process_transaction(v_xml, 'PROD');
END;
/

-- Test 6: Invalid Account (Should Fail)
DECLARE
  v_xml XMLTYPE := XMLTYPE('<transaction>
    <type>DEPOSIT</type>
    <account>9999</account>
    <amount>100</amount>
  </transaction>');
BEGIN
  DBMS_OUTPUT.PUT_LINE('--- Test 6: Invalid Account ---');
  process_transaction(v_xml, 'DEV');
END;
/

-- Test 7: Bulk Testing - Multiple deposits
BEGIN
  DBMS_OUTPUT.PUT_LINE('--- Test 7: Bulk Deposits ---');
  FOR i IN 1..10 LOOP
    DECLARE
      v_xml XMLTYPE := XMLTYPE('<transaction>
        <type>DEPOSIT</type>
        <account>1001</account>
        <amount>' || (i * 100) || '</amount>
      </transaction>');
    BEGIN
      process_transaction(v_xml, 'TEST');
    END;
  END LOOP;
END;
/

-- ========== REPORTING SECTION ==========

DBMS_OUTPUT.PUT_LINE('');
DBMS_OUTPUT.PUT_LINE('========== ACCOUNT BALANCES ==========');

SELECT account_id, customer_name, balance 
FROM accounts
ORDER BY account_id;

DBMS_OUTPUT.PUT_LINE('');
DBMS_OUTPUT.PUT_LINE('========== TRANSACTION HISTORY ==========');

SELECT txn_id, txn_type, amount, txn_status, environment, txn_time
FROM transactions
ORDER BY txn_time DESC;

DBMS_OUTPUT.PUT_LINE('');
DBMS_OUTPUT.PUT_LINE('========== SUCCESS vs FAILURE RATE ==========');

SELECT txn_status, COUNT(*) as count, 
       ROUND(COUNT(*) * 100 / (SELECT COUNT(*) FROM transactions), 2) as percentage
FROM transactions
GROUP BY txn_status;

DBMS_OUTPUT.PUT_LINE('');
DBMS_OUTPUT.PUT_LINE('========== TOTAL AMOUNT PROCESSED ==========');

SELECT SUM(amount) as total_amount, COUNT(*) as total_transactions
FROM transactions
WHERE txn_status = 'SUCCESS';

DBMS_OUTPUT.PUT_LINE('');
DBMS_OUTPUT.PUT_LINE('========== TRANSACTIONS BY TYPE ==========');

SELECT txn_type, COUNT(*) as count, SUM(amount) as total_amount
FROM transactions
GROUP BY txn_type;

DBMS_OUTPUT.PUT_LINE('');
DBMS_OUTPUT.PUT_LINE('========== ENVIRONMENT DISTRIBUTION ==========');

SELECT environment, COUNT(*) as count, 
       SUM(CASE WHEN txn_status = 'SUCCESS' THEN 1 ELSE 0 END) as success_count
FROM transactions
GROUP BY environment;

DBMS_OUTPUT.PUT_LINE('');
DBMS_OUTPUT.PUT_LINE('========== TRANSACTION LOGS ==========');

SELECT log_id, log_message, log_time
FROM transaction_logs
ORDER BY log_time DESC
FETCH FIRST 20 ROWS ONLY;

-- Generate metrics
EXEC generate_metrics('PROD');
EXEC generate_metrics('TEST');
