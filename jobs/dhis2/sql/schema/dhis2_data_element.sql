create table if not exists dhis2_data_element (
    uid         varchar(11)  not null primary key,
    code        varchar(255),
    name        varchar(500),
    value_type  varchar(50),
    domain_type varchar(50)
) default charset=utf8mb4;
