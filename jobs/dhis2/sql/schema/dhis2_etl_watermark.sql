-- One row per DHIS2 request (see dhis2/refresh-mysql.yml). Holds the date used for the
-- next incremental pull (lastUpdated=...). Delete a row to force a full re-pull.
create table if not exists dhis2_etl_watermark (
    request_name    varchar(100) not null primary key,
    last_success_at datetime     not null
);
