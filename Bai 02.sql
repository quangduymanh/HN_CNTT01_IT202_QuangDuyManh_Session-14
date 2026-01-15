use social_network;
drop table if exists likes;
alter table posts
add column likes_count int default 0;

create table likes (
    like_id int primary key auto_increment,
    post_id int not null,
    user_id int not null,
    foreign key (post_id) references posts(post_id),
    foreign key (user_id) references users(user_id),
    unique key unique_like (post_id, user_id)
);
start transaction;
insert into likes (post_id, user_id)
values (1, 1);
update posts
set likes_count = likes_count + 1
where post_id = 1;
commit;
start transaction;
insert into likes (post_id, user_id)
values (1, 1);
update posts
set likes_count = likes_count + 1
where post_id = 1;
rollback;
select * from posts;
select * from likes;
