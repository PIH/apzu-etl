create table if not exists dhis2_org_unit (
    uid        varchar(11)  not null primary key,
    code       varchar(255),
    name       varchar(500),
    level      int,
    path       varchar(500),
    parent_uid varchar(11)
) default charset=utf8mb4;
