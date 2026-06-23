-- Find all payments greater than 100,000 Toman with status = completed.


select *  
from payments  
where amount > 100000 and status = 'completed';
