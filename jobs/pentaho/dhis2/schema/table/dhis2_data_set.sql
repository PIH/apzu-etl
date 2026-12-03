-- Period type is not included: DHIS2 does not render periodType in its CSV export.
-- dhis2_data_value_flat derives each value's period type from the period itself.
create table if not exists dhis2_data_set (
    uid          varchar(11)  not null primary key,
    code         varchar(255),
    name         varchar(500),
    last_updated datetime
) default charset=utf8mb4;
