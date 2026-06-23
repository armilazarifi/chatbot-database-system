-- Stored procedure: given a numeric threshold n, return a table
-- of usernames broken down by plan, with renewal count, average
-- payment, total paid per plan, and a loyal_to flag (True/False)
-- when total paid for that plan exceeds n.


delimiter //  
  
create procedure user_plan_loyalty(in n decimal(15,2))  
begin  
    select u.username,pl.name as plan_name, count(s.subscription_id) - 1   as renewal_count, 
        avg(py.amount) as avg_payment, sum(py.amount) as total_paid,  
        if(sum(py.amount) > n, 'True','False') as loyal_to  
    from subscriptions s  
    join users u  on u.user_id = s.user_id join plans pl on pl.plan_id = s.plan_id join payments py on py.payment_id = s.payment_id  
    where py.status = 'completed'  
    group by u.user_id, u.username, pl.plan_id, pl.name;
end //  
  
delimiter ;  
  
call user_plan_loyalty(500000);
