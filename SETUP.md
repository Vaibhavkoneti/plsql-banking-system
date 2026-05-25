# Setup Instructions - Banking Transaction System

## Prerequisites

- Oracle Database 21c Express Edition or higher
- SQL*Plus or any Oracle client tool
- Basic command line knowledge
- Admin access to Oracle database

## Step 1: Create Database User

Connect to Oracle as SYSTEM or another admin user:

```bash
sqlplus system/your_password@localhost:1521/XEPDB1
```

Create a new user for this project:

```sql
CREATE USER banking_user IDENTIFIED BY bank123;
GRANT CREATE SESSION, CREATE TABLE, CREATE PROCEDURE TO banking_user;
GRANT UNLIMITED TABLESPACE TO banking_user;
GRANT EXECUTE ON DBMS_OUTPUT TO banking_user;
GRANT EXECUTE ON DBMS_UTILITY TO banking_user;
```

Verify user creation:

```sql
SELECT username FROM dba_users WHERE username = 'BANKING_USER';
```

## Step 2: Connect as Banking User

```bash
sqlplus banking_user/bank123@localhost:1521/XEPDB1
```

## Step 3: Create Database Schema

Run the schema creation script:

```sql
@schema.sql
```

**Expected output:**
```
Table created.
Table created.
Table created.
Table created.
Commit complete.
```

Verify tables were created:

```sql
SELECT table_name FROM user_tables;
```

You should see:
- ACCOUNTS
- TRANSACTIONS
- TRANSACTION_LOGS
- TXN_METRICS

## Step 4: Load PL/SQL Procedures

```sql
@procedures.sql
```

**Expected output:**
```
Procedure created.
Procedure created.
Procedure created.
Procedure created.
```

Verify procedures:

```sql
SELECT object_name FROM user_objects WHERE object_type = 'PROCEDURE';
```

You should see:
- PROCESS_TRANSACTION
- INIT_SAMPLE_DATA
- GENERATE_METRICS
- SHOW_TRANSACTION_REPORT

## Step 5: Enable Output

```sql
SET SERVEROUTPUT ON;
```

## Step 6: Initialize Sample Data

```sql
EXEC init_sample_data;
```

**Expected output:**
```
Sample data initialized
```

Verify sample data:

```sql
SELECT account_id, customer_name, balance FROM accounts;
```

Expected output:
```
ACCOUNT_ID  CUSTOMER_NAME      BALANCE
----------  ----------------   -----------
      1001  Alice Johnson         5000
      2002  Bob Smith             3000
      3003  Charlie Brown         7500
```

## Step 7: Run Test Cases

Execute all test scenarios:

```sql
@test_scenarios.sql
```

This will run:
- 6 individual transaction tests (Deposit, Withdraw, Transfer)
- Failure scenario tests
- Bulk load test
- Reporting queries

## Step 8: Manual Testing (Optional)

### Deposit Test
```plsql
DECLARE
  v_xml XMLTYPE := XMLTYPE('<transaction>
    <type>DEPOSIT</type>
    <account>1001</account>
    <amount>500</amount>
  </transaction>');
BEGIN
  process_transaction(v_xml, 'PROD');
END;
/
```

### Withdraw Test
```plsql
DECLARE
  v_xml XMLTYPE := XMLTYPE('<transaction>
    <type>WITHDRAW</type>
    <account>1001</account>
    <amount>200</amount>
  </transaction>');
BEGIN
  process_transaction(v_xml, 'PROD');
END;
/
```

### Transfer Test
```plsql
DECLARE
  v_xml XMLTYPE := XMLTYPE('<transaction>
    <type>TRANSFER</type>
    <fromAccount>1001</fromAccount>
    <toAccount>2002</toAccount>
    <amount>300</amount>
  </transaction>');
BEGIN
  process_transaction(v_xml, 'PROD');
END;
/
```

## Step 9: View Results

### Check Transaction History
```sql
SELECT txn_id, txn_type, amount, txn_status, txn_time 
FROM transactions 
ORDER BY txn_time DESC;
```

### Check Account Balances
```sql
SELECT account_id, customer_name, balance FROM accounts;
```

### View Logs
```sql
SELECT log_id, log_message, log_time 
FROM transaction_logs 
ORDER BY log_time DESC;
```

### View Metrics
```sql
SELECT * FROM txn_metrics ORDER BY created_at DESC;
```

## Troubleshooting

### Error: Table already exists
- Drop the user and recreate: `DROP USER banking_user CASCADE;`
- Then follow steps 1-5 again

### Error: Procedure not created
- Check syntax in procedures.sql
- Make sure user has CREATE PROCEDURE privilege
- Grant it with: `GRANT CREATE PROCEDURE TO banking_user;`

### Error: XMLTYPE not recognized
- Your Oracle version might not support XML
- Ensure Oracle 21c or higher

### No output from procedure
- Make sure `SET SERVEROUTPUT ON;` is executed
- Check with: `SHOW SERVEROUTPUT;`

## Cleanup (Optional)

To completely reset the project:

```sql
-- Drop all tables
DROP TABLE transaction_logs;
DROP TABLE transactions;
DROP TABLE txn_metrics;
DROP TABLE accounts;

-- Drop all procedures
DROP PROCEDURE process_transaction;
DROP PROCEDURE init_sample_data;
DROP PROCEDURE generate_metrics;
DROP PROCEDURE show_transaction_report;

-- Then re-run schema.sql and procedures.sql
```

Or drop entire user:

```sql
-- As SYSTEM user
DROP USER banking_user CASCADE;
```

## Success Indicators

✅ All 4 tables created
✅ All 4 procedures created  
✅ Sample data inserted (3 accounts)
✅ Test scenarios execute without errors
✅ Transaction logs are recorded
✅ Account balances update correctly

## Next Steps

1. **Customize test data** - Add more accounts and transactions
2. **Run performance tests** - Test with 1000+ transactions
3. **Modify procedures** - Add new features or business logic
4. **Create reports** - Add more analysis queries
5. **Push to GitHub** - Share your project with others

Good luck! 🚀
