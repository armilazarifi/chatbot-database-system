-- Rank users by message count within chats created in the last
-- 7 days. Primary sort: total chat count descending. Secondary
-- sort (within same user grouping): message count descending.

select u.user_id, u.username, count(distinct c.chat_id) as total_chats, count(m.message_id) as message_count
from users u join chats c on c.user_id = u.user_id join messages m on m.chat_id = c.chat_id
where datediff(now(),c.started_at) <= 7  
group by u.user_id, u.username
order by total_chats desc, message_count desc;
