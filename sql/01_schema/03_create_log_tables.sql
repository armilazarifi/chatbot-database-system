-- chatbot-database-system
-- 03_create_log_tables.sql
-- Creates audit/log tables used by the triggers in 05_triggers/:
--   - payment_logs       : audit trail for INSERT/UPDATE/DELETE on payments
--   - plan_change_logs   : records subscription plan changes


use chatbot_system;

create table payment_logs (
    log_id int not null auto_increment primary key,
    payment_id int not null,
    user_id int not null,
    operation enum('INSERT','UPDATE','DELETE') not null,
    old_amount decimal(15,2),
    new_amount decimal(15,2),
    changed_at datetime not null default current_timestamp
);

create table plan_change_logs (
    log_id int not null auto_increment primary key,
    username varchar(50) not null,
	old_plan_name varchar(100) not null,
    new_plan_name varchar(100) not null,
    upgrade_type enum('positive','negative') not null,
    total_payments decimal(15,2) not null,
    low_rating_count int not null,
    high_rating_count int not null,
    payment_date datetime not null
);
