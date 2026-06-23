-- Trigger: trg_subscriptions_after_insert
--
-- Fires after a new subscription row is inserted. If the new
-- subscription uses a different plan than the user's previous
-- subscription, logs a plan-change record into plan_change_logs
-- containing: username, old plan, new plan, upgrade_type
-- (positive if new plan price is higher, negative otherwise),
-- the user's lifetime completed payments, counts of low (<3)
-- and high (>=3) feedback ratings across all the user's chats,
-- and the payment date of the new subscription.
--
-- Requires: plan_change_logs table (see sql/01_schema/03_create_log_tables.sql)


delimiter //

create trigger trg_subscriptions_after_insert
after insert on subscriptions
for each row
begin
    declare v_prev_plan_id      int default null;
    declare v_prev_plan_name    varchar(100);
    declare v_new_plan_name     varchar(100);
    declare v_prev_plan_price   decimal(15,2);
    declare v_new_plan_price    decimal(15,2);
    declare v_upgrade_type      varchar(10);
    declare v_username          varchar(50);
    declare v_total_payments    decimal(15,2);
    declare v_low_ratings       int;
    declare v_high_ratings      int;
    declare v_payment_date      datetime;

    select s.plan_id
    into v_prev_plan_id
    from subscriptions s
    where s.user_id = new.user_id and s.subscription_id < new.subscription_id
    order by s.subscription_id desc      -- baraye inke akharin ro bardare
    limit 1;

    if v_prev_plan_id is not null and v_prev_plan_id <> new.plan_id then

        select username
        into v_username
        from users
        where user_id = new.user_id;

        select name, price
        into v_prev_plan_name, v_prev_plan_price
        from plans
        where plan_id = v_prev_plan_id;

        select name, price
        into v_new_plan_name, v_new_plan_price
        from plans
        where plan_id = new.plan_id;

        if v_new_plan_price > v_prev_plan_price then
            set v_upgrade_type = 'positive';
        else
            set v_upgrade_type = 'negative';
        end if;

        select ifnull(sum(py.amount), 0)
        into v_total_payments
        from payments py
        where py.user_id = new.user_id and py.status = 'completed';

        select count(*)
        into v_low_ratings
        from feedback f join messages m on m.message_id = f.message_id join chats c on c.chat_id = m.chat_id
        where c.user_id = new.user_id and f.rating < 3;

        select count(*)
        into v_high_ratings
        from feedback f join messages m on m.message_id = f.message_id join chats c on c.chat_id = m.chat_id
        where c.user_id = new.user_id and f.rating >= 3;

        select payment_date
        into v_payment_date
        from payments
        where payment_id = new.payment_id;

        insert into plan_change_logs (
            username,
            old_plan_name,
            new_plan_name,
            upgrade_type,
            total_payments,
            low_rating_count,
            high_rating_count,
            payment_date
        ) values (
            v_username,
            v_prev_plan_name,
            v_new_plan_name,
            v_upgrade_type,
            v_total_payments,
            v_low_ratings,
            v_high_ratings,
            v_payment_date
        );

    end if;
end //

delimiter ;
