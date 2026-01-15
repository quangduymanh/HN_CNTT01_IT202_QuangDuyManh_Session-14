use social_network;
alter table users
add column following_count int default 0;
alter table users
add column followers_count int default 0;
drop table if exists followers;

create table followers (
    follower_id int not null,
    followed_id int not null,
    primary key (follower_id, followed_id),
    foreign key (follower_id) references users(user_id),
    foreign key (followed_id) references users(user_id)
);
drop table if exists follow_log;
create table follow_log (
    log_id int auto_increment primary key,
    follower_id int,
    followed_id int,
    error_message varchar(255),
    logged_at datetime default current_timestamp
);

delimiter $$
drop procedure if exists sp_follow_user $$
create procedure sp_follow_user(
    in p_follower_id int,
    in p_followed_id int
)
sp: begin
declare v_count int default 0;
start transaction;
select count(*) into v_count
from users
where user_id = p_follower_id;
if v_count = 0 then
insert into follow_log
values (null, p_follower_id, p_followed_id, 'follower khong ton tai', now());
rollback;
leave sp;
end if;
select count(*) into v_count
from users
where user_id = p_followed_id;
if v_count = 0 then
insert into follow_log
values (null, p_follower_id, p_followed_id, 'nguoi duoc follow khong ton tai', now());
rollback;
leave sp;
end if;
if p_follower_id = p_followed_id then
insert into follow_log
values (null, p_follower_id, p_followed_id, 'khong the tu follow', now());
rollback;
leave sp;
end if;
select count(*) into v_count
from followers
where follower_id = p_follower_id
and followed_id = p_followed_id;
if v_count > 0 then
insert into follow_log
values (null, p_follower_id, p_followed_id, 'da follow truoc do', now());
rollback;
leave sp;
end if;
insert into followers
values (p_follower_id, p_followed_id);
update users
set following_count = following_count + 1
where user_id = p_follower_id;
update users
set followers_count = followers_count + 1
where user_id = p_followed_id;
commit;
end $$

delimiter ;

call sp_follow_user(1, 2);      
call sp_follow_user(1, 2);      
call sp_follow_user(1, 1);      
call sp_follow_user(9999, 2);   
call sp_follow_user(1, 9999);   
select * from followers;
select user_id, following_count, followers_count from users;
select * from follow_log;
