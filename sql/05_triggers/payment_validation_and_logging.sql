-- Trigger set on the payments table:
--   - trg_payments_before_insert : rejects amount < 0 or >= 100,000,000
--                                  (SIGNAL SQLSTATE '45000', errno 2234)
--   - trg_payments_after_insert  : logs the new payment into payment_logs
--   - trg_payments_before_update : same amount-range validation on update
--   - trg_payments_after_update  : logs old/new amount into payment_logs
--   - trg_payments_after_delete  : logs the deleted payment into payment_logs
--
-- Requires: payment_logs table (see sql/01_schema/03_create_log_tables.sql)

delimiter //

create trigger trg_payments_before_insert
before insert on payments
for each row
begin
    if new.amount < 0 or new.amount >= 100000000 then
        signal sqlstate '45000'
            set message_text = 'مبلغ پرداخت باید صفر یا بیشتر و کمتر از ۱۰۰ میلیون تومان باشد.',
                mysql_errno = 2234;
    end if;
end //


create trigger trg_payments_after_insert
after insert on payments
for each row
begin
    insert into payment_logs (payment_id, user_id, operation, old_amount, new_amount, changed_at)
    values (new.payment_id, new.user_id, 'INSERT', null, new.amount, now());
end //


create trigger trg_payments_before_update
before update on payments
for each row
begin
    if new.amount < 0 or new.amount >= 100000000 then
        signal sqlstate '45000'
            set message_text = 'مبلغ پرداخت باید صفر یا بیشتر و کمتر از ۱۰۰ میلیون تومان باشد.',
                mysql_errno = 2234;
    end if;
end //


create trigger trg_payments_after_update
after update on payments
for each row
begin
    insert into payment_logs (payment_id, user_id, operation, old_amount, new_amount, changed_at)
    values (new.payment_id, new.user_id, 'UPDATE', old.amount, new.amount, now());
end //


create trigger trg_payments_after_delete
after delete on payments
for each row
begin
    insert into payment_logs (payment_id, user_id, operation, old_amount, new_amount, changed_at)
    values (old.payment_id, old.user_id, 'DELETE', old.amount, null, now());
end //

delimiter ;
