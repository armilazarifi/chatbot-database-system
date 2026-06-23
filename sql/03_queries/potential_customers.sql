-- Create and populate a potential_customers table: users with
-- more than 1,000 chats and less than 1,000,000 Toman in
-- completed payments.

create table if not exists potential_customers (  
    user_id  int not null  primary key,  
    username varchar(50) not null,  
    total_chats int not null,  
    total_payments decimal(15,2)  not null
);  
  
insert into potential_customers (user_id, username, total_chats, total_payments)  
select  u.user_id,  u.username,  ifnull(ch.total_chats, 0)    as total_chats, ifnull(py.total_payments, 0) as total_payments  
from users u  
left join (  
    select user_id, count(*) as total_chats  
    from chats  
    group by user_id  
) ch on ch.user_id = u.user_id  
left join (  
    select user_id, sum(amount) as total_payments  
    from payments  
    where status = 'completed'  
    group by user_id  
) py on py.user_id = u.user_id  
where ifnull(ch.total_chats, 0) > 1000  and ifnull(py.total_payments, 0) < 1000000;  
  
select * from potential_customers;
