-- Find all users whose username starts with 'ai_' and contains
-- at least one digit.


select *  
from users  
where username like 'ai\_%' and username regexp '[0-9]';
