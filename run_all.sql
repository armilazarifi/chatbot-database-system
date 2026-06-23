-- chatbot-database-system
-- run_all.sql
--
-- Convenience script: resets and runs every file in this repository in the
-- correct dependency order using MySQL's SOURCE command.
--
-- Usage (MySQL CLI, from the repository root):
--   mysql -u root -p
--   mysql> SOURCE run_all.sql;
--
-- Note: paths are relative to the MySQL client's current working
-- directory. If SOURCE fails to find a file, run mysql from the
-- repository root, or replace the relative paths below with
-- absolute paths on your machine.


-- 1. Create/select database
source sql/01_schema/01_create_database.sql;


-- 2. Reset existing objects so this script can be run multiple times
drop procedure if exists search_keyword;
drop procedure if exists user_plan_loyalty;

drop trigger if exists trg_payments_before_insert;
drop trigger if exists trg_payments_after_insert;
drop trigger if exists trg_payments_before_update;
drop trigger if exists trg_payments_after_update;
drop trigger if exists trg_payments_after_delete;
drop trigger if exists trg_subscriptions_after_insert;

drop table if exists potential_customers;
drop table if exists plan_change_logs;
drop table if exists payment_logs;
drop table if exists feedback;
drop table if exists messages;
drop table if exists chats;
drop table if exists subscriptions;
drop table if exists payments;
drop table if exists faqs;
drop table if exists plans;
drop table if exists users;


-- 3. Schema
source sql/01_schema/02_create_tables.sql;
source sql/01_schema/03_create_log_tables.sql;


-- 4. Triggers
-- Triggers are installed before sample data so inserts/changes can be logged.
source sql/05_triggers/payment_validation_and_logging.sql;
source sql/05_triggers/plan_change_logging.sql;


-- 5. Sample data
source sql/02_sample_data/seed_data.sql;


-- 6. Stored procedures
source sql/04_procedures/search_keyword.sql;
source sql/04_procedures/user_plan_loyalty.sql;


-- 7. Queries
source sql/03_queries/conversations_by_user.sql;
source sql/03_queries/high_value_payments.sql;
source sql/03_queries/username_pattern_match.sql;
source sql/03_queries/non_phone_pattern_messages.sql;
source sql/03_queries/potential_customers.sql;
source sql/03_queries/successful_payment_totals.sql;
source sql/03_queries/active_chat_users.sql;