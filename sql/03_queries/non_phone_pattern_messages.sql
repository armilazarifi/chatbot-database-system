-- Find messages containing a long digit sequence (10+ digits,
-- Latin or Persian) that does NOT match the Iranian mobile
-- phone number pattern written fully in Latin or Persian digits.


select *
from messages
where message_text regexp '[0-9۰-۹]{10,}'
and message_text not regexp '(^|[^0-9۰-۹])(09[0-9]{9}|۰۹[۰-۹]{9})([^0-9۰-۹]|$)';
