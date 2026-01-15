use social_network;
alter table posts
add column comments_count int default 0;
drop table if exists comments;

create table comments (
    comment_id int auto_increment primary key,
    post_id int not null,
    user_id int not null,
    content text not null,
    created_at datetime default current_timestamp,
    foreign key (post_id) references posts(post_id),
    foreign key (user_id) references users(user_id)
);
delimiter $$
drop procedure if exists sp_post_comment $$
create procedure sp_post_comment(
    in p_post_id int,
    in p_user_id int,
    in p_content text
)
proc: begin
    declare v_count int default 0;
    start transaction;
    select count(*) into v_count
    from posts
    where post_id = p_post_id;

    if v_count = 0 then
        rollback;
        leave proc;
    end if;
    select count(*) into v_count
    from users
    where user_id = p_user_id;

    if v_count = 0 then
        rollback;
        leave proc;
    end if;
    insert into comments(post_id, user_id, content)
    values (p_post_id, p_user_id, p_content);

    savepoint after_insert;
    update posts
    set comments_count = comments_count + 1
    where post_id = p_post_id;
    if row_count() = 0 then
        rollback to after_insert;
        commit;
        leave proc;
    end if;

    commit;
end $$
delimiter ;
call sp_post_comment(1, 1, 'binh luan dau tien');
call sp_post_comment(9999, 1, 'binh luan loi');
select * from comments;
select post_id, comments_count from posts;
