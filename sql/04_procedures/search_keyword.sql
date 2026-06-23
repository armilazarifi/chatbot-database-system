-- Stored procedure: given a keyword, return every user who has
-- at least one chat containing that keyword, along with the
-- total number of keyword occurrences per chat, broken down by
-- chat date.


delimiter //

create procedure search_keyword(in p_keyword varchar(255))
begin
    select u.user_id, u.username, date(c.started_at) as chat_date, c.chat_id,
        sum( ( length(m.message_text) - length(replace(m.message_text, p_keyword, '')) ) / length(p_keyword) ) as keyword_count
    from users u join chats c on c.user_id = u.user_id join messages m on m.chat_id = c.chat_id
    where m.message_text like concat('%', p_keyword, '%')
    group by u.user_id, u.username, c.chat_id, date(c.started_at)
    having keyword_count > 0;
end //

delimiter ;

call search_keyword('هوش مصنوعی');
