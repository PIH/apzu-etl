create table if not exists dhis2_category_option_combo (
    uid  varchar(11)  not null primary key,
    code varchar(255),
    name varchar(500)
) default charset=utf8mb4;
