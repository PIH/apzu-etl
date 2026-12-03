-- Generic landing table for DHIS2 metadata CSV downloads. Every metadata request asks
-- for exactly five fields: id, name, two type-specific fields, then code. Code must be
-- last: DHIS2's metadata CSV leaves out empty fields and shifts the rest left, so the only
-- nullable field has to be the final one. One import transform serves all metadata types.
-- Truncated on each import.
create table if not exists dhis2_metadata_staging (
    uid   varchar(11),
    name  varchar(500),
    attr1 varchar(255),
    attr2 text,
    code  varchar(255)
) default charset=utf8mb4;
