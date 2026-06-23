-- Calculate each user's total successful (completed) payments,
-- showing only users whose total exceeds 500,000 Toman.


select u.user_id, u.username, sum(p.amount) as total_successful_payments  
from payments p join users u on p.user_id = u.user_id  
where p.status = 'completed'  
group by u.user_id, u.username  
having sum(p.amount) > 500000;
