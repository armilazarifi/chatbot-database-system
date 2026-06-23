-- chatbot-database-system
-- 02_create_tables.sql
-- Creates the 8 core domain tables: users, plans, payments,
-- subscriptions, chats, messages, faqs, feedback.


use chatbot_system;

create table users (
    user_id int not null auto_increment primary key,
    username varchar(50) not null unique,
    email varchar(100) not null unique,
    password varchar(255) not null,
    role enum('user','admin') not null default 'user',
    created_at datetime not null default current_timestamp
);

create table plans (
    plan_id int not null auto_increment primary key,
    name varchar(100) not null unique,
    description text,
    price decimal(15,2) not null,
    duration_days int not null,
    constraint chk_plans_price check (price >= 0),
    constraint chk_plans_duration check (duration_days > 0)
);

create table payments (
    payment_id int not null auto_increment primary key,
    user_id int not null,
    amount decimal(15,2) not null,
    payment_date datetime not null default current_timestamp,
    status enum('completed','pending','failed') not null,
    method varchar(50) not null,
	foreign key (user_id) references users(user_id),
    constraint chk_payments_amount check (amount >= 0)
);

create table subscriptions (
    subscription_id int not null auto_increment primary key,
    user_id int not null,
    plan_id int not null,
    payment_id int not null,
    start_date datetime not null,
    end_date datetime not null,
    foreign key (user_id) references users(user_id),
    foreign key (plan_id) references plans(plan_id),
    foreign key (payment_id) references payments(payment_id),
    constraint chk_subscriptions_dates check (end_date > start_date)
    
);

create table chats (
    chat_id int not null auto_increment primary key,
    user_id int not null,
    started_at datetime not null default current_timestamp,
    ended_at datetime,
    foreign key (user_id) references users(user_id)
);

create table messages (
    message_id int not null auto_increment primary key,
    chat_id int not null,
    sender_type enum('user','bot') not null,
    message_text text not null,
    sent_at datetime not null default current_timestamp,
    foreign key (chat_id) references chats(chat_id)
);

create table faqs (
    faq_id int not null auto_increment primary key,
    question text not null,
    answer text not null
);

create table feedback (
    feedback_id int not null auto_increment primary key,
    user_id int not null,
    message_id int not null,
    rating int not null,
    comment text,
    foreign key (user_id) references users(user_id),
    foreign key (message_id) references messages(message_id),
    constraint chk_feedback_rating check (rating >= 1 and rating <= 5)
);
