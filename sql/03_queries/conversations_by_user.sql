-- List all conversations (chats) with the owning user's name,
-- ordered by username ascending, then chat start time descending.


select u.username, c.chat_id, c.started_at, c.ended_at  
from chats c join users u on c.user_id = u.user_id  
order by u.username asc, c.started_at desc;
