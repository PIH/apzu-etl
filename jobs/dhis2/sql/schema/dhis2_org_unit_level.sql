-- The org unit levels of the DHIS2 server, e.g. 3 = District on the MoH server and
-- 2 = District on PIH NDP. dhis2_data_value_flat uses the level names to find each
-- value's district and facility, so it works whatever the level numbers are.
create table if not exists dhis2_org_unit_level (
    uid   varchar(11)  not null primary key,
    code  varchar(255),
    name  varchar(255),
    level int
) default charset=utf8mb4;
